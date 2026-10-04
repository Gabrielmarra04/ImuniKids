using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;

namespace ImuniKids.Backend.Tests;

public class AcessoCriancaServiceTests
{
    private readonly CriancaRepositoryFake _repositorio = new();
    private readonly AcessoCriancaService _servico;

    public AcessoCriancaServiceTests()
    {
        _servico = new AcessoCriancaService(_repositorio);
    }

    private Task<ResultadoAcessoCrianca> Verificar(string usuarioId, string tipo, string criancaId = Dados.CriancaId) =>
        _servico.VerificarAsync(criancaId, usuarioId, tipo, CancellationToken.None);

    [Fact]
    public async Task Responsavel_vinculado_a_crianca_tem_acesso()
    {
        _repositorio.Adicionar(Dados.NovaCrianca());

        var resultado = await Verificar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        Assert.Equal(StatusAcessoCrianca.Permitido, resultado.Status);
        Assert.NotNull(resultado.Crianca);
    }

    [Fact]
    public async Task Responsavel_nao_vinculado_a_crianca_e_negado()
    {
        _repositorio.Adicionar(Dados.NovaCrianca());

        var resultado = await Verificar(Dados.OutroResponsavel, TiposUsuario.Responsavel);

        Assert.Equal(StatusAcessoCrianca.SemPermissao, resultado.Status);
        Assert.Null(resultado.Crianca);
    }

    [Fact]
    public async Task Crianca_inexistente_retorna_nao_encontrada()
    {
        var resultado = await Verificar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        Assert.Equal(StatusAcessoCrianca.CriancaNaoEncontrada, resultado.Status);
    }

    [Theory]
    [InlineData("abc")]
    [InlineData("123")]
    [InlineData("650000000000000000000zzz")]
    public async Task Id_que_nao_e_objectid_retorna_nao_encontrada_sem_consultar_o_banco(string criancaId)
    {
        var resultado = await Verificar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel, criancaId);

        Assert.Equal(StatusAcessoCrianca.CriancaNaoEncontrada, resultado.Status);
        Assert.Equal(0, _repositorio.Consultas);
    }

    [Theory]
    [InlineData(TiposUsuario.Profissional)]
    [InlineData("administrador")]
    [InlineData("")]
    public async Task Somente_o_responsavel_tem_acesso(string tipo)
    {
        _repositorio.Adicionar(Dados.NovaCrianca());

        var resultado = await Verificar(Dados.ResponsavelVinculado, tipo);

        Assert.Equal(StatusAcessoCrianca.SemPermissao, resultado.Status);
    }
}
