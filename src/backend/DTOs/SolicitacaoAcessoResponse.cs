namespace ImuniKids.Backend.DTOs;

/// <summary>Endpoint 13: solicitacao feita a uma crianca do responsavel, com o que ele precisa para decidir.</summary>
public sealed class SolicitacaoAcessoResponse
{
    public string Id { get; init; } = string.Empty;

    public string CriancaId { get; init; } = string.Empty;

    public string NomeCrianca { get; init; } = string.Empty;

    public ProfissionalSolicitanteDto Profissional { get; init; } = new();

    /// <summary>pendente, aprovado, negado ou expirado.</summary>
    public string Status { get; init; } = string.Empty;

    public DateTime DataSolicitacao { get; init; }

    public DateTime PrazoResposta { get; init; }

    public DateTime? DataResposta { get; init; }

    public DateTime? DataExpiracao { get; init; }
}
