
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

    private static readonly DateTime Agora = new(2026, 11, 6, 12, 0, 0, DateTimeKind.Utc);

    private readonly RelogioFake _relogio = new(new DateTimeOffset(Agora));
    private readonly MarcoRepositoryFake _repositorio = new();
    private readonly MarcoDesenvolvimentoService _servico;

    public MarcoDesenvolvimentoServiceTests()
    {
        _servico = new MarcoDesenvolvimentoService(_repositorio, _relogio);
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

    private Crianca CriancaComSolicitacao(string status, DateTime? dataExpiracao = null)
    {
        var crianca = CriancaComResponsavel();
        crianca.AutorizacoesAcesso.Add(new AutorizacaoAcesso
        {
            ProfissionalId = ProfissionalId,
            Status = status,
            DataSolicitacao = Agora.AddMinutes(-30),
            PrazoResposta = Agora.AddMinutes(90),
            DataExpiracao = dataExpiracao
        });
        return crianca;
    }

    private static CriarMarcoDesenvolvimentoRequest NovaAvaliacao() => new()
    {
        FaixaEtaria = "12 a 18 meses",
        DataAvaliacao = new DateOnly(2026, 11, 6),
        Marcos = new List<MarcoAvaliadoRequest>
        {
            new() { Descricao = "Anda sem apoio", Atingido = true }
        }
    };

    [Fact]
    public async Task Profissional_com_acesso_liberado_pelo_responsavel_registra_e_lista()
    {
        _repositorio.Adicionar(CriancaComSolicitacao(StatusAutorizacao.Aprovado, Agora.AddHours(8)));

        var registro = await _servico.RegistrarAsync(
            CriancaId, NovaAvaliacao(), Profissional(), CancellationToken.None);
        var lista = await _servico.ListarAsync(
            CriancaId, Profissional(), CancellationToken.None);

        Assert.Equal(StatusMarcoDesenvolvimento.Ok, registro.Status);
        Assert.Equal(ProfissionalId, Assert.IsType<MarcoDesenvolvimento>(registro.Dados).ProfissionalId);
        Assert.Single(Assert.IsType<List<MarcoDesenvolvimento>>(lista.Dados));
    }

    [Fact]
    public async Task Profissional_nao_registra_marcos_depois_que_a_liberacao_vence()
    {
        _repositorio.Adicionar(CriancaComSolicitacao(StatusAutorizacao.Aprovado, Agora.AddHours(1)));
        _relogio.Avancar(TimeSpan.FromHours(2));

        var registro = await _servico.RegistrarAsync(
            CriancaId, NovaAvaliacao(), Profissional(), CancellationToken.None);

        Assert.Equal(StatusMarcoDesenvolvimento.SemAcesso, registro.Status);
        Assert.Equal(StatusAcessoCrianca.AutorizacaoExpirada, registro.MotivoSemAcesso);
    }
}
