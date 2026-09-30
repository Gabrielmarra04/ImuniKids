namespace ImuniKids.Backend.DTOs;

public sealed class PrimeiroAcessoProfissionalResponse
{
    public string Id { get; init; } = string.Empty;

    public string Cns { get; init; } = string.Empty;

    public DateTime CriadoEm { get; init; }
}
