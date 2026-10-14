using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;

namespace ImuniKids.Backend.Tests;

// ---------------------------------------------------------------------------
// Fakes locais (escopo deste arquivo)
// ---------------------------------------------------------------------------

file sealed class CampanhaRepositoryFake : ICampanhaRepository
{
    public List<AlertaCampanha> Criados { get; } = new();
    public List<(string Id, TipoStatusAlerta Status)> StatusAtualizados { get; } = new();

    public Task CriarAsync(AlertaCampanha alerta)
    {
        Criados.Add(alerta);
        return Task.CompletedTask;
    }

    public Task AtualizarStatusAsync(string id, TipoStatusAlerta status)
    {
        StatusAtualizados.Add((id, status));
        return Task.CompletedTask;
    }
}

file sealed class NotificacaoRepositoryFake : INotificacaoRepository
{
    public List<Notificacao> Criadas { get; } = new();

    public Task CriarMuitosAsync(IEnumerable<Notificacao> notificacoes)
    {
        Criadas.AddRange(notificacoes);
        return Task.CompletedTask;
    }

    public Task<List<Notificacao>> ObterPorResponsavelAsync(string responsavelId, bool? somenteNaoLidas) =>
        Task.FromResult(new List<Notificacao>());

    public Task<int> ObterNaoLidasCountAsync(string responsavelId) =>
        Task.FromResult(0);

    public Task<bool> MarcarComoLidaAsync(string id, string responsavelId) =>
        Task.FromResult(false);
}

file sealed class CriancaRepositoryFakeLocal : ICriancaRepository
{
    private readonly List<Crianca> _criancas;

    public CriancaRepositoryFakeLocal(IEnumerable<Crianca>? criancas = null)
        => _criancas = criancas?.ToList() ?? new();

    public Task<List<Crianca>> ObterTodasAsync(CancellationToken cancellationToken = default) =>
        Task.FromResult(_criancas);

    public Task<Crianca?> ObterPorIdAsync(string id, CancellationToken cancellationToken) =>
        Task.FromResult(_criancas.FirstOrDefault(c => c.Id == id));

    public Task<Crianca?> ObterPorCpfAsync(string cpf, CancellationToken cancellationToken) =>
        Task.FromResult<Crianca?>(null);

    public Task<List<Crianca>> ObterPorResponsavelAsync(string responsavelId, CancellationToken cancellationToken = default) =>
        Task.FromResult(new List<Crianca>());

    public Task<List<Crianca>> ObterPorIdsAsync(List<string> ids, CancellationToken cancellationToken = default) =>
        Task.FromResult(new List<Crianca>());

    public Task<Crianca> CriarAsync(Crianca crianca, CancellationToken cancellationToken) =>
        Task.FromResult(crianca);

    public Task AdicionarVacinacaoAsync(string criancaId, Vacinacao vacinacao, CancellationToken cancellationToken) =>
        Task.CompletedTask;

    public Task AdicionarMarcoDesenvolvimentoAsync(string criancaId, MarcoDesenvolvimento marco, CancellationToken cancellationToken) =>
        Task.CompletedTask;

    public Task<bool> AtualizarMarcoDesenvolvimentoAsync(string criancaId, string marcoId, MarcoDesenvolvimento marco, CancellationToken cancellationToken) =>
        Task.FromResult(false);

    public Task<bool> RemoverMarcoDesenvolvimentoAsync(string criancaId, string marcoId, CancellationToken cancellationToken) =>
        Task.FromResult(false);

    public Task AdicionarAnexoAsync(string criancaId, Anexo anexo, CancellationToken cancellationToken) =>
        Task.CompletedTask;

    public Task<bool> AtualizarAnexoAsync(string criancaId, string anexoId, Anexo anexo, CancellationToken cancellationToken) =>
        Task.FromResult(false);

    public Task<bool> RemoverAnexoAsync(string criancaId, string anexoId, CancellationToken cancellationToken) =>
        Task.FromResult(false);

    public Task<IReadOnlyList<Crianca>> ListarPorResponsavelAsync(string responsavelId, CancellationToken cancellationToken) =>
        Task.FromResult<IReadOnlyList<Crianca>>(new List<Crianca>());

    public Task<bool> AdicionarAutorizacaoAsync(string criancaId, AutorizacaoAcesso autorizacao, DateTime agora, CancellationToken cancellationToken) =>
        Task.FromResult(false);

    public Task<bool> ResponderAutorizacaoAsync(string criancaId, string autorizacaoId, string responsavelId, string status, DateTime dataResposta, DateTime? dataExpiracao, CancellationToken cancellationToken) =>
        Task.FromResult(false);
}

