namespace ImuniKids.Backend.DTOs;

public sealed class RecuperarSenhaResponsavelRequest
{
    public string Email { get; set; } = string.Empty;
    public string NovaSenha { get; set; } = string.Empty;
}