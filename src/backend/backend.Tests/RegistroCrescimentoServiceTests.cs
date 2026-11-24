using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;

namespace ImuniKids.Backend.Tests;

public class RegistroCrescimentoServiceTests
{
    private readonly CriancaRepositoryFake _repositorio = new();
    private readonly RegistroCrescimentoService _servico;

    public RegistroCrescimentoServiceTests()
    {
        var relogio = new RelogioFake(Dados.Agora);
        var acesso = new AcessoCriancaService(_repositorio, relogio);
        _servico = new RegistroCrescimentoService(acesso, _repositorio, relogio);
    }

    private static RegistrarCrescimentoRequest NovoRequest(DateOnly? dataConsulta = null) => new()
    {
        DataConsulta = dataConsulta ?? new DateOnly(2026, 9, 2),
        Peso = 12.4,
        Altura = 87.5,
        PerimetroCefalico = 47.4
    };

    private Crianca CriancaComAcessoDoProfissional()
    {
        var crianca = Dados.NovaCrianca(autorizacoes: new[] { Dados.Aprovada(Dados.Agora) });
        _repositorio.Adicionar(crianca);
        return crianca;
    }

    private Task<ResultadoRegistroCrescimento> Registrar(
        RegistrarCrescimentoRequest? request = null,
        string usuarioId = Dados.Profissional,
        string tipoUsuario = TiposUsuario.Profissional,
        string criancaId = Dados.CriancaId) =>
        _servico.RegistrarAsync(
            criancaId, usuarioId, tipoUsuario, request ?? NovoRequest(), CancellationToken.None);

    [Fact]
    public async Task Profissional_autorizado_grava_o_registro_na_crianca()
    {
        var crianca = CriancaComAcessoDoProfissional();

        var resultado = await Registrar();

        Assert.Equal(StatusAcessoCrianca.Permitido, resultado.Status);
        Assert.False(resultado.DadosForamInvalidos);

        var gravado = Assert.Single(crianca.Crescimento);
        Assert.Equal(new DateOnly(2026, 9, 2), gravado.DataConsulta);
        Assert.Equal(12.4, gravado.Peso);
        Assert.Equal(87.5, gravado.Altura);
        Assert.Equal(47.4, gravado.PerimetroCefalico);
        Assert.Equal(Dados.Profissional, gravado.ProfissionalId);
    }

    [Fact]
    public async Task Grava_a_consulta_de_origem_a_partir_da_autorizacao_aprovada()
    {
        var crianca = CriancaComAcessoDoProfissional();
        var autorizacao = Assert.Single(crianca.AutorizacoesAcesso);

        await Registrar();

        var gravado = Assert.Single(crianca.Crescimento);
        Assert.Equal(autorizacao.Id, gravado.AutorizacaoId);
        Assert.Equal(Dados.Cnes, gravado.Cnes);
        Assert.Equal(Dados.Estabelecimento, gravado.Estabelecimento);
        Assert.Equal(Dados.NomeDoProfissional, gravado.ProfissionalNome);
    }

    [Fact]
    public async Task Devolve_o_registro_com_idade_em_meses_e_imc_calculados()
    {
        var crianca = CriancaComAcessoDoProfissional();

        var resultado = await Registrar();

        var item = resultado.Registro;
        Assert.NotNull(item);
        Assert.Equal(Assert.Single(crianca.Crescimento).Id, item!.Id);
        Assert.Equal(new DateOnly(2026, 9, 2), item.DataConsulta);
        Assert.Equal(27, item.IdadeMeses);
        Assert.Equal(16.2, item.Imc);
        Assert.Equal(12.4, item.Peso);
        Assert.Equal(87.5, item.Altura);
        Assert.Equal(47.4, item.PerimetroCefalico);
    }

    [Fact]
    public async Task Profissional_sem_autorizacao_nao_grava()
    {
        var crianca = Dados.NovaCrianca();
        _repositorio.Adicionar(crianca);

        var resultado = await Registrar();

        Assert.Equal(StatusAcessoCrianca.AutorizacaoNaoConcedida, resultado.Status);
        Assert.Null(resultado.Registro);
        Assert.Empty(crianca.Crescimento);
    }

    [Fact]
    public async Task Profissional_com_autorizacao_expirada_nao_grava()
    {
        var crianca = Dados.NovaCrianca(autorizacoes: new[] { Dados.Aprovada(Dados.Agora.AddHours(-3)) });
        _repositorio.Adicionar(crianca);

        var resultado = await Registrar();

        Assert.Equal(StatusAcessoCrianca.AutorizacaoExpirada, resultado.Status);
        Assert.Empty(crianca.Crescimento);
    }

    [Fact]
    public async Task Responsavel_nao_vinculado_nao_grava()
    {
        var crianca = Dados.NovaCrianca();
        _repositorio.Adicionar(crianca);

        var resultado = await Registrar(usuarioId: Dados.OutroResponsavel, tipoUsuario: TiposUsuario.Responsavel);

        Assert.Equal(StatusAcessoCrianca.SemPermissao, resultado.Status);
        Assert.Empty(crianca.Crescimento);
    }

    [Fact]
    public async Task Crianca_inexistente_retorna_nao_encontrada()
    {
        var resultado = await Registrar();

        Assert.Equal(StatusAcessoCrianca.CriancaNaoEncontrada, resultado.Status);
        Assert.Null(resultado.Registro);
    }

    [Fact]
    public async Task Id_invalido_retorna_nao_encontrada()
    {
        var resultado = await Registrar(criancaId: "abc");

        Assert.Equal(StatusAcessoCrianca.CriancaNaoEncontrada, resultado.Status);
    }

    [Fact]
    public async Task Data_futura_e_recusada_e_nao_grava()
    {
        var crianca = CriancaComAcessoDoProfissional();

        var resultado = await Registrar(NovoRequest(new DateOnly(2026, 9, 29)));

        Assert.True(resultado.DadosForamInvalidos);
        Assert.Null(resultado.Registro);
        Assert.Empty(crianca.Crescimento);
    }

    [Fact]
    public async Task Data_anterior_ao_nascimento_e_recusada_e_nao_grava()
    {
        var crianca = CriancaComAcessoDoProfissional();

        var resultado = await Registrar(NovoRequest(new DateOnly(2024, 5, 9)));

        Assert.True(resultado.DadosForamInvalidos);
        Assert.Empty(crianca.Crescimento);
    }

    [Theory]
    [InlineData("2026-09-28")]
    [InlineData("2024-05-10")]
    public async Task Aceita_a_data_de_hoje_e_a_data_de_nascimento(string data)
    {
        var crianca = CriancaComAcessoDoProfissional();

        var resultado = await Registrar(NovoRequest(DateOnly.Parse(data)));

        Assert.False(resultado.DadosForamInvalidos);
        Assert.Single(crianca.Crescimento);
    }
}