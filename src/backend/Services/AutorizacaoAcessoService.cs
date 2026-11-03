using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using Microsoft.Extensions.Options;
using MongoDB.Bson;

namespace ImuniKids.Backend.Services;

/// <summary>Profissional autenticado, com os dados lidos do token (regra 9: nunca do corpo da requisicao).</summary>
public sealed record ProfissionalSolicitante(string Id, string? Nome, string? Cnes, string? Estabelecimento);

/// <summary>
/// RF-111 (secao 5.1 do contexto.md, Endpoints 10 a 14): o profissional localiza a crianca pelo CPF e
/// solicita acesso; o responsavel aprova ou nega em ate 2 horas; a aprovacao libera os dados por 2 horas.
/// Nenhuma solicitacao e apagada: o historico mostra quem pediu e quem liberou dados de um menor (LGPD).
/// </summary>
public sealed class AutorizacaoAcessoService
{
    public const string TituloDaNotificacao = "Pedido de acesso aos dados";

    private static readonly HashSet<string> RespostasValidas = new()
    {
        StatusAutorizacao.Aprovado,
        StatusAutorizacao.Negado
    };

    private static readonly HashSet<string> FiltrosValidos = new()
    {
        StatusAutorizacao.Pendente,
        StatusAutorizacao.Aprovado,
        StatusAutorizacao.Negado,
        StatusAutorizacao.Expirado
    };

    private readonly ICriancaRepository _criancas;
    private readonly IResponsavelRepository _responsaveis;
    private readonly INotificacaoRepository _notificacoes;
    private readonly CpfValidator _cpfValidator;
    private readonly TimeProvider _relogio;
    private readonly AutorizacaoSettings _settings;
    private readonly ILogger<AutorizacaoAcessoService> _logger;

    public AutorizacaoAcessoService(
        ICriancaRepository criancas,
        IResponsavelRepository responsaveis,
        INotificacaoRepository notificacoes,
        CpfValidator cpfValidator,
        TimeProvider relogio,
        IOptions<AutorizacaoSettings> settings,
        ILogger<AutorizacaoAcessoService> logger)
    {
        _criancas = criancas;
        _responsaveis = responsaveis;
        _notificacoes = notificacoes;
        _cpfValidator = cpfValidator;
        _relogio = relogio;
        _settings = settings.Value;
        _logger = logger;
    }

    private TimeSpan Duracao => TimeSpan.FromHours(_settings.DuracaoHoras);

    public async Task<ResultadoAutorizacao<BuscaCriancaResponse>> BuscarPorCpfAsync(
        string? cpf,
        string profissionalId,
        CancellationToken cancellationToken)
    {
        var numero = CpfValidator.Normalizar(cpf);
        if (!_cpfValidator.EhValido(numero))
        {
            return StatusOperacaoAutorizacao.CpfInvalido;
        }

        var crianca = await _criancas.ObterPorCpfAsync(numero!, cancellationToken);
        if (crianca is null)
        {
            // Muitas buscas sem resultado do mesmo profissional indicam varredura de CPFs; o CPF nao vai para o log.
            _logger.LogInformation("Profissional {ProfissionalId} buscou um CPF sem crianca cadastrada.", profissionalId);
            return StatusOperacaoAutorizacao.CriancaNaoEncontrada;
        }

        var responsaveis = await _responsaveis.ObterNomesAsync(crianca.Responsaveis, cancellationToken);
        var ultima = DoProfissional(crianca, profissionalId).MaxBy(a => a.DataSolicitacao);
        var agora = Agora();

        _logger.LogInformation(
            "Profissional {ProfissionalId} localizou a crianca {CriancaId} pela busca por CPF.",
            profissionalId, crianca.Id);

        return ResultadoAutorizacao<BuscaCriancaResponse>.Ok(new BuscaCriancaResponse
        {
            Id = crianca.Id!,
            NomeCompleto = crianca.NomeCompleto,
            DataNascimento = crianca.DataNascimento,
            Responsaveis = crianca.Responsaveis
                .Select(id => responsaveis.FirstOrDefault(r => MesmoId(r.Id, id)))
                .OfType<Usuario>()
                .Select(r => new ResponsavelNomeDto { Nome = r.NomeCompleto })
                .ToList(),
            Autorizacao = ultima is null
                ? null
                : new AutorizacaoResumoDto
                {
                    Id = ultima.Id,
                    Status = ultima.StatusEm(agora),
                    DataExpiracao = ultima.DataExpiracao
                }
        });
    }

