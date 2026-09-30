namespace ImuniKids.Backend.DTOs;

public sealed class LoginResponse
{
    public string Token { get; init; } = string.Empty;

    public string TipoUsuario { get; init; } = string.Empty;

    public DateTime ExpiraEm { get; init; }
}
