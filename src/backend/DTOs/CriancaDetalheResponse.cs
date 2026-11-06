namespace ImuniKids.Backend.DTOs;

/// Identificacao da crianca exibida junto aos dados de saude (nome, CPF, nascimento, sexo, alergia e responsaveis).
public sealed class CriancaDetalheResponse
{
    public string Id { get; init; } = string.Empty;

    public string NomeCompleto { get; init; } = string.Empty;

    public string Cpf { get; init; } = string.Empty;

    public DateOnly DataNascimento { get; init; }

    public string Sexo { get; init; } = string.Empty;

    public string? Alergia { get; init; }

    public IReadOnlyList<ResponsavelNomeDto> Responsaveis { get; init; } = Array.Empty<ResponsavelNomeDto>();
}
