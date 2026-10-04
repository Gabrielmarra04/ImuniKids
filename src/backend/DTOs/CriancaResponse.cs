namespace ImuniKids.Backend.DTOs;

public sealed class CriancaResponse
{
    public string Id { get; init; } = string.Empty;

    public string NomeCompleto { get; init; } = string.Empty;

    public DateOnly DataNascimento { get; init; }

    public string Sexo { get; init; } = string.Empty;

    public string Cpf { get; init; } = string.Empty;

    public string? Alergia { get; init; }

    public IReadOnlyList<string> Responsaveis { get; init; } = Array.Empty<string>();
}
