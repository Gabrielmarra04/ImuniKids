using ImuniKids.Backend.Models;
using ImuniKids.Backend.Tests.Suporte;
using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;

namespace ImuniKids.Backend.Tests;

/// GET /api/v1/crianca/{criancaId}: identificacao exibida no cabecalho dos dados de saude.
public class IdentificacaoCriancaEndpointTests : IClassFixture<ApiFactory>
{
    private const string CriancaComAcessoLiberado = "650000000000000000000201";
    private const string CriancaComAcessoVencido = "650000000000000000000202";
    private const string CriancaSemAlergia = "650000000000000000000203";

    private readonly ApiFactory _factory;

    public IdentificacaoCriancaEndpointTests(ApiFactory factory)
    {
        _factory = factory;
        var agora = _factory.Relogio.GetUtcNow().UtcDateTime;

        var comAlergia = Dados.NovaCrianca(
            id: CriancaComAcessoLiberado,
            autorizacoes: new[] { Dados.Aprovada(agora.AddMinutes(-10)) });
        comAlergia.Alergia = "Lactose";

        _factory.Criancas
            .Adicionar(comAlergia)
            .Adicionar(Dados.NovaCrianca(
                id: CriancaComAcessoVencido,
                autorizacoes: new[] { Dados.Aprovada(agora.AddHours(-3)) }))
            .Adicionar(Dados.NovaCrianca(id: CriancaSemAlergia));
        _factory.Responsaveis.Adicionar(Dados.ResponsavelVinculado, Dados.NomeDoResponsavel);
    }

    private HttpClient ClienteCom(string? token)
    {
        var cliente = _factory.CreateClient();
        if (token is not null)
        {
            cliente.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);
        }

        return cliente;
    }

    private static string Url(string criancaId) => $"/api/v1/crianca/{criancaId}";

    private static async Task<string?> ErrorCode(HttpResponseMessage resposta)
    {
        var corpo = await resposta.Content.ReadFromJsonAsync<JsonElement>();
        return corpo.GetProperty("errorCode").GetString();
    }

    [Fact]
    public async Task Sem_token_retorna_401()
    {
        var resposta = await ClienteCom(null).GetAsync(Url(CriancaComAcessoLiberado));

        Assert.Equal(HttpStatusCode.Unauthorized, resposta.StatusCode);
    }

    [Fact]
    public async Task Profissional_com_acesso_liberado_recebe_cpf_nascimento_sexo_alergia_e_responsaveis()
    {
        var token = TokenDeTeste.Gerar(Dados.Profissional, TiposUsuario.Profissional);

        var resposta = await ClienteCom(token).GetAsync(Url(CriancaComAcessoLiberado));

        Assert.Equal(HttpStatusCode.OK, resposta.StatusCode);
        Assert.True(resposta.Headers.CacheControl?.NoStore);

        var crianca = await resposta.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(
            new[] { "alergia", "cpf", "dataNascimento", "id", "nomeCompleto", "responsaveis", "sexo" },
            crianca.EnumerateObject().Select(p => p.Name).OrderBy(n => n, StringComparer.Ordinal));
        Assert.Equal(CriancaComAcessoLiberado, crianca.GetProperty("id").GetString());
        Assert.Equal("Helena Carvalho", crianca.GetProperty("nomeCompleto").GetString());
        Assert.Equal(Dados.Cpf, crianca.GetProperty("cpf").GetString());
        Assert.Equal("2024-05-10", crianca.GetProperty("dataNascimento").GetString());
        Assert.Equal("feminino", crianca.GetProperty("sexo").GetString());
        Assert.Equal("Lactose", crianca.GetProperty("alergia").GetString());
        Assert.Equal(
            new[] { Dados.NomeDoResponsavel },
            crianca.GetProperty("responsaveis").EnumerateArray().Select(r => r.GetProperty("nome").GetString()));
    }

    [Fact]
    public async Task Crianca_sem_alergia_retorna_alergia_nula()
    {
        var token = TokenDeTeste.Gerar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        var resposta = await ClienteCom(token).GetAsync(Url(CriancaSemAlergia));

        Assert.Equal(HttpStatusCode.OK, resposta.StatusCode);
        var crianca = await resposta.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(JsonValueKind.Null, crianca.GetProperty("alergia").ValueKind);
    }

    [Fact]
    public async Task Profissional_com_acesso_vencido_recebe_403_autorizacao_expirada()
    {
        var token = TokenDeTeste.Gerar(Dados.Profissional, TiposUsuario.Profissional);

        var resposta = await ClienteCom(token).GetAsync(Url(CriancaComAcessoVencido));

        Assert.Equal(HttpStatusCode.Forbidden, resposta.StatusCode);
        Assert.Equal("AUTORIZACAO_EXPIRADA", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Profissional_sem_solicitacao_recebe_403_autorizacao_nao_concedida()
    {
        var token = TokenDeTeste.Gerar(Dados.OutroProfissional, TiposUsuario.Profissional);

        var resposta = await ClienteCom(token).GetAsync(Url(CriancaComAcessoLiberado));

        Assert.Equal(HttpStatusCode.Forbidden, resposta.StatusCode);
        Assert.Equal("AUTORIZACAO_NAO_CONCEDIDA", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Responsavel_nao_vinculado_recebe_403()
    {
        var token = TokenDeTeste.Gerar(Dados.OutroResponsavel, TiposUsuario.Responsavel);

        var resposta = await ClienteCom(token).GetAsync(Url(CriancaComAcessoLiberado));

        Assert.Equal(HttpStatusCode.Forbidden, resposta.StatusCode);
        Assert.Equal("ACESSO_NEGADO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Id_invalido_recebe_404()
    {
        var token = TokenDeTeste.Gerar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        var resposta = await ClienteCom(token).GetAsync(Url("abc"));

        Assert.Equal(HttpStatusCode.NotFound, resposta.StatusCode);
        Assert.Equal("CRIANCA_NAO_ENCONTRADA", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Cadastro_continua_exclusivo_do_responsavel()
    {
        var token = TokenDeTeste.Gerar(Dados.Profissional, TiposUsuario.Profissional);

        var resposta = await ClienteCom(token).PostAsJsonAsync("/api/v1/crianca/cadastro", new
        {
            nomeCompleto = "Teste",
            dataNascimento = "2024-01-01",
            sexo = "feminino",
            cpf = "52998224725"
        });

        Assert.Equal(HttpStatusCode.Forbidden, resposta.StatusCode);
    }
}
