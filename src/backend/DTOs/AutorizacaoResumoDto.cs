namespace ImuniKids.Backend.DTOs;

public sealed class AutorizacaoResumoDto
{
    public string Id { get; init; } = string.Empty;

    /// <summary>pendente, aprovado, negado ou expirado.</summary>
    public string Status { get; init; } = string.Empty;

    public DateTime? DataExpiracao { get; init; }
}
