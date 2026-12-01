using System.Globalization;
using System.Threading.RateLimiting;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Security;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.Extensions.Options;

namespace ImuniKids.Backend.Configuration;

/// <summary>
/// Limita, por profissional, as buscas de crianca por CPF (Endpoint 10). A busca devolve nome e data de
/// nascimento de um menor, entao o limite dificulta varrer CPFs em sequencia para descobrir quem esta cadastrado.
/// </summary>
/// Tambem limita, por endereco IP, os endpoints anonimos de recuperacao de senha 
public static class LimiteDeBusca
{
    public const string Politica = "busca-crianca-por-cpf";

    public const string PoliticaRecuperacaoSenha = "recuperacao-senha-por-ip";

    internal const int LimiteRecuperacaoSenhaPorMinuto = 10;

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

            opcoes.AddPolicy(PoliticaRecuperacaoSenha, contexto =>
                RateLimitPartition.GetFixedWindowLimiter(
                    contexto.Connection.RemoteIpAddress?.ToString() ?? "desconhecido",
                    _ => new FixedWindowRateLimiterOptions
                    {
                        PermitLimit = LimiteRecuperacaoSenhaPorMinuto,
                        Window = TimeSpan.FromMinutes(1)
                    }));

            opcoes.OnRejected = async (contexto, cancellationToken) =>
            {
                if (contexto.Lease.TryGetMetadata(MetadataName.RetryAfter, out var aguardar))
                {
                    contexto.HttpContext.Response.Headers.RetryAfter =
                        ((int)Math.Ceiling(aguardar.TotalSeconds)).ToString(CultureInfo.InvariantCulture);
                }

                var politica = contexto.HttpContext.GetEndpoint()?.Metadata
                    .GetMetadata<EnableRateLimitingAttribute>()?.PolicyName;

                var erro = politica == PoliticaRecuperacaoSenha
                    ? new ErroResponse(
                        "LIMITE_DE_TENTATIVAS_EXCEDIDO",
                        "Muitas tentativas em pouco tempo. Aguarde um minuto e tente novamente.")
                    : new ErroResponse(
                        "LIMITE_DE_BUSCAS_EXCEDIDO",
                        "Muitas buscas em pouco tempo. Aguarde um minuto e tente novamente.");

                await contexto.HttpContext.Response.WriteAsJsonAsync(erro, cancellationToken);
            };
        });
    }
}
