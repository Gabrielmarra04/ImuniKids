using System.Security.Claims;

namespace ImuniKids.Backend.Services;

/// <summary>
/// Identidade extraida do JWT. ATENCAO: os nomes das claims abaixo sao uma suposicao ate a
/// tarefa T2.4 (login/JWT) definir o token; se mudarem, ajuste somente este arquivo.
/// </summary>
public sealed record UsuarioAutenticado(string Id, string Tipo)
{
    public const string TipoResponsavel = "responsavel";
    public const string TipoProfissional = "profissional";

    public bool EhResponsavel => Tipo == TipoResponsavel;
    public bool EhProfissional => Tipo == TipoProfissional;

    public static UsuarioAutenticado? From(ClaimsPrincipal user)
    {
        var id = user.FindFirstValue("sub") ?? user.FindFirstValue(ClaimTypes.NameIdentifier);
        var tipo = user.FindFirstValue("tipoUsuario")
                   ?? user.FindFirstValue("role")
                   ?? user.FindFirstValue(ClaimTypes.Role);

        if (string.IsNullOrWhiteSpace(id) || string.IsNullOrWhiteSpace(tipo))
        {
            return null;
        }

        return new UsuarioAutenticado(id, tipo.ToLowerInvariant());
    }
}