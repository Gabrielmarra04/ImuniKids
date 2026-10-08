namespace ImuniKids.Backend.DTOs;

/// <summary>Endpoints 11, 12 e 14: situacao de uma solicitacao de acesso.</summary>
public sealed class AutorizacaoAcessoResponse
{
    public string Id { get; init; } = string.Empty;

    public string CriancaId { get; init; } = string.Empty;

    public string ProfissionalId { get; init; } = string.Empty;

    /// <summary>pendente, aprovado, negado ou expirado.</summary>
    public string Status { get; init; } = string.Empty;

    public DateTime DataSolicitacao { get; init; }

    /// <summary>Limite para o responsavel responder (dataSolicitacao + 2 horas).</summary>
    public DateTime PrazoResposta { get; init; }

    public DateTime? DataResposta { get; init; }

    /// <summary>Fim do acesso liberado (dataResposta + 2 horas); nulo enquanto pendente e quando negado.</summary>
    public DateTime? DataExpiracao { get; init; }
}
