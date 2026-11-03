namespace ImuniKids.Backend.DTOs;

/// <summary>Endpoint 15: situacao do acesso do profissional a uma crianca (a solicitacao mais recente dele).</summary>
public sealed class SolicitacaoDoProfissionalResponse
{
    public string Id { get; init; } = string.Empty;

    public string CriancaId { get; init; } = string.Empty;

    public string NomeCrianca { get; init; } = string.Empty;

    /// <summary>pendente, aprovado, negado ou expirado.</summary>
    public string Status { get; init; } = string.Empty;

    public DateTime DataSolicitacao { get; init; }

    public DateTime PrazoResposta { get; init; }

    public DateTime? DataResposta { get; init; }

    public DateTime? DataExpiracao { get; init; }
}
