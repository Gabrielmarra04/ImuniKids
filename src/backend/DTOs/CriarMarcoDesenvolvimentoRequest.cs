namespace ImuniKids.Backend.DTOs;

public sealed class CriarMarcoDesenvolvimentoRequest
{
    public string FaixaEtaria { get; init; } = string.Empty;

    public DateOnly DataAvaliacao { get; init; }

    public List<MarcoAvaliadoRequest> Marcos { get; init; } = new();

    public string? Observacoes { get; init; }
}

public sealed class MarcoAvaliadoRequest
{
    public string Descricao { get; init; } = string.Empty;

    public bool Atingido { get; init; }
}