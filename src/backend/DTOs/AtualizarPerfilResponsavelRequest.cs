namespace ImuniKids.Backend.DTOs;

/// Corpo do PUT /api/v1/responsavel/perfil (RF-117): apenas os campos editaveis.
public sealed class AtualizarPerfilResponsavelRequest
{
    public string? NomeCompleto { get; init; }

    public string? Email { get; init; }

    public string? Telefone { get; init; }
}
