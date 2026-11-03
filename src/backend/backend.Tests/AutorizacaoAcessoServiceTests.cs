using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace ImuniKids.Backend.Tests;

public class AutorizacaoAcessoServiceTests
{
    private const string OutraCrianca = "650000000000000000000102";
    private const string CpfNaoCadastrado = "529.982.247-25";

    private static readonly ProfissionalSolicitante Profissional =
        new(Dados.Profissional, Dados.NomeDoProfissional, Dados.Cnes, Dados.Estabelecimento);

    private readonly CriancaRepositoryFake _criancas = new();
    private readonly ResponsavelRepositoryFake _responsaveis = new();
    private readonly NotificacaoRepositoryFake _notificacoes = new();
    private readonly RelogioFake _relogio = new(Dados.Agora);
    private readonly AutorizacaoAcessoService _servico;
    private readonly AcessoCriancaService _acesso;

    public AutorizacaoAcessoServiceTests()
    {
        _servico = new AutorizacaoAcessoService(
            _criancas,
            _responsaveis,
            _notificacoes,
            new CpfValidator(),
            _relogio,
            Options.Create(new AutorizacaoSettings()),
            NullLogger<AutorizacaoAcessoService>.Instance);
        _acesso = new AcessoCriancaService(_criancas, _relogio);

        _responsaveis.Adicionar(Dados.ResponsavelVinculado, Dados.NomeDoResponsavel);
    }

    private Crianca CriancaCom(params AutorizacaoAcesso[] autorizacoes)
    {
        var crianca = Dados.NovaCrianca(autorizacoes: autorizacoes);
        _criancas.Adicionar(crianca);
        return crianca;
    }

    private Task<ResultadoAutorizacao<AutorizacaoAcessoResponse>> Solicitar(
        string criancaId = Dados.CriancaId,
        ProfissionalSolicitante? profissional = null) =>
        _servico.SolicitarAsync(criancaId, profissional ?? Profissional, CancellationToken.None);

    private Task<ResultadoAutorizacao<AutorizacaoAcessoResponse>> Responder(
        string autorizacaoId,
        string? status,
        string responsavelId = Dados.ResponsavelVinculado,
        string criancaId = Dados.CriancaId) =>
        _servico.ResponderAsync(criancaId, autorizacaoId, responsavelId, status, CancellationToken.None);

    private Task<ResultadoAutorizacao<IReadOnlyList<SolicitacaoAcessoResponse>>> Listar(
        string? status = null,
        string responsavelId = Dados.ResponsavelVinculado) =>
        _servico.ListarDoResponsavelAsync(responsavelId, responsavelId, status, CancellationToken.None);

    private Task<ResultadoAutorizacao<IReadOnlyList<SolicitacaoDoProfissionalResponse>>> ListarDoProfissional(
        string? status = null,
        string profissionalId = Dados.Profissional) =>
        _servico.ListarDoProfissionalAsync(profissionalId, status, CancellationToken.None);

    private async Task<StatusAcessoCrianca> AcessoDoProfissional() =>
        (await _acesso.VerificarAsync(Dados.CriancaId, Dados.Profissional, TiposUsuario.Profissional, CancellationToken.None)).Status;

