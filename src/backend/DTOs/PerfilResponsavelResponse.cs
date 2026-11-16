namespace ImuniKids.Backend.DTOs;

/// Dados do perfil do responsavel autenticado (RF-117). Nunca inclui a senha.
public sealed class PerfilResponsavelResponse
{
    public string Id { get; init; } = string.Empty;

    public string NomeCompleto { get; init; } = string.Empty;

    public string Cpf { get; init; } = string.Empty;

    public string Parentesco { get; init; } = string.Empty;

    public string Email { get; init; } = string.Empty;

    public string Telefone { get; init; } = string.Empty;

    public DateTime CriadoEm { get; init; }
}
