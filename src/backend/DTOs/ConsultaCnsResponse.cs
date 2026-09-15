namespace ImuniKids.Backend.DTOs;

public sealed class ConsultaCnsResponse
{
    public string? Nome { get; init; }

    public string? Cns { get; init; }

    public DateTimeOffset ConsultadoEm { get; init; }

    public IReadOnlyList<VinculoConsultaDto> Vinculos { get; init; } = new List<VinculoConsultaDto>();
}
