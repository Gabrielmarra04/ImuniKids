
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;
using Xunit;

namespace ImuniKids.Backend.Tests;

public class MarcoDesenvolvimentoServiceTests
{
    private const string CriancaId = "650000000000000000000101";
    private const string ResponsavelId = "650000000000000000000001";
    private const string ProfissionalId = "650000000000000000000011";

    private readonly MarcoRepositoryFake _repositorio = new();
    private readonly MarcoDesenvolvimentoService _servico;

    public MarcoDesenvolvimentoServiceTests()
    {
        _servico = new MarcoDesenvolvimentoService(_repositorio);
    }

    private static UsuarioAutenticado Responsavel() =>
        new(ResponsavelId, UsuarioAutenticado.TipoResponsavel);

    private static UsuarioAutenticado Profissional() =>
        new(ProfissionalId, UsuarioAutenticado.TipoProfissional);

    private Crianca CriancaComResponsavel() => new()
    {
        Id = CriancaId,
        NomeCompleto = "Criança de teste",
        Responsaveis = new List<string> { ResponsavelId }
    };

    [Fact]
    public async Task Listar_com_responsavel_vinculado_retorna_ok()
    {
        _repositorio.Adicionar(CriancaComResponsavel());

        var resultado = await _servico.ListarAsync(
            CriancaId, Responsavel(), CancellationToken.None);

        Assert.Equal(StatusMarcoDesenvolvimento.Ok, resultado.Status);
        Assert.Empty(Assert.IsType<List<MarcoDesenvolvimento>>(resultado.Dados));
    }

    [Fact]
    public async Task Registrar_com_responsavel_retorna_sem_acesso()
    {
        _repositorio.Adicionar(CriancaComResponsavel());

        var request = new CriarMarcoDesenvolvimentoRequest
        {
            FaixaEtaria = "12 a 18 meses",
            DataAvaliacao = new DateOnly(2026, 10, 9),
            Marcos = new List<MarcoAvaliadoRequest>()
        };

        var resultado = await _servico.RegistrarAsync(
            CriancaId, request, Responsavel(), CancellationToken.None);

        Assert.Equal(StatusMarcoDesenvolvimento.SemAcesso, resultado.Status);
    }

    [Fact]
    public async Task Registrar_com_profissional_sem_autorizacao_retorna_sem_acesso()
    {
        _repositorio.Adicionar(CriancaComResponsavel());

        var request = new CriarMarcoDesenvolvimentoRequest
        {
            FaixaEtaria = "12 a 18 meses",
            DataAvaliacao = new DateOnly(2026, 10, 9),
            Marcos = new List<MarcoAvaliadoRequest>()
        };

        var resultado = await _servico.RegistrarAsync(
            CriancaId, request, Profissional(), CancellationToken.None);

        Assert.Equal(StatusMarcoDesenvolvimento.SemAcesso, resultado.Status);
    }

    [Fact]
    public async Task Listar_com_id_invalido_retorna_id_invalido()
    {
        var resultado = await _servico.ListarAsync(
            "id-invalido", Responsavel(), CancellationToken.None);

        Assert.Equal(StatusMarcoDesenvolvimento.IdInvalido, resultado.Status);
    }
}
