using ImuniKids.Backend.DTOs;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;

namespace ImuniKids.Backend.Configuration;

/// <summary>
/// Os 401 e 403 de [Authorize] sao gerados pelo middleware de autenticacao, antes de chegar ao controller,
/// e saem sem corpo. Estes eventos devolvem o mesmo formato { errorCode, message } usado pelos controllers.
/// </summary>
public static class RespostasDeAutenticacao
{
    public static readonly ErroResponse TokenAusente =
        new("TOKEN_AUSENTE", "Informe o token de acesso no cabecalho Authorization.");

    public static readonly ErroResponse TokenInvalido =
        new("TOKEN_INVALIDO", "O token informado e invalido.");

    public static readonly ErroResponse TokenExpirado =
        new("TOKEN_EXPIRADO", "O token expirou. Faca login novamente.");

    public static readonly ErroResponse PerfilSemPermissao =
        new("ACESSO_NEGADO", "Voce nao possui permissao para esta operacao.");

    public static JwtBearerEvents Eventos() => new()
    {
        OnChallenge = async contexto =>
        {
            contexto.HandleResponse();

            var erro = contexto.AuthenticateFailure switch
            {
                SecurityTokenExpiredException => TokenExpirado,
                not null => TokenInvalido,
                null => TokenAusente
            };

            contexto.Response.StatusCode = StatusCodes.Status401Unauthorized;
            contexto.Response.Headers.WWWAuthenticate = "Bearer";
            await contexto.Response.WriteAsJsonAsync(erro);
        },

        OnForbidden = async contexto =>
        {
            contexto.Response.StatusCode = StatusCodes.Status403Forbidden;
            await contexto.Response.WriteAsJsonAsync(PerfilSemPermissao);
        }
    };
}