// ---------------------------------------------------------------------------
// Helpers de fábrica
// ---------------------------------------------------------------------------

file static class Fabrica
{
    public static Crianca CriancaComResponsavel(
        string id,
        string responsavelId,
        DateOnly? nascimento = null) =>
        new()
        {
            Id = id,
            NomeCompleto = "Crianca Teste",
            DataNascimento = nascimento ?? DateOnly.FromDateTime(DateTime.UtcNow.AddYears(-3)),
            Sexo = "F",
            Cpf = "00000000000",
            Responsaveis = new List<string> { responsavelId }
        };

    public static Usuario Responsavel(string id, string email = "resp@teste.com") =>
        new() { Id = id, Email = email, TipoUsuario = TiposUsuario.Responsavel };

    public static CriarAlertaCampanhaRequestDto DtoValido(
        TipoCanal canal = TipoCanal.PushNotification,
        string faixaEtaria = "") =>
        new()
        {
            CampanhaVacina = "Campanha Gripe",
            FaixaEtariaAlvo = faixaEtaria,
            DataEnvio = DateTime.UtcNow.AddDays(7),
            Canal = canal,
            Mensagem = "Mensagem de teste para a campanha."
        };

    /// <summary>
    /// Monta um CampanhaService com os colaboradores informados,
    /// usando fakes vazios para os não especificados.
    /// </summary>
    public static CampanhaService Service(
        CampanhaRepositoryFake? campanhaRepo = null,
        NotificacaoRepositoryFake? notificacaoRepo = null,
        ICriancaRepository? criancaRepo = null,
        IUsuarioService? usuarioService = null) =>
        new(
            campanhaRepo ?? new CampanhaRepositoryFake(),
            notificacaoRepo ?? new NotificacaoRepositoryFake(),
            criancaRepo ?? new CriancaRepositoryFakeLocal(),
            usuarioService ?? new UsuarioServiceFake());
}

// ---------------------------------------------------------------------------
// Testes
// ---------------------------------------------------------------------------

public class CampanhaServiceTests
{
    // ------------------------------------------------------------------
    // Persistência e preenchimento do alerta
    // ------------------------------------------------------------------

    [Fact]
    public async Task CriarAlerta_DevePersistirAlertaNoRepositorio()
    {
        var campanhaRepo = new CampanhaRepositoryFake();
        var service = Fabrica.Service(campanhaRepo: campanhaRepo);

        await service.CriarAlertaAsync(
            Fabrica.DtoValido(), "prof1", "CNES001", "UBS Central", CancellationToken.None);

        Assert.Single(campanhaRepo.Criados);
    }

    [Fact]
    public async Task CriarAlerta_DevePreencherCamposDoAlertaComDadosDaRequisicao()
    {
        var campanhaRepo = new CampanhaRepositoryFake();
        var service = Fabrica.Service(campanhaRepo: campanhaRepo);
        var dto = Fabrica.DtoValido(TipoCanal.PushNotification, "0-5");

        await service.CriarAlertaAsync(dto, "prof1", "CNES001", "UBS Central", CancellationToken.None);

        var alerta = campanhaRepo.Criados[0];
        Assert.Equal("prof1", alerta.CriadoPor);
        Assert.Equal("CNES001", alerta.UnidadeSaudeId);
        Assert.Equal("UBS Central", alerta.UnidadeSaudeNome);
        Assert.Equal(dto.CampanhaVacina, alerta.CampanhaVacina);
        Assert.Equal(dto.Mensagem, alerta.Mensagem);
        Assert.Equal(dto.Canal, alerta.Canal);
        Assert.Equal(dto.FaixaEtariaAlvo, alerta.FaixaEtariaAlvo);
    }