    public async Task<ResultadoAutorizacao<AutorizacaoAcessoResponse>> SolicitarAsync(
        string criancaId,
        ProfissionalSolicitante profissional,
        CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(criancaId, out _))
        {
            return StatusOperacaoAutorizacao.CriancaNaoEncontrada;
        }

        if (!ObjectId.TryParse(profissional.Id, out _))
        {
            return StatusOperacaoAutorizacao.SemPermissao;
        }

        var crianca = await _criancas.ObterPorIdAsync(criancaId, cancellationToken);
        if (crianca is null)
        {
            return StatusOperacaoAutorizacao.CriancaNaoEncontrada;
        }

        var agora = Agora();
        var conflito = ConflitoComSolicitacaoEmAberto(crianca, profissional.Id, agora);
        if (conflito is not null)
        {
            return conflito.Value;
        }

        var autorizacao = new AutorizacaoAcesso
        {
            ProfissionalId = profissional.Id,
            ProfissionalNome = SemTextoVazio(profissional.Nome),
            Cnes = SemTextoVazio(profissional.Cnes),
            Estabelecimento = SemTextoVazio(profissional.Estabelecimento),
            Status = StatusAutorizacao.Pendente,
            DataSolicitacao = agora,
            PrazoResposta = agora.Add(Duracao)
        };

        if (!await _criancas.AdicionarAutorizacaoAsync(crianca.Id!, autorizacao, agora, cancellationToken))
        {
            // Outra requisicao do mesmo profissional gravou antes desta: rele para devolver o conflito certo.
            var atual = await _criancas.ObterPorIdAsync(crianca.Id!, cancellationToken);
            return atual is null
                ? StatusOperacaoAutorizacao.CriancaNaoEncontrada
                : ConflitoComSolicitacaoEmAberto(atual, profissional.Id, agora) ?? StatusOperacaoAutorizacao.SolicitacaoPendente;
        }

        _logger.LogInformation(
            "Profissional {ProfissionalId} solicitou acesso a crianca {CriancaId} (solicitacao {AutorizacaoId}).",
            profissional.Id, crianca.Id, autorizacao.Id);

        await NotificarResponsaveisAsync(crianca, autorizacao, cancellationToken);