    // ---------- Endpoint 10: busca por CPF ----------

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("123")]
    [InlineData("123.456.789-00")]
    [InlineData("111.111.111-11")]
    public async Task Busca_com_cpf_invalido_e_recusada_sem_consultar_o_banco(string? cpf)
    {
        CriancaCom();

        var resultado = await _servico.BuscarPorCpfAsync(cpf, Dados.Profissional, CancellationToken.None);

        Assert.Equal(StatusOperacaoAutorizacao.CpfInvalido, resultado.Status);
        Assert.Equal(0, _criancas.Consultas);
    }

    [Theory]
    [InlineData("123.456.789-09")]
    [InlineData("12345678909")]
    [InlineData(" 123 456 789 09 ")]
    public async Task Busca_aceita_cpf_com_ou_sem_mascara(string cpf)
    {
        CriancaCom();

        var resultado = await _servico.BuscarPorCpfAsync(cpf, Dados.Profissional, CancellationToken.None);

        Assert.Equal(StatusOperacaoAutorizacao.Ok, resultado.Status);
        Assert.Equal(Dados.CriancaId, resultado.Resposta!.Id);
    }

    [Fact]
    public async Task Busca_de_cpf_nao_cadastrado_retorna_crianca_nao_encontrada()
    {
        CriancaCom();

        var resultado = await _servico.BuscarPorCpfAsync(CpfNaoCadastrado, Dados.Profissional, CancellationToken.None);

        Assert.Equal(StatusOperacaoAutorizacao.CriancaNaoEncontrada, resultado.Status);
    }

    [Fact]
    public async Task Busca_traz_identificacao_e_nome_dos_responsaveis_sem_autorizacao_quando_nunca_solicitou()
    {
        CriancaCom();

        var busca = (await _servico.BuscarPorCpfAsync(Dados.Cpf, Dados.Profissional, CancellationToken.None)).Resposta!;

        Assert.Equal("Helena Carvalho", busca.NomeCompleto);
        Assert.Equal(new DateOnly(2024, 5, 10), busca.DataNascimento);
        Assert.Equal(new[] { Dados.NomeDoResponsavel }, busca.Responsaveis.Select(r => r.Nome));
        Assert.Null(busca.Autorizacao);
    }

    [Fact]
    public async Task Busca_traz_a_solicitacao_mais_recente_do_proprio_profissional()
    {
        var negadaAntes = Dados.Negada(Dados.Agora.AddHours(-5));
        var pendenteAgora = Dados.Pendente(Dados.Agora.AddMinutes(-10));
        CriancaCom(negadaAntes, pendenteAgora, Dados.Aprovada(Dados.Agora, Dados.OutroProfissional));

        var autorizacao = (await _servico.BuscarPorCpfAsync(Dados.Cpf, Dados.Profissional, CancellationToken.None))
            .Resposta!.Autorizacao;

        Assert.NotNull(autorizacao);
        Assert.Equal(pendenteAgora.Id, autorizacao!.Id);
        Assert.Equal(StatusAutorizacao.Pendente, autorizacao.Status);
        Assert.Null(autorizacao.DataExpiracao);
    }

    [Fact]
    public async Task Busca_mostra_aprovacao_vencida_como_expirada()
    {
        var vencida = Dados.Aprovada(Dados.Agora.AddHours(-3));
        CriancaCom(vencida);

        var autorizacao = (await _servico.BuscarPorCpfAsync(Dados.Cpf, Dados.Profissional, CancellationToken.None))
            .Resposta!.Autorizacao!;

        Assert.Equal(StatusAutorizacao.Expirado, autorizacao.Status);
        Assert.Equal(vencida.DataExpiracao, autorizacao.DataExpiracao);
    }

    // ---------- Endpoint 11: solicitacao ----------

    [Fact]
    public async Task Solicitacao_fica_pendente_com_prazo_de_resposta_de_2_horas()
    {
        CriancaCom();

        var resultado = await Solicitar();

        Assert.Equal(StatusOperacaoAutorizacao.Ok, resultado.Status);
        var resposta = resultado.Resposta!;
        Assert.Equal(Dados.CriancaId, resposta.CriancaId);
        Assert.Equal(Dados.Profissional, resposta.ProfissionalId);
        Assert.Equal(StatusAutorizacao.Pendente, resposta.Status);
        Assert.Equal(Dados.Agora, resposta.DataSolicitacao);
        Assert.Equal(Dados.Agora.AddHours(2), resposta.PrazoResposta);
        Assert.Null(resposta.DataResposta);
        Assert.Null(resposta.DataExpiracao);

        var gravada = Assert.Single(_criancas.Obter(Dados.CriancaId).AutorizacoesAcesso);
        Assert.Equal(resposta.Id, gravada.Id);
        Assert.Equal(Dados.NomeDoProfissional, gravada.ProfissionalNome);
        Assert.Equal(Dados.Cnes, gravada.Cnes);
        Assert.Equal(Dados.Estabelecimento, gravada.Estabelecimento);
    }

    [Fact]
    public async Task Datas_sao_gravadas_em_milissegundos_como_no_mongodb()
    {
        CriancaCom();
        _relogio.Agora = new DateTimeOffset(Dados.Agora).AddTicks(1_234_567);

        var resposta = (await Solicitar()).Resposta!;

        Assert.Equal(Dados.Agora.AddMilliseconds(123), resposta.DataSolicitacao);
        Assert.Equal(DateTimeKind.Utc, resposta.DataSolicitacao.Kind);
    }

    [Fact]
    public async Task Solicitacao_notifica_cada_responsavel_com_o_nome_e_a_unidade_do_profissional()
    {
        var crianca = CriancaCom();
        crianca.Responsaveis.Add(Dados.OutroResponsavel);

        await Solicitar();

        Assert.Equal(new[] { Dados.ResponsavelVinculado, Dados.OutroResponsavel },
            _notificacoes.Criadas.Select(n => n.ResponsavelId));
        Assert.All(_notificacoes.Criadas, notificacao =>
        {
            Assert.Equal(TipoNotificacao.AutorizacaoAcesso, notificacao.Tipo);
            Assert.Equal(AutorizacaoAcessoService.TituloDaNotificacao, notificacao.Titulo);
            Assert.Equal(Dados.CriancaId, notificacao.CriancaId);
            Assert.Equal(Dados.Agora, notificacao.Data);
            Assert.False(notificacao.Lida);
            Assert.Equal(
                "Rodrigo Figueiredo (UBS Centro) pediu acesso aos dados de Helena. "
                + "Abra o aplicativo para aprovar ou negar. O pedido vale por 2 horas.",
                notificacao.Mensagem);
        });
    }

    [Fact]
    public async Task Solicitacao_sem_nome_no_token_usa_texto_generico_na_notificacao()
    {
        CriancaCom();

        await Solicitar(profissional: new ProfissionalSolicitante(Dados.Profissional, " ", null, ""));

        var notificacao = Assert.Single(_notificacoes.Criadas);
        Assert.StartsWith("Um profissional pediu acesso aos dados de Helena.", notificacao.Mensagem);
        Assert.Null(_criancas.Obter(Dados.CriancaId).AutorizacoesAcesso.Single().ProfissionalNome);
    }

    [Fact]
    public async Task Falha_ao_notificar_nao_desfaz_a_solicitacao()
    {
        CriancaCom();
        _notificacoes.Falhar = true;

        var resultado = await Solicitar();

        Assert.Equal(StatusOperacaoAutorizacao.Ok, resultado.Status);
        Assert.Single(_criancas.Obter(Dados.CriancaId).AutorizacoesAcesso);
    }

    [Fact]
    public async Task Solicitacao_com_outra_pendente_no_prazo_e_recusada()
    {
        CriancaCom(Dados.Pendente(Dados.Agora.AddMinutes(-30)));

        var resultado = await Solicitar();

        Assert.Equal(StatusOperacaoAutorizacao.SolicitacaoPendente, resultado.Status);
        Assert.Single(_criancas.Obter(Dados.CriancaId).AutorizacoesAcesso);
        Assert.Empty(_notificacoes.Criadas);
    }

    [Fact]
    public async Task Solicitacao_com_aprovacao_ainda_valida_e_recusada()
    {
        CriancaCom(Dados.Aprovada(Dados.Agora.AddMinutes(-30)));

        var resultado = await Solicitar();

        Assert.Equal(StatusOperacaoAutorizacao.AcessoJaConcedido, resultado.Status);
    }

    [Theory]
    [InlineData("negada")]
    [InlineData("aprovada ha 2 horas")]
    [InlineData("pendente sem resposta em 2 horas")]
    public async Task Profissional_pode_solicitar_de_novo_e_o_historico_e_mantido(string anterior)
    {
        var encerrada = anterior switch
        {
            "negada" => Dados.Negada(Dados.Agora.AddMinutes(-1)),
            "aprovada ha 2 horas" => Dados.Aprovada(Dados.Agora.AddHours(-2)),
            _ => Dados.Pendente(Dados.Agora.AddHours(-2))
        };
        CriancaCom(encerrada);

        var resultado = await Solicitar();

        Assert.Equal(StatusOperacaoAutorizacao.Ok, resultado.Status);
        var historico = _criancas.Obter(Dados.CriancaId).AutorizacoesAcesso;
        Assert.Equal(new[] { encerrada.Id, resultado.Resposta!.Id }, historico.Select(a => a.Id));
    }

    [Fact]
    public async Task Pendente_de_outro_profissional_nao_impede_a_solicitacao()
    {
        CriancaCom(Dados.Pendente(Dados.Agora.AddMinutes(-5), Dados.OutroProfissional));

        var resultado = await Solicitar();

        Assert.Equal(StatusOperacaoAutorizacao.Ok, resultado.Status);
    }

    [Theory]
    [InlineData("abc")]
    [InlineData("650000000000000000009999")]
    public async Task Solicitacao_para_crianca_inexistente_retorna_nao_encontrada(string criancaId)
    {
        var resultado = await Solicitar(criancaId);

        Assert.Equal(StatusOperacaoAutorizacao.CriancaNaoEncontrada, resultado.Status);
    }

    [Fact]
    public async Task Solicitacao_simultanea_do_mesmo_profissional_grava_somente_uma()
    {
        CriancaCom();
        var concorrente = Dados.Pendente(Dados.Agora);
        _criancas.AntesDaGravacao = () =>
        {
            _criancas.AntesDaGravacao = null;
            _criancas.Obter(Dados.CriancaId).AutorizacoesAcesso.Add(concorrente);
        };

        var resultado = await Solicitar();

        Assert.Equal(StatusOperacaoAutorizacao.SolicitacaoPendente, resultado.Status);
        Assert.Equal(concorrente.Id, Assert.Single(_criancas.Obter(Dados.CriancaId).AutorizacoesAcesso).Id);
        Assert.Empty(_notificacoes.Criadas);
    }

    // ---------- Endpoint 12: consulta da situacao ----------

    [Theory]
    [InlineData(Dados.Profissional, TiposUsuario.Profissional)]
    [InlineData(Dados.ResponsavelVinculado, TiposUsuario.Responsavel)]
    public async Task Profissional_solicitante_e_responsavel_vinculado_consultam_a_solicitacao(string usuarioId, string tipo)
    {
        var pendente = Dados.Pendente(Dados.Agora.AddMinutes(-5));
        CriancaCom(pendente);

        var resultado = await _servico.ConsultarAsync(Dados.CriancaId, pendente.Id, usuarioId, tipo, CancellationToken.None);

        Assert.Equal(StatusOperacaoAutorizacao.Ok, resultado.Status);
        Assert.Equal(StatusAutorizacao.Pendente, resultado.Resposta!.Status);
    }

    [Theory]
    [InlineData(Dados.OutroProfissional, TiposUsuario.Profissional)]
    [InlineData(Dados.OutroResponsavel, TiposUsuario.Responsavel)]
    [InlineData(Dados.Profissional, "administrador")]
    public async Task Terceiros_nao_consultam_a_solicitacao(string usuarioId, string tipo)
    {
        var pendente = Dados.Pendente(Dados.Agora.AddMinutes(-5));
        CriancaCom(pendente);

        var resultado = await _servico.ConsultarAsync(Dados.CriancaId, pendente.Id, usuarioId, tipo, CancellationToken.None);

        Assert.Equal(StatusOperacaoAutorizacao.SemPermissao, resultado.Status);
        Assert.Null(resultado.Resposta);
    }

    [Theory]
    [InlineData("650000000000000000009999")]
    [InlineData("nao-e-um-id")]
    public async Task Consulta_de_solicitacao_inexistente_retorna_nao_encontrada(string autorizacaoId)
    {
        CriancaCom(Dados.Pendente(Dados.Agora));

        var resultado = await _servico.ConsultarAsync(
            Dados.CriancaId, autorizacaoId, Dados.Profissional, TiposUsuario.Profissional, CancellationToken.None);

        Assert.Equal(StatusOperacaoAutorizacao.SolicitacaoNaoEncontrada, resultado.Status);
    }

    [Fact]
    public async Task Consulta_mostra_expirado_sem_alterar_o_que_esta_gravado()
    {
        var aprovada = Dados.Aprovada(Dados.Agora);
        CriancaCom(aprovada);
        _relogio.Avancar(TimeSpan.FromHours(2));

        var resposta = (await _servico.ConsultarAsync(
            Dados.CriancaId, aprovada.Id, Dados.Profissional, TiposUsuario.Profissional, CancellationToken.None)).Resposta!;

        Assert.Equal(StatusAutorizacao.Expirado, resposta.Status);
        Assert.Equal(Dados.Agora.AddHours(2), resposta.DataExpiracao);
        Assert.Equal(StatusAutorizacao.Aprovado, aprovada.Status);
    }

    // ---------- Endpoint 13: solicitacoes do responsavel ----------

    [Fact]
    public async Task Lista_as_solicitacoes_das_criancas_do_responsavel_da_mais_recente_para_a_mais_antiga()
    {
        var antiga = Dados.Negada(Dados.Agora.AddDays(-2));
        var recente = Dados.Pendente(Dados.Agora.AddMinutes(-5), Dados.OutroProfissional);
        CriancaCom(antiga);
        var irma = Dados.NovaCrianca(id: OutraCrianca, autorizacoes: new[] { Dados.Aprovada(Dados.Agora.AddHours(-1)) });
        irma.NomeCompleto = "Lia Carvalho";
        _criancas.Adicionar(irma);
        var deOutraFamilia = Dados.NovaCrianca(id: "650000000000000000000103", autorizacoes: new[] { Dados.Pendente(Dados.Agora) });
        deOutraFamilia.Responsaveis = new List<string> { Dados.OutroResponsavel };
        _criancas.Adicionar(deOutraFamilia);
        _criancas.Obter(Dados.CriancaId).AutorizacoesAcesso.Add(recente);

        var lista = (await Listar()).Resposta!;

        Assert.Equal(new[] { recente.Id, irma.AutorizacoesAcesso[0].Id, antiga.Id }, lista.Select(s => s.Id));
        Assert.Equal(new[] { "Helena Carvalho", "Lia Carvalho", "Helena Carvalho" }, lista.Select(s => s.NomeCrianca));

        var primeira = lista[0];
        Assert.Equal(Dados.CriancaId, primeira.CriancaId);
        Assert.Equal(Dados.OutroProfissional, primeira.Profissional.Id);
        Assert.Equal(Dados.NomeDoProfissional, primeira.Profissional.Nome);
        Assert.Equal(Dados.Estabelecimento, primeira.Profissional.Estabelecimento);
        Assert.Equal(StatusAutorizacao.Pendente, primeira.Status);
    }

    [Theory]
    [InlineData("pendente", 0)]
    [InlineData("aprovado", 1)]
    [InlineData("negado", 2)]
    [InlineData("expirado", 3)]
    [InlineData(" EXPIRADO ", 3)]
    public async Task Lista_filtra_pelo_status_calculado(string filtro, int esperada)
    {
        var autorizacoes = new[]
        {
            Dados.Pendente(Dados.Agora.AddMinutes(-10)),
            Dados.Aprovada(Dados.Agora.AddMinutes(-20), Dados.OutroProfissional),
            Dados.Negada(Dados.Agora.AddHours(-1), "650000000000000000000013"),
            Dados.Aprovada(Dados.Agora.AddHours(-3), "650000000000000000000014")
        };
        CriancaCom(autorizacoes);

        var lista = (await Listar(filtro)).Resposta!;

        Assert.Equal(autorizacoes[esperada].Id, Assert.Single(lista).Id);
    }

    [Fact]
    public async Task Responsavel_nao_lista_solicitacoes_de_outra_conta()
    {
        CriancaCom(Dados.Pendente(Dados.Agora));

        var resultado = await _servico.ListarDoResponsavelAsync(
            Dados.ResponsavelVinculado, Dados.OutroResponsavel, null, CancellationToken.None);

        Assert.Equal(StatusOperacaoAutorizacao.SemPermissao, resultado.Status);
    }

    [Fact]
    public async Task Filtro_de_status_desconhecido_e_recusado()
    {
        var resultado = await Listar("revogado");

        Assert.Equal(StatusOperacaoAutorizacao.FiltroDeStatusInvalido, resultado.Status);
    }

    [Fact]
    public async Task Responsavel_inexistente_retorna_nao_encontrado()
    {
        var resultado = await Listar(responsavelId: Dados.OutroResponsavel);

        Assert.Equal(StatusOperacaoAutorizacao.ResponsavelNaoEncontrado, resultado.Status);
    }

    [Fact]
    public async Task Lista_vazia_quando_nao_ha_solicitacoes()
    {
        CriancaCom();

        var resultado = await Listar();

        Assert.Equal(StatusOperacaoAutorizacao.Ok, resultado.Status);
        Assert.Empty(resultado.Resposta!);
    }

    // ---------- Endpoint 15: situacao do acesso do profissional ----------

    [Fact]
    public async Task Profissional_lista_a_solicitacao_mais_recente_de_cada_crianca()
    {
        var negadaAntes = Dados.Negada(Dados.Agora.AddHours(-5));
        var pendente = Dados.Pendente(Dados.Agora);
        CriancaCom(negadaAntes, pendente, Dados.Aprovada(Dados.Agora, Dados.OutroProfissional));
        var aprovada = Dados.Aprovada(Dados.Agora.AddMinutes(-30));
        _criancas.Adicionar(Dados.NovaCrianca(id: OutraCrianca, autorizacoes: new[] { aprovada }));

        var resultado = await ListarDoProfissional();

        Assert.Equal(StatusOperacaoAutorizacao.Ok, resultado.Status);
        var lista = resultado.Resposta!;
        Assert.Equal(new[] { pendente.Id, aprovada.Id }, lista.Select(s => s.Id));
        Assert.Equal(new[] { Dados.CriancaId, OutraCrianca }, lista.Select(s => s.CriancaId));
        Assert.Equal(new[] { StatusAutorizacao.Pendente, StatusAutorizacao.Aprovado }, lista.Select(s => s.Status));
        Assert.All(lista, s => Assert.Equal("Helena Carvalho", s.NomeCrianca));
        Assert.Equal(pendente.PrazoResposta, lista[0].PrazoResposta);
        Assert.Equal(aprovada.DataExpiracao, lista[1].DataExpiracao);
    }

    [Fact]
    public async Task Lista_do_profissional_calcula_expirado_na_leitura()
    {
        var semResposta = Dados.Pendente(Dados.Agora.AddHours(-3));
        CriancaCom(semResposta);
        var vencida = Dados.Aprovada(Dados.Agora.AddHours(-3));
        _criancas.Adicionar(Dados.NovaCrianca(id: OutraCrianca, autorizacoes: new[] { vencida }));

        var lista = (await ListarDoProfissional()).Resposta!;

        Assert.All(lista, s => Assert.Equal(StatusAutorizacao.Expirado, s.Status));
        Assert.Equal(2, lista.Count);
    }

    [Theory]
    [InlineData("pendente", StatusAutorizacao.Pendente)]
    [InlineData("APROVADO", StatusAutorizacao.Aprovado)]
    [InlineData(" negado ", StatusAutorizacao.Negado)]
    [InlineData("expirado", StatusAutorizacao.Expirado)]
    public async Task Lista_do_profissional_filtra_pelo_status_calculado(string filtro, string esperado)
    {
        CriancaCom(Dados.Pendente(Dados.Agora));
        _criancas.Adicionar(Dados.NovaCrianca(id: OutraCrianca, autorizacoes: new[] { Dados.Aprovada(Dados.Agora) }));
        _criancas.Adicionar(Dados.NovaCrianca(id: "650000000000000000000103", autorizacoes: new[] { Dados.Negada(Dados.Agora) }));
        _criancas.Adicionar(Dados.NovaCrianca(
            id: "650000000000000000000104",
            autorizacoes: new[] { Dados.Pendente(Dados.Agora.AddHours(-3)) }));

        var lista = (await ListarDoProfissional(filtro)).Resposta!;

        Assert.Equal(esperado, Assert.Single(lista).Status);
    }

    [Fact]
    public async Task Lista_do_profissional_nao_mostra_solicitacoes_de_outro_profissional()
    {
        CriancaCom(Dados.Aprovada(Dados.Agora, Dados.OutroProfissional));

        var resultado = await ListarDoProfissional();

        Assert.Equal(StatusOperacaoAutorizacao.Ok, resultado.Status);
        Assert.Empty(resultado.Resposta!);
    }

    [Fact]
    public async Task Lista_do_profissional_recusa_filtro_de_status_desconhecido()
    {
        var resultado = await ListarDoProfissional("revogado");

        Assert.Equal(StatusOperacaoAutorizacao.FiltroDeStatusInvalido, resultado.Status);
    }

    // ---------- Endpoint 14: resposta do responsavel ----------

    [Fact]
    public async Task Aprovar_libera_o_acesso_por_2_horas_a_partir_da_resposta()
    {
        var pendente = Dados.Pendente(Dados.Agora);
        CriancaCom(pendente);
        _relogio.Avancar(TimeSpan.FromMinutes(30));

        var resposta = (await Responder(pendente.Id, "aprovado")).Resposta!;

        var respondidaEm = Dados.Agora.AddMinutes(30);
        Assert.Equal(StatusAutorizacao.Aprovado, resposta.Status);
        Assert.Equal(respondidaEm, resposta.DataResposta);
        Assert.Equal(respondidaEm.AddHours(2), resposta.DataExpiracao);
        Assert.Equal(StatusAutorizacao.Aprovado, pendente.Status);
        Assert.Equal(respondidaEm.AddHours(2), pendente.DataExpiracao);

        Assert.Equal(StatusAcessoCrianca.Permitido, await AcessoDoProfissional());
        _relogio.Avancar(TimeSpan.FromHours(2));
        Assert.Equal(StatusAcessoCrianca.AutorizacaoExpirada, await AcessoDoProfissional());
    }

    [Fact]
    public async Task Negar_nao_libera_acesso_e_nao_define_expiracao()
    {
        var pendente = Dados.Pendente(Dados.Agora);
        CriancaCom(pendente);

        var resposta = (await Responder(pendente.Id, "negado")).Resposta!;

        Assert.Equal(StatusAutorizacao.Negado, resposta.Status);
        Assert.Equal(Dados.Agora, resposta.DataResposta);
        Assert.Null(resposta.DataExpiracao);
        Assert.Equal(StatusAcessoCrianca.AutorizacaoNaoConcedida, await AcessoDoProfissional());
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("pendente")]
    [InlineData("expirado")]
    [InlineData("talvez")]
    public async Task Status_de_resposta_diferente_de_aprovado_ou_negado_e_recusado(string? status)
    {
        var pendente = Dados.Pendente(Dados.Agora);
        CriancaCom(pendente);

        var resultado = await Responder(pendente.Id, status);

        Assert.Equal(StatusOperacaoAutorizacao.StatusInvalido, resultado.Status);
        Assert.Equal(StatusAutorizacao.Pendente, pendente.Status);
    }

    [Theory]
    [InlineData("APROVADO", StatusAutorizacao.Aprovado)]
    [InlineData(" Negado ", StatusAutorizacao.Negado)]
    public async Task Status_de_resposta_ignora_maiusculas_e_espacos(string status, string esperado)
    {
        var pendente = Dados.Pendente(Dados.Agora);
        CriancaCom(pendente);

        var resultado = await Responder(pendente.Id, status);

        Assert.Equal(esperado, resultado.Resposta!.Status);
    }

    [Fact]
    public async Task Responsavel_nao_vinculado_nao_responde()
    {
        var pendente = Dados.Pendente(Dados.Agora);
        CriancaCom(pendente);

        var resultado = await Responder(pendente.Id, "aprovado", Dados.OutroResponsavel);

        Assert.Equal(StatusOperacaoAutorizacao.SemPermissao, resultado.Status);
        Assert.Equal(StatusAutorizacao.Pendente, pendente.Status);
    }

    [Fact]
    public async Task Responsavel_nao_responde_solicitacao_de_outra_crianca_pela_rota_da_sua()
    {
        CriancaCom();
        var deOutraCrianca = Dados.Pendente(Dados.Agora);
        _criancas.Adicionar(Dados.NovaCrianca(id: OutraCrianca, autorizacoes: new[] { deOutraCrianca }));

        var resultado = await Responder(deOutraCrianca.Id, "aprovado", criancaId: Dados.CriancaId);

        Assert.Equal(StatusOperacaoAutorizacao.SolicitacaoNaoEncontrada, resultado.Status);
        Assert.Equal(StatusAutorizacao.Pendente, deOutraCrianca.Status);
    }

    [Theory]
    [InlineData(StatusAutorizacao.Aprovado)]
    [InlineData(StatusAutorizacao.Negado)]
    public async Task Solicitacao_ja_respondida_nao_pode_ser_alterada(string novaResposta)
    {
        var aprovada = Dados.Aprovada(Dados.Agora.AddMinutes(-10));
        CriancaCom(aprovada);

        var resultado = await Responder(aprovada.Id, novaResposta);

        Assert.Equal(StatusOperacaoAutorizacao.SolicitacaoJaRespondida, resultado.Status);
        Assert.Equal(StatusAutorizacao.Aprovado, aprovada.Status);
        Assert.Equal(Dados.Agora.AddMinutes(-10), aprovada.DataResposta);
    }

    [Fact]
    public async Task Solicitacao_sem_resposta_em_2_horas_nao_pode_mais_ser_aprovada()
    {
        var pendente = Dados.Pendente(Dados.Agora);
        CriancaCom(pendente);
        _relogio.Avancar(TimeSpan.FromHours(2));

        var resultado = await Responder(pendente.Id, "aprovado");

        Assert.Equal(StatusOperacaoAutorizacao.SolicitacaoExpirada, resultado.Status);
        Assert.Equal(StatusAutorizacao.Pendente, pendente.Status);
        Assert.Equal(StatusAcessoCrianca.AutorizacaoNaoConcedida, await AcessoDoProfissional());
    }

    [Fact]
    public async Task Quando_dois_responsaveis_respondem_juntos_vale_a_primeira_resposta()
    {
        var pendente = Dados.Pendente(Dados.Agora);
        CriancaCom(pendente).Responsaveis.Add(Dados.OutroResponsavel);
        _criancas.AntesDaGravacao = () =>
        {
            _criancas.AntesDaGravacao = null;
            pendente.Status = StatusAutorizacao.Negado;
            pendente.DataResposta = Dados.Agora;
        };

        var resultado = await Responder(pendente.Id, "aprovado");

        Assert.Equal(StatusOperacaoAutorizacao.SolicitacaoJaRespondida, resultado.Status);
        Assert.Equal(StatusAutorizacao.Negado, pendente.Status);
        Assert.Null(pendente.DataExpiracao);
    }
}
