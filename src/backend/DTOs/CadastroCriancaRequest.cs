namespace ImuniKids.Backend.DTOs;

public sealed class CadastroCriancaRequest
{
    public string? NomeCompleto { get; init; }

    public DateOnly? DataNascimento { get; init; }

    public string? Sexo { get; init; }

    public string? Cpf { get; init; }

    public string? Alergia { get; init; }
}
