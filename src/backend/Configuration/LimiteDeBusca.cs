using System.Globalization;
using System.Threading.RateLimiting;
using ImuniKids.Backend.Security;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.Extensions.Options;

namespace ImuniKids.Backend.Configuration;

/// <summary>
/// Limita, por profissional, as buscas de crianca por CPF (Endpoint 10). A busca devolve nome e data de
/// nascimento de um menor, entao o limite dificulta varrer CPFs em sequencia para descobrir quem esta cadastrado.
/// </summary>
public static class LimiteDeBusca
{
    public const string Politica = "busca-crianca-por-cpf";

    public static IServiceCollection AddLimiteDeBuscaPorCpf(this IServiceCollection services)
    {
        return services.AddRateLimiter(opcoes =>
        {
            opcoes.RejectionStatusCode = StatusCodes.Status429TooManyRequests;

            opcoes.AddPolicy(Politica, contexto =>
            {
                var limite = contexto.RequestServices
                    .GetRequiredService<IOptions<AutorizacaoSettings>>().Value.LimiteBuscasPorMinuto;

                return RateLimitPartition.GetFixedWindowLimiter(
                    contexto.User.ObterUsuarioId() ?? string.Empty,
                    _ => new FixedWindowRateLimiterOptions
                    {
                        PermitLimit = limite,
                        Window = TimeSpan.FromMinutes(1)
                    });
            });

            opcoes.OnRejected = async (contexto, cancellationToken) =>
            {
                if (contexto.Lease.TryGetMetadata(MetadataName.RetryAfter, out var aguardar))
                {
                    contexto.HttpContext.Response.Headers.RetryAfter =
                        ((int)Math.Ceiling(aguardar.TotalSeconds)).ToString(CultureInfo.InvariantCulture);
                }

                await contexto.HttpContext.Response.WriteAsJsonAsync(new
                {
                    errorCode = "LIMITE_DE_BUSCAS_EXCEDIDO",
                    message = "Muitas buscas em pouco tempo. Aguarde um minuto e tente novamente."
                }, cancellationToken);
            };
        });
    }
}
