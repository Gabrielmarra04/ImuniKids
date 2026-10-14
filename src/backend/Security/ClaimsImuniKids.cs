using System.Security.Claims;

namespace ImuniKids.Backend.Security;

public static class ClaimsImuniKids
{
    public const string TipoUsuario = "tipoUsuario";
    public const string Nome = "nome";
    public const string Cnes = "cnes";
    public const string Estabelecimento = "estabelecimento";

    public static string? ObterUsuarioId(this ClaimsPrincipal usuario) =>
        usuario.FindFirstValue(ClaimTypes.NameIdentifier);

    public static string? ObterTipoUsuario(this ClaimsPrincipal usuario) =>
        usuario.FindFirstValue(TipoUsuario);

    public static string? ObterNome(this ClaimsPrincipal usuario) =>
        usuario.FindFirstValue(Nome);

    public static string? ObterCnes(this ClaimsPrincipal usuario) =>
        usuario.FindFirstValue(Cnes);

    public static string? ObterEstabelecimento(this ClaimsPrincipal usuario) =>
        usuario.FindFirstValue(Estabelecimento);
}
