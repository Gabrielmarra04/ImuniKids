using ImuniKids.Backend.Models;
using ImuniKids.Backend.Tests.Suporte;
using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;

namespace ImuniKids.Backend.Tests;

/// <summary>RF-111 pela API: Endpoints 10 a 15 e o efeito da autorizacao nos dados da crianca.</summary>
public class AutorizacaoAcessoEndpointTests : IClassFixture<ApiFactory>
{
    private const string UrlBusca = "/api/v1/crianca/busca";
    private const string IdInexistente = "650000000000000000009999";

    // Os tokens valem 1 dia para continuarem validos quando o teste adianta o relogio em horas.
    private static readonly TimeSpan ValidadeDoToken = TimeSpan.FromDays(1);

    private readonly ApiFactory _factory;

    public AutorizacaoAcessoEndpointTests(ApiFactory factory)
    {
        _factory = factory;
        _factory.Relogio.Agora = DateTimeOffset.UtcNow;
        _factory.Notificacoes.Criadas.Clear();
        _factory.Criancas.Adicionar(Dados.NovaCrianca());
        _factory.Responsaveis.Adicionar(Dados.ResponsavelVinculado, Dados.NomeDoResponsavel);
    }

    private static string UrlSolicitacoes(string criancaId = Dados.CriancaId) => $"/api/v1/crianca/{criancaId}/autorizacao";

    private static string UrlSolicitacao(string autorizacaoId) => $"{UrlSolicitacoes()}/{autorizacaoId}";

    private static string UrlDoResponsavel(string responsavelId = Dados.ResponsavelVinculado) =>
        $"/api/v1/responsavel/{responsavelId}/autorizacao";

    private const string UrlDoProfissional = "/api/v1/profissional/autorizacao";

    private static string UrlVacinacao() => $"/api/v1/crianca/{Dados.CriancaId}/vacinacao";

    private HttpClient Cliente(string? token)
    {
        var cliente = _factory.CreateClient();
        if (token is not null)
        {
            cliente.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);
        }