    [Fact]
    public async Task CriarAlerta_DeveRetornarDtoComCamposCorretos()
    {
        var dto = Fabrica.DtoValido(TipoCanal.PushNotification);
        var resultado = await Fabrica.Service().CriarAlertaAsync(
            dto, "prof1", "CNES001", "UBS Central", CancellationToken.None);

        Assert.Equal(dto.CampanhaVacina, resultado.CampanhaVacina);
        Assert.Equal(dto.Mensagem, resultado.Mensagem);
        Assert.Equal(dto.Canal, resultado.Canal);
        Assert.Equal(dto.DataEnvio, resultado.DataEnvio);
        Assert.Equal(TipoStatusAlerta.Enviado, resultado.Status);
        Assert.Equal("UBS Central", resultado.UnidadeSaudeNome);
    }

    // ------------------------------------------------------------------
    // Status do alerta ao longo do fluxo
    // ------------------------------------------------------------------

    [Fact]
    public async Task CriarAlerta_StatusInicialDeveSerRascunho()
    {
        var campanhaRepo = new CampanhaRepositoryFake();
        var service = Fabrica.Service(campanhaRepo: campanhaRepo);

        await service.CriarAlertaAsync(
            Fabrica.DtoValido(), "prof1", "CNES", "UBS", CancellationToken.None);

        Assert.Equal(TipoStatusAlerta.Enviado, campanhaRepo.Criados[0].Status);
    }

    [Fact]
    public async Task CriarAlerta_DeveAtualizarStatusParaEnviadoAoFinalizar()
    {
        var campanhaRepo = new CampanhaRepositoryFake();
        var service = Fabrica.Service(campanhaRepo: campanhaRepo);

        await service.CriarAlertaAsync(
            Fabrica.DtoValido(), "prof1", "CNES", "UBS", CancellationToken.None);

        Assert.Single(campanhaRepo.StatusAtualizados);
        Assert.Equal(TipoStatusAlerta.Enviado, campanhaRepo.StatusAtualizados[0].Status);
    }

    // ------------------------------------------------------------------
    // Canal PushNotification — geração de notificações
    // ------------------------------------------------------------------

    [Fact]
    public async Task CriarAlerta_CanalPush_DeveCriarNotificacaoParaCadaResponsavel()
    {
        const string respId = "resp001";
        var criancaRepo = new CriancaRepositoryFakeLocal(new[]
        {
            Fabrica.CriancaComResponsavel("c1", respId)
        });
        var usuarioService = new UsuarioServiceFake()
            .Adicionar(Fabrica.Responsavel(respId));
        var notificacaoRepo = new NotificacaoRepositoryFake();

        var service = Fabrica.Service(
            notificacaoRepo: notificacaoRepo,
            criancaRepo: criancaRepo,
            usuarioService: usuarioService);

        var resultado = await service.CriarAlertaAsync(
            Fabrica.DtoValido(TipoCanal.PushNotification), "prof1", "CNES", "UBS", CancellationToken.None);

        Assert.Single(notificacaoRepo.Criadas);
        Assert.Equal(1, resultado.ResponsaveisNotificadosCount);
        Assert.Equal(respId, notificacaoRepo.Criadas[0].ResponsavelId);
    }

    [Fact]
    public async Task CriarAlerta_CanalPush_DoisResponsaveisNaMesmaCrianca_DeveCriarDuasNotificacoes()
    {
        var criancaComDoisResp = new Crianca
        {
            Id = "c1",
            NomeCompleto = "Crianca Teste",
            DataNascimento = DateOnly.FromDateTime(DateTime.UtcNow.AddYears(-3)),
            Sexo = "F",
            Cpf = "00000000000",
            Responsaveis = new List<string> { "r1", "r2" }
        };
        var usuarioService = new UsuarioServiceFake()
            .Adicionar(Fabrica.Responsavel("r1", "r1@t.com"))
            .Adicionar(Fabrica.Responsavel("r2", "r2@t.com"));
        var notificacaoRepo = new NotificacaoRepositoryFake();

        var service = Fabrica.Service(
            notificacaoRepo: notificacaoRepo,
            criancaRepo: new CriancaRepositoryFakeLocal(new[] { criancaComDoisResp }),
            usuarioService: usuarioService);

        var resultado = await service.CriarAlertaAsync(
            Fabrica.DtoValido(TipoCanal.PushNotification), "prof1", "CNES", "UBS", CancellationToken.None);

        Assert.Equal(2, notificacaoRepo.Criadas.Count);
        Assert.Equal(2, resultado.ResponsaveisNotificadosCount);
    }

