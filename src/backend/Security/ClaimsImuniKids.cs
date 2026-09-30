using System.Security.Claims;

namespace ImuniKids.Backend.Security;

public static class ClaimsImuniKids
{
    public const string TipoUsuario = "tipoUsuario";

    public static string? ObterUsuarioId(this ClaimsPrincipal usuario) =>
        usuario.FindFirstValue(ClaimTypes.NameIdentifier);

    public static string? ObterTipoUsuario(this ClaimsPrincipal usuario) =>
        usuario.FindFirstValue(TipoUsuario);
}
