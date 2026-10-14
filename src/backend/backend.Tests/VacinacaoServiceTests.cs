using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;

namespace ImuniKids.Backend.Tests;

public class VacinacaoServiceTests
{
    private readonly CriancaRepositoryFake _repositorio = new();
    private readonly VacinacaoService _servico;

    public VacinacaoServiceTests()
    {
        var acesso = new AcessoCriancaService(_repositorio, new RelogioFake(Dados.Agora));
        _servico = new VacinacaoService(acesso, _repositorio);
    }

    private Task<ResultadoListaVacinacao> Listar(string responsavelId = Dados.ResponsavelVinculado) =>
        _servico.ListarAsync(Dados.CriancaId, responsavelId, TiposUsuario.Responsavel, CancellationToken.None);

    [Fact]
    public async Task Lista_da_mais_recente_para_a_mais_antiga_e_desempata_pelo_nome_da_vacina()
    {
        _repositorio.Adicionar(Dados.NovaCrianca(new[]
        {
            Dados.Vacina("Hepatite B", new DateOnly(2026, 9, 2)),
            Dados.Vacina("BCG", new DateOnly(2026, 9, 2)),
            Dados.Vacina("Pentavalente", new DateOnly(2026, 11, 2)),
            Dados.Vacina("Polio", new DateOnly(2026, 7, 2))
        }));

        var resultado = await Listar();

        Assert.Equal(StatusAcessoCrianca.Permitido, resultado.Status);
        Assert.Equal(new[] { "Pentavalente", "BCG", "Hepatite B", "Polio" }, resultado.Vacinacoes.Select(v => v.Vacina));
    }

    [Fact]
    public async Task Copia_os_campos_do_contrato_do_endpoint_5()
    {
        var vacinacao = Dados.Vacina("BCG", new DateOnly(2026, 9, 2), dose: "Unica", lote: "ABC123");
        _repositorio.Adicionar(Dados.NovaCrianca(new[] { vacinacao }));

        var resultado = await Listar();

        var item = Assert.Single(resultado.Vacinacoes);
        Assert.Equal(vacinacao.Id, item.Id);
        Assert.Equal("BCG", item.Vacina);
        Assert.Equal(new DateOnly(2026, 9, 2), item.DataAplicacao);
        Assert.Equal("ABC123", item.Lote);
        Assert.Equal("Unica", item.Dose);
        Assert.NotNull(item.Profissional);
        Assert.Equal(Dados.Profissional, item.Profissional!.Id);
        Assert.Equal(Dados.NomeDoProfissional, item.Profissional.Nome);
    }

    [Fact]
    public async Task Registro_sem_nome_do_profissional_traz_o_id_e_nome_nulo()
    {
        _repositorio.Adicionar(Dados.NovaCrianca(new[]
        {
            Dados.Vacina("BCG", new DateOnly(2026, 9, 2), profissionalNome: null)
        }));

        var resultado = await Listar();

        var profissional = Assert.Single(resultado.Vacinacoes).Profissional;
        Assert.NotNull(profissional);
        Assert.Equal(Dados.Profissional, profissional!.Id);
        Assert.Null(profissional.Nome);
    }

    [Fact]
    public async Task Vacina_sem_profissional_registrado_traz_profissional_nulo()
    {
        _repositorio.Adicionar(Dados.NovaCrianca(new[]
        {
            Dados.Vacina("BCG", new DateOnly(2026, 9, 2), profissionalId: string.Empty, profissionalNome: null)
        }));

        var resultado = await Listar();

        Assert.Null(Assert.Single(resultado.Vacinacoes).Profissional);
    }

    [Fact]
    public async Task Crianca_sem_vacinas_retorna_lista_vazia_e_nao_erro()
    {
        _repositorio.Adicionar(Dados.NovaCrianca());

        var resultado = await Listar();

        Assert.Equal(StatusAcessoCrianca.Permitido, resultado.Status);
        Assert.Empty(resultado.Vacinacoes);
    }

    [Fact]
    public async Task Acesso_negado_nao_devolve_nenhuma_vacinacao()
    {
        _repositorio.Adicionar(Dados.NovaCrianca(new[] { Dados.Vacina("BCG", new DateOnly(2026, 9, 2)) }));

        var resultado = await Listar(Dados.OutroResponsavel);

        Assert.Equal(StatusAcessoCrianca.SemPermissao, resultado.Status);
        Assert.Empty(resultado.Vacinacoes);
    }

    private static ImuniKids.Backend.DTOs.RegistrarVacinacaoRequest NovoRequest() => new()
    {
        Vacina = "BCG",
        DataAplicacao = new DateOnly(2026, 9, 2),
        Lote = "ABC123",
        Dose = "Unica"
    };

    private Task<ResultadoRegistroVacinacao> Registrar(
        string usuarioId = Dados.ResponsavelVinculado,
        string criancaId = Dados.CriancaId) =>
        _servico.RegistrarAsync(
            criancaId, usuarioId, TiposUsuario.Responsavel, null, NovoRequest(), CancellationToken.None);

    [Fact]
    public async Task Registro_com_acesso_negado_nao_grava_a_vacinacao()
    {
        var crianca = Dados.NovaCrianca();
        _repositorio.Adicionar(crianca);

        var resultado = await Registrar(Dados.OutroResponsavel);

        Assert.Equal(StatusAcessoCrianca.SemPermissao, resultado.Status);
        Assert.Null(resultado.Vacinacao);
        Assert.Empty(crianca.Vacinacoes);
    }

    [Fact]
    public async Task Registro_em_crianca_inexistente_retorna_nao_encontrada()
    {
        var resultado = await Registrar();

        Assert.Equal(StatusAcessoCrianca.CriancaNaoEncontrada, resultado.Status);
        Assert.Null(resultado.Vacinacao);
    }

    [Fact]
    public async Task Registro_com_id_invalido_retorna_nao_encontrada()
    {
        var resultado = await Registrar(criancaId: "abc");

        Assert.Equal(StatusAcessoCrianca.CriancaNaoEncontrada, resultado.Status);
        Assert.Null(resultado.Vacinacao);
    }

    [Fact]
    public async Task Registro_com_acesso_permitido_grava_a_vacinacao_na_crianca_e_devolve_o_contrato()
    {
        var crianca = Dados.NovaCrianca();
        _repositorio.Adicionar(crianca);

        var resultado = await Registrar();

        Assert.Equal(StatusAcessoCrianca.Permitido, resultado.Status);

        var gravada = Assert.Single(crianca.Vacinacoes);
        Assert.Equal("BCG", gravada.Vacina);
        Assert.Equal(new DateOnly(2026, 9, 2), gravada.DataAplicacao);
        Assert.Equal("ABC123", gravada.Lote);
        Assert.Equal("Unica", gravada.Dose);

        Assert.NotNull(resultado.Vacinacao);
        Assert.Equal(gravada.Id, resultado.Vacinacao!.Id);
        Assert.Equal("BCG", resultado.Vacinacao.Vacina);
        Assert.Equal("ABC123", resultado.Vacinacao.Lote);
    }
}