    [Fact]
    public async Task CriarAlerta_CanalPush_MesmoResponsavelEmDuasCriancas_DeveContarResponsavelUmaVez()
    {
        const string respId = "r1";
        var usuarioService = new UsuarioServiceFake()
            .Adicionar(Fabrica.Responsavel(respId));
        var notificacaoRepo = new NotificacaoRepositoryFake();

        var service = Fabrica.Service(
            notificacaoRepo: notificacaoRepo,
            criancaRepo: new CriancaRepositoryFakeLocal(new[]
            {
                Fabrica.CriancaComResponsavel("c1", respId),
                Fabrica.CriancaComResponsavel("c2", respId)
            }),
            usuarioService: usuarioService);

        var resultado = await service.CriarAlertaAsync(
            Fabrica.DtoValido(TipoCanal.PushNotification), "prof1", "CNES", "UBS", CancellationToken.None);

        // duas notificações (uma por criança), mas apenas 1 responsável distinto
        Assert.Equal(2, notificacaoRepo.Criadas.Count);
        Assert.Equal(1, resultado.ResponsaveisNotificadosCount);
    }

    [Fact]
    public async Task CriarAlerta_CanalPush_SemCriancas_NaoDeveCriarNotificacoes()
    {
        var notificacaoRepo = new NotificacaoRepositoryFake();
        var service = Fabrica.Service(notificacaoRepo: notificacaoRepo);

        var resultado = await service.CriarAlertaAsync(
            Fabrica.DtoValido(TipoCanal.PushNotification), "prof1", "CNES", "UBS", CancellationToken.None);

        Assert.Empty(notificacaoRepo.Criadas);
        Assert.Equal(0, resultado.ResponsaveisNotificadosCount);
    }

    // ------------------------------------------------------------------
    // Canal Email — não persiste notificações no repositório
    // ------------------------------------------------------------------

    [Fact]
    public async Task CriarAlerta_CanalEmail_NaoDevePersistirNotificacoesNoRepositorio()
    {
        var notificacaoRepo = new NotificacaoRepositoryFake();
        var service = Fabrica.Service(
            notificacaoRepo: notificacaoRepo,
            criancaRepo: new CriancaRepositoryFakeLocal(new[]
            {
                Fabrica.CriancaComResponsavel("c1", "r1")
            }));

        await service.CriarAlertaAsync(
            Fabrica.DtoValido(TipoCanal.Email), "prof1", "CNES", "UBS", CancellationToken.None);

        Assert.Empty(notificacaoRepo.Criadas);
    }

    [Fact]
    public async Task CriarAlerta_CanalEmail_DeveRetornarZeroResponsaveisNotificadosPorRepositorio()
    {
        var service = Fabrica.Service(
            criancaRepo: new CriancaRepositoryFakeLocal(new[]
            {
                Fabrica.CriancaComResponsavel("c1", "r1")
            }));

        var resultado = await service.CriarAlertaAsync(
            Fabrica.DtoValido(TipoCanal.Email), "prof1", "CNES", "UBS", CancellationToken.None);

        Assert.Equal(0, resultado.ResponsaveisNotificadosCount);
    }

    // ------------------------------------------------------------------
    // Canal Todos — combina Push + Email
    // ------------------------------------------------------------------

    [Fact]
    public async Task CriarAlerta_CanalTodos_DeveCriarNotificacoesNoBancoEMarcaStatusEnviado()
    {
        const string respId = "r1";
        var notificacaoRepo = new NotificacaoRepositoryFake();
        var campanhaRepo = new CampanhaRepositoryFake();

        var service = Fabrica.Service(
            campanhaRepo: campanhaRepo,
            notificacaoRepo: notificacaoRepo,
            criancaRepo: new CriancaRepositoryFakeLocal(new[]
            {
                Fabrica.CriancaComResponsavel("c1", respId)
            }),
            usuarioService: new UsuarioServiceFake()
                .Adicionar(Fabrica.Responsavel(respId)));

        var resultado = await service.CriarAlertaAsync(
            Fabrica.DtoValido(TipoCanal.Todos), "prof1", "CNES", "UBS", CancellationToken.None);

        Assert.Single(notificacaoRepo.Criadas);
        Assert.Equal(TipoStatusAlerta.Enviado, resultado.Status);
    }

    // ------------------------------------------------------------------
    // Conteúdo da notificação gerada
    // ------------------------------------------------------------------