        return ResultadoAutorizacao<AutorizacaoAcessoResponse>.Ok(ParaResposta(crianca.Id!, autorizacao, agora));
    }

    public async Task<ResultadoAutorizacao<AutorizacaoAcessoResponse>> ConsultarAsync(
        string criancaId,
        string autorizacaoId,
        string usuarioId,
        string tipoUsuario,
        CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(criancaId, out _))
        {
            return StatusOperacaoAutorizacao.CriancaNaoEncontrada;
        }

        var crianca = await _criancas.ObterPorIdAsync(criancaId, cancellationToken);
        if (crianca is null)
        {
            return StatusOperacaoAutorizacao.CriancaNaoEncontrada;
        }

        var autorizacao = crianca.AutorizacoesAcesso.FirstOrDefault(a => MesmoId(a.Id, autorizacaoId));
        if (autorizacao is null)
        {
            return StatusOperacaoAutorizacao.SolicitacaoNaoEncontrada;
        }

        var podeConsultar = tipoUsuario switch
        {
            TiposUsuario.Profissional => MesmoId(autorizacao.ProfissionalId, usuarioId),
            TiposUsuario.Responsavel => EhResponsavel(crianca, usuarioId),
            _ => false
        };

        return podeConsultar
            ? ResultadoAutorizacao<AutorizacaoAcessoResponse>.Ok(ParaResposta(crianca.Id!, autorizacao, Agora()))
            : StatusOperacaoAutorizacao.SemPermissao;
    }

    public async Task<ResultadoAutorizacao<IReadOnlyList<SolicitacaoAcessoResponse>>> ListarDoResponsavelAsync(
        string responsavelIdDaRota,
        string responsavelIdDoToken,
        string? status,
        CancellationToken cancellationToken)
    {
        if (!MesmoId(responsavelIdDaRota, responsavelIdDoToken))
        {
            return StatusOperacaoAutorizacao.SemPermissao;
        }

        var filtro = string.IsNullOrWhiteSpace(status) ? null : status.Trim().ToLowerInvariant();
        if (filtro is not null && !FiltrosValidos.Contains(filtro))
        {
            return StatusOperacaoAutorizacao.FiltroDeStatusInvalido;
        }

        if (!ObjectId.TryParse(responsavelIdDoToken, out _)
            || !await _responsaveis.ExisteAsync(responsavelIdDoToken, cancellationToken))
        {
            return StatusOperacaoAutorizacao.ResponsavelNaoEncontrado;
        }

        var agora = Agora();
        var criancas = await _criancas.ListarPorResponsavelAsync(responsavelIdDoToken, cancellationToken);

        var solicitacoes = criancas
            .SelectMany(crianca => crianca.AutorizacoesAcesso.Select(autorizacao => ParaSolicitacao(crianca, autorizacao, agora)))
            .Where(solicitacao => filtro is null || solicitacao.Status == filtro)
            .OrderByDescending(solicitacao => solicitacao.DataSolicitacao)
            .ToList();

        return ResultadoAutorizacao<IReadOnlyList<SolicitacaoAcessoResponse>>.Ok(solicitacoes);
    }

    /// <summary>
    /// Endpoint 15: situacao do acesso do profissional a cada crianca em que ele ja pediu acesso,
    /// pela solicitacao mais recente dele, da mais recente para a mais antiga.
    /// </summary>
    public async Task<ResultadoAutorizacao<IReadOnlyList<SolicitacaoDoProfissionalResponse>>> ListarDoProfissionalAsync(
        string profissionalId,
        string? status,
        CancellationToken cancellationToken)
    {
        var filtro = string.IsNullOrWhiteSpace(status) ? null : status.Trim().ToLowerInvariant();
        if (filtro is not null && !FiltrosValidos.Contains(filtro))
        {
            return StatusOperacaoAutorizacao.FiltroDeStatusInvalido;
        }

        if (!ObjectId.TryParse(profissionalId, out _))
        {
            return ResultadoAutorizacao<IReadOnlyList<SolicitacaoDoProfissionalResponse>>.Ok(
                Array.Empty<SolicitacaoDoProfissionalResponse>());
        }

        var agora = Agora();
        var criancas = await _criancas.ListarComSolicitacaoDoProfissionalAsync(profissionalId, cancellationToken);

        var solicitacoes = criancas
            .Select(crianca => (Crianca: crianca, Ultima: DoProfissional(crianca, profissionalId).MaxBy(a => a.DataSolicitacao)))
            .Where(item => item.Ultima is not null)
            .Select(item => ParaSolicitacaoDoProfissional(item.Crianca, item.Ultima!, agora))
            .Where(solicitacao => filtro is null || solicitacao.Status == filtro)
            .OrderByDescending(solicitacao => solicitacao.DataSolicitacao)
            .ToList();

        return ResultadoAutorizacao<IReadOnlyList<SolicitacaoDoProfissionalResponse>>.Ok(solicitacoes);
    }

    public async Task<ResultadoAutorizacao<AutorizacaoAcessoResponse>> ResponderAsync(
        string criancaId,
        string autorizacaoId,
        string responsavelId,
        string? status,
        CancellationToken cancellationToken)
    {
        var resposta = status?.Trim().ToLowerInvariant();
        if (resposta is null || !RespostasValidas.Contains(resposta))
        {
            return StatusOperacaoAutorizacao.StatusInvalido;
        }

        if (!ObjectId.TryParse(criancaId, out _))
        {
            return StatusOperacaoAutorizacao.CriancaNaoEncontrada;
        }

        var crianca = await _criancas.ObterPorIdAsync(criancaId, cancellationToken);
        if (crianca is null)
        {
            return StatusOperacaoAutorizacao.CriancaNaoEncontrada;
        }

        if (!EhResponsavel(crianca, responsavelId))
        {
            return StatusOperacaoAutorizacao.SemPermissao;
        }

        var autorizacao = crianca.AutorizacoesAcesso.FirstOrDefault(a => MesmoId(a.Id, autorizacaoId));
        if (autorizacao is null)
        {
            return StatusOperacaoAutorizacao.SolicitacaoNaoEncontrada;
        }

        var agora = Agora();
        var impedimento = ImpedimentoParaResponder(autorizacao, agora);
        if (impedimento is not null)
        {
            return impedimento.Value;
        }

        DateTime? dataExpiracao = resposta == StatusAutorizacao.Aprovado ? agora.Add(Duracao) : null;

        var gravou = await _criancas.ResponderAutorizacaoAsync(
            crianca.Id!, autorizacao.Id, responsavelId, resposta, agora, dataExpiracao, cancellationToken);

        if (!gravou)
        {
            // Outro responsavel respondeu entre a leitura e a gravacao (ou o prazo acabou nesse intervalo).
            var atual = (await _criancas.ObterPorIdAsync(crianca.Id!, cancellationToken))?
                .AutorizacoesAcesso.FirstOrDefault(a => MesmoId(a.Id, autorizacao.Id));

            return (atual is null ? null : ImpedimentoParaResponder(atual, agora))
                ?? StatusOperacaoAutorizacao.SolicitacaoJaRespondida;
        }

        _logger.LogInformation(
            "Responsavel {ResponsavelId} respondeu {Resposta} a solicitacao {AutorizacaoId} da crianca {CriancaId}.",
            responsavelId, resposta, autorizacao.Id, crianca.Id);

        return ResultadoAutorizacao<AutorizacaoAcessoResponse>.Ok(new AutorizacaoAcessoResponse
        {
            Id = autorizacao.Id,
            CriancaId = crianca.Id!,
            ProfissionalId = autorizacao.ProfissionalId,
            Status = resposta,
            DataSolicitacao = autorizacao.DataSolicitacao,
            PrazoResposta = autorizacao.PrazoResposta,
            DataResposta = agora,
            DataExpiracao = dataExpiracao
        });
    }

    private async Task NotificarResponsaveisAsync(
        Crianca crianca,
        AutorizacaoAcesso autorizacao,
        CancellationToken cancellationToken)
    {
        var mensagem = MensagemDaSolicitacao(crianca, autorizacao);
        var notificacoes = crianca.Responsaveis
            .Select(responsavelId => new Notificacao
            {
                ResponsavelId = responsavelId,
                CriancaId = crianca.Id!,
                Tipo = TipoNotificacao.AutorizacaoAcesso,
                Titulo = TituloDaNotificacao,
                Mensagem = mensagem,
                Data = autorizacao.DataSolicitacao,
                Lida = false
            })
            .ToList();

        if (notificacoes.Count == 0)
        {
            return;
        }

        try
        {
            await _notificacoes.CriarMuitosAsync(notificacoes);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            // A solicitacao ja esta gravada e aparece ao responsavel no Endpoint 13; a falha do aviso nao a desfaz.
            _logger.LogWarning(ex,
                "Falha ao notificar os responsaveis da crianca {CriancaId} sobre a solicitacao {AutorizacaoId}.",
                crianca.Id, autorizacao.Id);
        }
    }

    private string MensagemDaSolicitacao(Crianca crianca, AutorizacaoAcesso autorizacao)
    {
        var profissional = autorizacao.ProfissionalNome ?? "Um profissional";
        if (autorizacao.Estabelecimento is not null)
        {
            profissional += $" ({autorizacao.Estabelecimento})";
        }

        var primeiroNome = crianca.NomeCompleto.Split(' ', StringSplitOptions.RemoveEmptyEntries).FirstOrDefault();
        var validade = _settings.DuracaoHoras == 1 ? "1 hora" : $"{_settings.DuracaoHoras} horas";

        return $"{profissional} pediu acesso aos dados de {primeiroNome ?? "sua crianca"}. "
               + $"Abra o aplicativo para aprovar ou negar. O pedido vale por {validade}.";
    }

    private static StatusOperacaoAutorizacao? ConflitoComSolicitacaoEmAberto(Crianca crianca, string profissionalId, DateTime agora)
    {
        var emAberto = DoProfissional(crianca, profissionalId).FirstOrDefault(a => a.EstaEmAbertoEm(agora));

        return emAberto?.Status switch
        {
            null => null,
            StatusAutorizacao.Aprovado => StatusOperacaoAutorizacao.AcessoJaConcedido,
            _ => StatusOperacaoAutorizacao.SolicitacaoPendente
        };
    }

    private static StatusOperacaoAutorizacao? ImpedimentoParaResponder(AutorizacaoAcesso autorizacao, DateTime agora)
    {
        if (autorizacao.Status != StatusAutorizacao.Pendente)
        {
            return StatusOperacaoAutorizacao.SolicitacaoJaRespondida;
        }

        return autorizacao.PrazoResposta <= agora ? StatusOperacaoAutorizacao.SolicitacaoExpirada : null;
    }

    private static AutorizacaoAcessoResponse ParaResposta(string criancaId, AutorizacaoAcesso autorizacao, DateTime agora) => new()
    {
        Id = autorizacao.Id,
        CriancaId = criancaId,
        ProfissionalId = autorizacao.ProfissionalId,
        Status = autorizacao.StatusEm(agora),
        DataSolicitacao = autorizacao.DataSolicitacao,
        PrazoResposta = autorizacao.PrazoResposta,
        DataResposta = autorizacao.DataResposta,
        DataExpiracao = autorizacao.DataExpiracao
    };

    private static SolicitacaoAcessoResponse ParaSolicitacao(Crianca crianca, AutorizacaoAcesso autorizacao, DateTime agora) => new()
    {
        Id = autorizacao.Id,
        CriancaId = crianca.Id!,
        NomeCrianca = crianca.NomeCompleto,
        Profissional = new ProfissionalSolicitanteDto
        {
            Id = autorizacao.ProfissionalId,
            Nome = autorizacao.ProfissionalNome,
            Estabelecimento = autorizacao.Estabelecimento
        },
        Status = autorizacao.StatusEm(agora),
        DataSolicitacao = autorizacao.DataSolicitacao,
        PrazoResposta = autorizacao.PrazoResposta,
        DataResposta = autorizacao.DataResposta,
        DataExpiracao = autorizacao.DataExpiracao
    };

    private static SolicitacaoDoProfissionalResponse ParaSolicitacaoDoProfissional(
        Crianca crianca,
        AutorizacaoAcesso autorizacao,
        DateTime agora) => new()
    {
        Id = autorizacao.Id,
        CriancaId = crianca.Id!,
        NomeCrianca = crianca.NomeCompleto,
        Status = autorizacao.StatusEm(agora),
        DataSolicitacao = autorizacao.DataSolicitacao,
        PrazoResposta = autorizacao.PrazoResposta,
        DataResposta = autorizacao.DataResposta,
        DataExpiracao = autorizacao.DataExpiracao
    };

    private static IEnumerable<AutorizacaoAcesso> DoProfissional(Crianca crianca, string profissionalId) =>
        crianca.AutorizacoesAcesso.Where(a => MesmoId(a.ProfissionalId, profissionalId));

    private static bool EhResponsavel(Crianca crianca, string usuarioId) =>
        crianca.Responsaveis.Contains(usuarioId, StringComparer.OrdinalIgnoreCase);

    private static bool MesmoId(string? a, string? b) => string.Equals(a, b, StringComparison.OrdinalIgnoreCase);

    private static string? SemTextoVazio(string? valor) => string.IsNullOrWhiteSpace(valor) ? null : valor.Trim();

    // O MongoDB guarda datas em milissegundos; truncar aqui faz a resposta da API ser identica ao que
    // fica gravado e ao que as consultas seguintes devolvem.
    private DateTime Agora()
    {
        var agora = _relogio.GetUtcNow().UtcDateTime;
        return new DateTime(agora.Ticks - agora.Ticks % TimeSpan.TicksPerMillisecond, DateTimeKind.Utc);
    }
}
