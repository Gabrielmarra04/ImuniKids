namespace ImuniKids.Backend.DTOs;

public sealed class AtualizarMarcoDesenvolvimentoRequest
{
    public string? FaixaEtaria { get; init; }

    public DateOnly? DataAvaliacao { get; init; }

    public List<MarcoAvaliadoRequest>? Marcos { get; init; }

    public string? Observacoes { get; init; }
}