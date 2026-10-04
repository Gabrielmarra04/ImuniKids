namespace ImuniKids.Backend.DTOs;

public sealed class CadastroResponsavelRequest
{
    public string? NomeCompleto { get; init; }

    public string? Cpf { get; init; }

    public string? Parentesco { get; init; }

    public string? Email { get; init; }

    public string? Telefone { get; init; }

    public string? Senha { get; init; }
}
