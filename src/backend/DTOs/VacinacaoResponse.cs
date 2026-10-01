namespace ImuniKids.Backend.DTOs;

public sealed class VacinacaoResponse
{
    public string Id { get; init; } = string.Empty;

    public string Vacina { get; init; } = string.Empty;

    public DateOnly DataAplicacao { get; init; }

    public string Lote { get; init; } = string.Empty;

    public string Dose { get; init; } = string.Empty;

    public ProfissionalResumoDto? Profissional { get; init; }
}