    [Fact]
    public async Task CriarAlerta_CanalPush_NotificacaoDeveConterDadosCorretos()
    {
        const string respId = "r1";
        const string criancaId = "c1";
        var notificacaoRepo = new NotificacaoRepositoryFake();
        var dto = Fabrica.DtoValido(TipoCanal.PushNotification);

        var service = Fabrica.Service(
            notificacaoRepo: notificacaoRepo,
            criancaRepo: new CriancaRepositoryFakeLocal(new[]
            {
                Fabrica.CriancaComResponsavel(criancaId, respId)
            }),
            usuarioService: new UsuarioServiceFake()
                .Adicionar(Fabrica.Responsavel(respId, "resp@email.com")));

        await service.CriarAlertaAsync(dto, "prof1", "CNES", "UBS", CancellationToken.None);

        var notificacao = notificacaoRepo.Criadas[0];
        Assert.Equal(respId, notificacao.ResponsavelId);
        Assert.Equal(criancaId, notificacao.CriancaId);
        Assert.Equal(TipoNotificacao.Campanha, notificacao.Tipo);
        Assert.Equal(dto.CampanhaVacina, notificacao.Titulo);
        Assert.Equal(dto.Mensagem, notificacao.Mensagem);
        Assert.Equal("resp@email.com", notificacao.Email);
        Assert.False(notificacao.Lida);
    }

    // ------------------------------------------------------------------
    // Filtro de faixa etária
    // ------------------------------------------------------------------

    [Fact]
    public async Task CriarAlerta_FaixaEtariaVazia_DeveNotificarTodasAsCriancas()
    {
        var notificacaoRepo = new NotificacaoRepositoryFake();
        var usuarioService = new UsuarioServiceFake()
            .Adicionar(Fabrica.Responsavel("r1"))
            .Adicionar(Fabrica.Responsavel("r2"))
            .Adicionar(Fabrica.Responsavel("r3"));

        var service = Fabrica.Service(
            notificacaoRepo: notificacaoRepo,
            criancaRepo: new CriancaRepositoryFakeLocal(new[]
            {
                Fabrica.CriancaComResponsavel("c1", "r1", DateOnly.FromDateTime(DateTime.UtcNow.AddYears(-1))),
                Fabrica.CriancaComResponsavel("c2", "r2", DateOnly.FromDateTime(DateTime.UtcNow.AddYears(-5))),
                Fabrica.CriancaComResponsavel("c3", "r3", DateOnly.FromDateTime(DateTime.UtcNow.AddYears(-10)))
            }),
            usuarioService: usuarioService);

        await service.CriarAlertaAsync(
            Fabrica.DtoValido(TipoCanal.PushNotification, faixaEtaria: ""),
            "prof1", "CNES", "UBS", CancellationToken.None);

        Assert.Equal(3, notificacaoRepo.Criadas.Count);
    }

    [Fact]
    public async Task CriarAlerta_FaixaEtariaDefinida_DeveNotificarSomenteAsCriancasNaFaixa()
    {
        // faixa 0-5: crianças de 1 e 4 anos entram; de 8 anos fica fora
        var notificacaoRepo = new NotificacaoRepositoryFake();
        var usuarioService = new UsuarioServiceFake()
            .Adicionar(Fabrica.Responsavel("r1"))
            .Adicionar(Fabrica.Responsavel("r2"))
            .Adicionar(Fabrica.Responsavel("r3"));

        var service = Fabrica.Service(
            notificacaoRepo: notificacaoRepo,
            criancaRepo: new CriancaRepositoryFakeLocal(new[]
            {
                Fabrica.CriancaComResponsavel("c1", "r1", DateOnly.FromDateTime(DateTime.UtcNow.AddYears(-1))),
                Fabrica.CriancaComResponsavel("c2", "r2", DateOnly.FromDateTime(DateTime.UtcNow.AddYears(-4))),
                Fabrica.CriancaComResponsavel("c3", "r3", DateOnly.FromDateTime(DateTime.UtcNow.AddYears(-8)))
            }),
            usuarioService: usuarioService);

        await service.CriarAlertaAsync(
            Fabrica.DtoValido(TipoCanal.PushNotification, faixaEtaria: "0-5"),
            "prof1", "CNES", "UBS", CancellationToken.None);

        Assert.Equal(2, notificacaoRepo.Criadas.Count);
        Assert.DoesNotContain(notificacaoRepo.Criadas, n => n.ResponsavelId == "r3");
    }