        return cliente;
    }

    private HttpClient Profissional(string id = Dados.Profissional) => Cliente(TokenDeTeste.Profissional(id, ValidadeDoToken));

    private HttpClient Responsavel(string id = Dados.ResponsavelVinculado) => Cliente(TokenDeTeste.Responsavel(id, ValidadeDoToken));

    private static async Task<JsonElement> Json(HttpResponseMessage resposta) =>
        await resposta.Content.ReadFromJsonAsync<JsonElement>();

    private static async Task<string?> ErrorCode(HttpResponseMessage resposta) =>
        (await Json(resposta)).GetProperty("errorCode").GetString();

    private static IEnumerable<string> Campos(JsonElement objeto) =>
        objeto.EnumerateObject().Select(p => p.Name).OrderBy(n => n, StringComparer.Ordinal);

    private async Task<string> SolicitarAcesso(HttpClient profissional)
    {
        var resposta = await profissional.PostAsync(UrlSolicitacoes(), null);
        Assert.Equal(HttpStatusCode.Created, resposta.StatusCode);
        return (await Json(resposta)).GetProperty("id").GetString()!;
    }

    [Fact]
    public async Task Fluxo_completo_libera_os_dados_somente_com_aprovacao_e_por_2_horas()
    {
        var profissional = Profissional();
        var responsavel = Responsavel();

        // 1. O profissional localiza a crianca: nunca pediu acesso, entao nao ha autorizacao.
        var busca = await profissional.PostAsJsonAsync(UrlBusca, new { cpf = "123.456.789-09" });
        Assert.Equal(HttpStatusCode.OK, busca.StatusCode);
        Assert.Equal(JsonValueKind.Null, (await Json(busca)).GetProperty("autorizacao").ValueKind);

        // 2. Sem aprovacao, os dados de saude ficam fechados.
        var bloqueado = await profissional.GetAsync(UrlVacinacao());
        Assert.Equal(HttpStatusCode.Forbidden, bloqueado.StatusCode);
        Assert.Equal("AUTORIZACAO_NAO_CONCEDIDA", await ErrorCode(bloqueado));

        // 3. Pede acesso: fica pendente, o responsavel e avisado e o Location aponta para o Endpoint 12.
        var criada = await profissional.PostAsync(UrlSolicitacoes(), null);
        Assert.Equal(HttpStatusCode.Created, criada.StatusCode);
        var solicitacao = await Json(criada);
        var autorizacaoId = solicitacao.GetProperty("id").GetString()!;
        Assert.Equal("pendente", solicitacao.GetProperty("status").GetString());
        Assert.EndsWith(UrlSolicitacao(autorizacaoId), criada.Headers.Location!.OriginalString);
        Assert.Equal(Dados.ResponsavelVinculado, Assert.Single(_factory.Notificacoes.Criadas).ResponsavelId);

        // 4. Ainda pendente: os dados continuam fechados e nao da para pedir de novo.
        Assert.Equal(HttpStatusCode.Forbidden, (await profissional.GetAsync(UrlVacinacao())).StatusCode);
        var repetida = await profissional.PostAsync(UrlSolicitacoes(), null);
        Assert.Equal(HttpStatusCode.Conflict, repetida.StatusCode);
        Assert.Equal("SOLICITACAO_PENDENTE", await ErrorCode(repetida));

        // 5. O responsavel ve o pedido (com nome e unidade do profissional) e aprova.
        var pendentes = await Json(await responsavel.GetAsync(UrlDoResponsavel() + "?status=pendente"));
        var pedido = Assert.Single(pendentes.EnumerateArray());
        Assert.Equal("Helena Carvalho", pedido.GetProperty("nomeCrianca").GetString());
        Assert.Equal(Dados.NomeDoProfissional, pedido.GetProperty("profissional").GetProperty("nome").GetString());
        Assert.Equal(Dados.Estabelecimento, pedido.GetProperty("profissional").GetProperty("estabelecimento").GetString());

        var aprovada = await responsavel.PatchAsJsonAsync(UrlSolicitacao(autorizacaoId), new { status = "aprovado" });
        Assert.Equal(HttpStatusCode.OK, aprovada.StatusCode);
        var corpoAprovada = await Json(aprovada);
        Assert.Equal("aprovado", corpoAprovada.GetProperty("status").GetString());
        Assert.Equal(
            corpoAprovada.GetProperty("dataResposta").GetDateTime().AddHours(2),
            corpoAprovada.GetProperty("dataExpiracao").GetDateTime());

        // 6. Aprovado: o profissional registra e consulta a vacinacao; o registro leva o nome do token.
        var registro = await profissional.PostAsJsonAsync(UrlVacinacao(),
            new { vacina = "BCG", dataAplicacao = "2026-09-28", lote = "ABC123", dose = "Unica" });
        Assert.Equal(HttpStatusCode.Created, registro.StatusCode);
        Assert.Equal(Dados.NomeDoProfissional,
            (await Json(registro)).GetProperty("profissional").GetProperty("nome").GetString());
        Assert.Equal(HttpStatusCode.OK, (await profissional.GetAsync(UrlVacinacao())).StatusCode);

        var deNovo = await profissional.PostAsync(UrlSolicitacoes(), null);
        Assert.Equal(HttpStatusCode.Conflict, deNovo.StatusCode);
        Assert.Equal("ACESSO_JA_CONCEDIDO", await ErrorCode(deNovo));

        // 7. A resposta e definitiva.
        var mudarDeIdeia = await responsavel.PatchAsJsonAsync(UrlSolicitacao(autorizacaoId), new { status = "negado" });
        Assert.Equal(HttpStatusCode.Conflict, mudarDeIdeia.StatusCode);
        Assert.Equal("SOLICITACAO_JA_RESPONDIDA", await ErrorCode(mudarDeIdeia));

        // 8. Duas horas depois da aprovacao o acesso expira, para leitura e para registro.
        _factory.Relogio.Avancar(TimeSpan.FromHours(2));

        var expirado = await profissional.GetAsync(UrlVacinacao());
        Assert.Equal(HttpStatusCode.Forbidden, expirado.StatusCode);
        Assert.Equal("AUTORIZACAO_EXPIRADA", await ErrorCode(expirado));
        var registroExpirado = await profissional.PostAsJsonAsync(UrlVacinacao(),
            new { vacina = "Hepatite B", dataAplicacao = "2026-09-28", lote = "XYZ456", dose = "1a dose" });
        Assert.Equal(HttpStatusCode.Forbidden, registroExpirado.StatusCode);
        Assert.Equal("expirado",
            (await Json(await profissional.GetAsync(UrlSolicitacao(autorizacaoId)))).GetProperty("status").GetString());

        // 9. O profissional pode pedir de novo; o responsavel continua vendo os dados normalmente.
        Assert.Equal(HttpStatusCode.Created, (await profissional.PostAsync(UrlSolicitacoes(), null)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await responsavel.GetAsync(UrlVacinacao())).StatusCode);
    }

    [Fact]
    public async Task Solicitacao_sem_resposta_em_2_horas_expira_e_nao_pode_mais_ser_aprovada()
    {
        var profissional = Profissional();
        var autorizacaoId = await SolicitarAcesso(profissional);

        _factory.Relogio.Avancar(TimeSpan.FromHours(2));

        var aprovacaoAtrasada = await Responsavel().PatchAsJsonAsync(UrlSolicitacao(autorizacaoId), new { status = "aprovado" });
        Assert.Equal(HttpStatusCode.Conflict, aprovacaoAtrasada.StatusCode);
        Assert.Equal("SOLICITACAO_EXPIRADA", await ErrorCode(aprovacaoAtrasada));
        Assert.Equal(HttpStatusCode.Forbidden, (await profissional.GetAsync(UrlVacinacao())).StatusCode);
        Assert.Equal(HttpStatusCode.Created, (await profissional.PostAsync(UrlSolicitacoes(), null)).StatusCode);
    }

    [Fact]
    public async Task Negar_mantem_os_dados_fechados()
    {
        var profissional = Profissional();
        var autorizacaoId = await SolicitarAcesso(profissional);

        var negada = await Responsavel().PatchAsJsonAsync(UrlSolicitacao(autorizacaoId), new { status = "negado" });

        Assert.Equal(HttpStatusCode.OK, negada.StatusCode);
        Assert.Equal(JsonValueKind.Null, (await Json(negada)).GetProperty("dataExpiracao").ValueKind);
        var bloqueado = await profissional.GetAsync(UrlVacinacao());
        Assert.Equal(HttpStatusCode.Forbidden, bloqueado.StatusCode);
        Assert.Equal("AUTORIZACAO_NAO_CONCEDIDA", await ErrorCode(bloqueado));
    }

    [Fact]
    public async Task Sem_token_todos_os_endpoints_respondem_401()
    {
        var anonimo = Cliente(null);
        var autorizacaoId = IdInexistente;

        var respostas = new[]
        {
            await anonimo.PostAsJsonAsync(UrlBusca, new { cpf = Dados.Cpf }),
            await anonimo.PostAsync(UrlSolicitacoes(), null),
            await anonimo.GetAsync(UrlSolicitacao(autorizacaoId)),
            await anonimo.GetAsync(UrlDoResponsavel()),
            await anonimo.GetAsync(UrlDoProfissional),
            await anonimo.PatchAsJsonAsync(UrlSolicitacao(autorizacaoId), new { status = "aprovado" })
        };

        Assert.All(respostas, resposta => Assert.Equal(HttpStatusCode.Unauthorized, resposta.StatusCode));
        foreach (var resposta in respostas)
        {
            Assert.Equal("TOKEN_AUSENTE", await ErrorCode(resposta));
        }
    }

    [Fact]
    public async Task Responsavel_nao_busca_criancas_nem_solicita_acesso()
    {
        var responsavel = Responsavel();

        var busca = await responsavel.PostAsJsonAsync(UrlBusca, new { cpf = Dados.Cpf });
        var solicitacao = await responsavel.PostAsync(UrlSolicitacoes(), null);

        Assert.Equal(HttpStatusCode.Forbidden, busca.StatusCode);
        Assert.Equal("ACESSO_NEGADO", await ErrorCode(busca));
        Assert.Equal(HttpStatusCode.Forbidden, solicitacao.StatusCode);
        Assert.Equal("ACESSO_NEGADO", await ErrorCode(solicitacao));
    }

    [Fact]
    public async Task Profissional_nao_aprova_a_propria_solicitacao()
    {
        var profissional = Profissional();
        var autorizacaoId = await SolicitarAcesso(profissional);

        var resposta = await profissional.PatchAsJsonAsync(UrlSolicitacao(autorizacaoId), new { status = "aprovado" });

        Assert.Equal(HttpStatusCode.Forbidden, resposta.StatusCode);
        Assert.Equal("ACESSO_NEGADO", await ErrorCode(resposta));
        Assert.Equal(StatusAutorizacao.Pendente, _factory.Criancas.Obter(Dados.CriancaId).AutorizacoesAcesso.Single().Status);
        Assert.Equal(HttpStatusCode.Forbidden, (await profissional.GetAsync(UrlVacinacao())).StatusCode);
    }

    [Fact]
    public async Task Responsavel_de_outra_crianca_nao_ve_nem_responde_a_solicitacao()
    {
        var autorizacaoId = await SolicitarAcesso(Profissional());
        var estranho = Responsavel(Dados.OutroResponsavel);

        var consulta = await estranho.GetAsync(UrlSolicitacao(autorizacaoId));
        var resposta = await estranho.PatchAsJsonAsync(UrlSolicitacao(autorizacaoId), new { status = "aprovado" });

        Assert.Equal(HttpStatusCode.Forbidden, consulta.StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, resposta.StatusCode);
        Assert.Equal("ACESSO_NEGADO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Outro_profissional_nao_consulta_nem_aproveita_a_autorizacao_alheia()
    {
        var autorizacaoId = await SolicitarAcesso(Profissional());
        await Responsavel().PatchAsJsonAsync(UrlSolicitacao(autorizacaoId), new { status = "aprovado" });
        var outro = Profissional(Dados.OutroProfissional);

        Assert.Equal(HttpStatusCode.Forbidden, (await outro.GetAsync(UrlSolicitacao(autorizacaoId))).StatusCode);
        var dados = await outro.GetAsync(UrlVacinacao());
        Assert.Equal(HttpStatusCode.Forbidden, dados.StatusCode);
        Assert.Equal("AUTORIZACAO_NAO_CONCEDIDA", await ErrorCode(dados));
    }

    [Fact]
    public async Task Profissional_nao_lista_solicitacoes_do_responsavel()
    {
        var resposta = await Profissional().GetAsync(UrlDoResponsavel());

        Assert.Equal(HttpStatusCode.Forbidden, resposta.StatusCode);
        Assert.Equal("ACESSO_NEGADO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Responsavel_nao_lista_solicitacoes_de_outra_conta()
    {
        var resposta = await Responsavel(Dados.OutroResponsavel).GetAsync(UrlDoResponsavel(Dados.ResponsavelVinculado));

        Assert.Equal(HttpStatusCode.Forbidden, resposta.StatusCode);
        Assert.Equal("ACESSO_NEGADO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Corpo_enviado_na_solicitacao_nao_altera_status_nem_profissional()
    {
        var resposta = await Profissional().PostAsJsonAsync(UrlSolicitacoes(), new
        {
            status = "aprovado",
            profissionalId = Dados.OutroProfissional,
            dataExpiracao = "2099-01-01T00:00:00Z"
        });

        var corpo = await Json(resposta);
        Assert.Equal(HttpStatusCode.Created, resposta.StatusCode);
        Assert.Equal("pendente", corpo.GetProperty("status").GetString());
        Assert.Equal(Dados.Profissional, corpo.GetProperty("profissionalId").GetString());
        Assert.Equal(JsonValueKind.Null, corpo.GetProperty("dataExpiracao").ValueKind);
    }

    [Fact]
    public async Task Busca_devolve_somente_dados_de_identificacao()
    {
        var resposta = await Profissional().PostAsJsonAsync(UrlBusca, new { cpf = Dados.Cpf });

        var corpo = await Json(resposta);
        Assert.Equal(new[] { "autorizacao", "dataNascimento", "id", "nomeCompleto", "responsaveis" }, Campos(corpo));
        Assert.Equal("2024-05-10", corpo.GetProperty("dataNascimento").GetString());
        var responsavel = Assert.Single(corpo.GetProperty("responsaveis").EnumerateArray());
        Assert.Equal(new[] { "nome" }, Campos(responsavel));
        Assert.Equal(Dados.NomeDoResponsavel, responsavel.GetProperty("nome").GetString());
    }

    [Fact]
    public async Task Busca_com_autorizacao_traz_id_status_e_expiracao()
    {
        var profissional = Profissional();
        var autorizacaoId = await SolicitarAcesso(profissional);

        var autorizacao = (await Json(await profissional.PostAsJsonAsync(UrlBusca, new { cpf = Dados.Cpf })))
            .GetProperty("autorizacao");

        Assert.Equal(new[] { "dataExpiracao", "id", "status" }, Campos(autorizacao));
        Assert.Equal(autorizacaoId, autorizacao.GetProperty("id").GetString());
        Assert.Equal("pendente", autorizacao.GetProperty("status").GetString());
    }

    [Theory]
    [InlineData("123", HttpStatusCode.BadRequest, "CPF_INVALIDO")]
    [InlineData("529.982.247-25", HttpStatusCode.NotFound, "CRIANCA_NAO_ENCONTRADA")]
    public async Task Busca_com_cpf_invalido_ou_desconhecido(string cpf, HttpStatusCode esperado, string errorCode)
    {
        var resposta = await Profissional().PostAsJsonAsync(UrlBusca, new { cpf });

        Assert.Equal(esperado, resposta.StatusCode);
        Assert.Equal(errorCode, await ErrorCode(resposta));
    }

    [Fact]
    public async Task Solicitacao_segue_o_contrato_do_endpoint_11()
    {
        var resposta = await Profissional().PostAsync(UrlSolicitacoes(), null);

        var corpo = await Json(resposta);
        Assert.Equal(
            new[] { "criancaId", "dataExpiracao", "dataResposta", "dataSolicitacao", "id", "prazoResposta", "profissionalId", "status" },
            Campos(corpo));
        Assert.Equal(Dados.CriancaId, corpo.GetProperty("criancaId").GetString());
        Assert.Equal(JsonValueKind.Null, corpo.GetProperty("dataResposta").ValueKind);
        Assert.Equal(
            corpo.GetProperty("dataSolicitacao").GetDateTime().AddHours(2),
            corpo.GetProperty("prazoResposta").GetDateTime());
        Assert.EndsWith("Z", corpo.GetProperty("dataSolicitacao").GetString());
    }

    [Fact]
    public async Task Respostas_da_autorizacao_nao_vao_para_cache()
    {
        var resposta = await Profissional().PostAsync(UrlSolicitacoes(), null);

        Assert.True(resposta.Headers.CacheControl?.NoStore);
    }

    [Theory]
    [InlineData("pendente")]
    [InlineData("expirado")]
    [InlineData("")]
    public async Task Resposta_do_responsavel_aceita_somente_aprovado_ou_negado(string status)
    {
        var autorizacaoId = await SolicitarAcesso(Profissional());

        var resposta = await Responsavel().PatchAsJsonAsync(UrlSolicitacao(autorizacaoId), new { status });

        Assert.Equal(HttpStatusCode.BadRequest, resposta.StatusCode);
        Assert.Equal("STATUS_INVALIDO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Filtro_de_status_invalido_retorna_400()
    {
        var resposta = await Responsavel().GetAsync(UrlDoResponsavel() + "?status=qualquer");

        Assert.Equal(HttpStatusCode.BadRequest, resposta.StatusCode);
        Assert.Equal("STATUS_INVALIDO", await ErrorCode(resposta));
    }

    [Theory]
    [InlineData(IdInexistente)]
    [InlineData("abc")]
    public async Task Solicitacao_para_crianca_inexistente_retorna_404(string criancaId)
    {
        var resposta = await Profissional().PostAsync(UrlSolicitacoes(criancaId), null);

        Assert.Equal(HttpStatusCode.NotFound, resposta.StatusCode);
        Assert.Equal("CRIANCA_NAO_ENCONTRADA", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Consulta_de_solicitacao_inexistente_retorna_404()
    {
        var resposta = await Profissional().GetAsync(UrlSolicitacao(IdInexistente));

        Assert.Equal(HttpStatusCode.NotFound, resposta.StatusCode);
        Assert.Equal("SOLICITACAO_NAO_ENCONTRADA", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Painel_do_profissional_acompanha_a_situacao_do_acesso()
    {
        var profissional = Profissional();
        var autorizacaoId = await SolicitarAcesso(profissional);

        // Pendente logo apos o pedido, no contrato do Endpoint 15.
        var pendente = await profissional.GetAsync(UrlDoProfissional);
        Assert.Equal(HttpStatusCode.OK, pendente.StatusCode);
        var item = Assert.Single((await Json(pendente)).EnumerateArray());
        Assert.Equal(
            new[] { "criancaId", "dataExpiracao", "dataResposta", "dataSolicitacao", "id", "nomeCrianca", "prazoResposta", "status" },
            Campos(item));
        Assert.Equal(autorizacaoId, item.GetProperty("id").GetString());
        Assert.Equal(Dados.CriancaId, item.GetProperty("criancaId").GetString());
        Assert.Equal("Helena Carvalho", item.GetProperty("nomeCrianca").GetString());
        Assert.Equal("pendente", item.GetProperty("status").GetString());

        // O responsavel nega: a lista passa a mostrar negado, e o filtro de pendentes fica vazio.
        await Responsavel().PatchAsJsonAsync(UrlSolicitacao(autorizacaoId), new { status = "negado" });
        var negado = Assert.Single((await Json(await profissional.GetAsync(UrlDoProfissional))).EnumerateArray());
        Assert.Equal("negado", negado.GetProperty("status").GetString());
        Assert.Empty((await Json(await profissional.GetAsync(UrlDoProfissional + "?status=pendente"))).EnumerateArray());

        // Outro profissional nao ve o pedido.
        Assert.Empty((await Json(await Profissional(Dados.OutroProfissional).GetAsync(UrlDoProfissional))).EnumerateArray());
    }

    [Fact]
    public async Task Painel_do_profissional_mostra_pedido_sem_resposta_como_expirado()
    {
        var profissional = Profissional();
        await SolicitarAcesso(profissional);
        _factory.Relogio.Agora = _factory.Relogio.Agora.AddHours(2).AddMinutes(1);

        var item = Assert.Single((await Json(await profissional.GetAsync(UrlDoProfissional))).EnumerateArray());

        Assert.Equal("expirado", item.GetProperty("status").GetString());
    }

    [Fact]
    public async Task Responsavel_nao_lista_solicitacoes_do_profissional()
    {
        var resposta = await Responsavel().GetAsync(UrlDoProfissional);

        Assert.Equal(HttpStatusCode.Forbidden, resposta.StatusCode);
        Assert.Equal("ACESSO_NEGADO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Filtro_de_status_invalido_na_lista_do_profissional_retorna_400()
    {
        var resposta = await Profissional().GetAsync(UrlDoProfissional + "?status=qualquer");

        Assert.Equal(HttpStatusCode.BadRequest, resposta.StatusCode);
        Assert.Equal("STATUS_INVALIDO", await ErrorCode(resposta));
    }
}