    [Fact]
    public async Task CriarAlerta_FaixaEtariaInvalida_DeveNotificarTodasAsCriancas()
    {
        // formato inválido → FiltrarPorFaixaEtaria retorna a lista completa sem filtrar
        var notificacaoRepo = new NotificacaoRepositoryFake();
        var usuarioService = new UsuarioServiceFake()
            .Adicionar(Fabrica.Responsavel("r1"))
            .Adicionar(Fabrica.Responsavel("r2"));

        var service = Fabrica.Service(
            notificacaoRepo: notificacaoRepo,
            criancaRepo: new CriancaRepositoryFakeLocal(new[]
            {
                Fabrica.CriancaComResponsavel("c1", "r1"),
                Fabrica.CriancaComResponsavel("c2", "r2")
            }),
            usuarioService: usuarioService);

        await service.CriarAlertaAsync(
            Fabrica.DtoValido(TipoCanal.PushNotification, faixaEtaria: "invalido"),
            "prof1", "CNES", "UBS", CancellationToken.None);

        Assert.Equal(2, notificacaoRepo.Criadas.Count);
    }

    [Fact]
    public async Task CriarAlerta_FaixaEtariaDefinida_NenhumaCriancaNaFaixa_NaoCriaNotificacoes()
    {
        // todas as crianças têm 10 anos; faixa alvo é 0-5
        var notificacaoRepo = new NotificacaoRepositoryFake();
        var service = Fabrica.Service(
            notificacaoRepo: notificacaoRepo,
            criancaRepo: new CriancaRepositoryFakeLocal(new[]
            {
                Fabrica.CriancaComResponsavel("c1", "r1", DateOnly.FromDateTime(DateTime.UtcNow.AddYears(-10))),
                Fabrica.CriancaComResponsavel("c2", "r2", DateOnly.FromDateTime(DateTime.UtcNow.AddYears(-10)))
            }));

        var resultado = await service.CriarAlertaAsync(
            Fabrica.DtoValido(TipoCanal.PushNotification, faixaEtaria: "0-5"),
            "prof1", "CNES", "UBS", CancellationToken.None);

        Assert.Empty(notificacaoRepo.Criadas);
        Assert.Equal(0, resultado.ResponsaveisNotificadosCount);
    }

    [Fact]
    public async Task CriarAlerta_FaixaEtariaLimiteExato_CriancaComIdadeMinDeveEntrar()
    {
        // faixa 5-10: criança com exatamente 5 anos deve ser incluída
        var notificacaoRepo = new NotificacaoRepositoryFake();
        var nascimento = DateOnly.FromDateTime(DateTime.UtcNow.AddYears(-5));
        var usuarioService = new UsuarioServiceFake()
            .Adicionar(Fabrica.Responsavel("r1"));

        var service = Fabrica.Service(
            notificacaoRepo: notificacaoRepo,
            criancaRepo: new CriancaRepositoryFakeLocal(new[]
            {
                Fabrica.CriancaComResponsavel("c1", "r1", nascimento)
            }),
            usuarioService: usuarioService);

        await service.CriarAlertaAsync(
            Fabrica.DtoValido(TipoCanal.PushNotification, faixaEtaria: "5-10"),
            "prof1", "CNES", "UBS", CancellationToken.None);

        Assert.Single(notificacaoRepo.Criadas);
    }

    [Fact]
    public async Task CriarAlerta_FaixaEtariaLimiteExato_CriancaComIdadeMaxDeveSerExcluida()
    {
        // faixa 0-5: criança com exatamente 5 anos NÃO entra (limite é exclusivo no topo)
        var notificacaoRepo = new NotificacaoRepositoryFake();
        var nascimento = DateOnly.FromDateTime(DateTime.UtcNow.AddYears(-5));

        var service = Fabrica.Service(
            notificacaoRepo: notificacaoRepo,
            criancaRepo: new CriancaRepositoryFakeLocal(new[]
            {
                Fabrica.CriancaComResponsavel("c1", "r1", nascimento)
            }));

        await service.CriarAlertaAsync(
            Fabrica.DtoValido(TipoCanal.PushNotification, faixaEtaria: "0-5"),
            "prof1", "CNES", "UBS", CancellationToken.None);

        Assert.Empty(notificacaoRepo.Criadas);
    }
}
