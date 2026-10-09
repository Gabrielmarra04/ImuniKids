using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.Services;
using Microsoft.Extensions.Options;
using System.IdentityModel.Tokens.Jwt;

namespace ImuniKids.Backend.Tests.Suporte;

internal static class JwtDeTeste
{
    public const string Chave = "chave-de-teste-com-mais-de-32-caracteres-0123456789";
    public const string Emissor = "ImuniKids.Testes";
    public const string Publico = "ImuniKids.Testes.Clientes";

    public static TokenService CriarTokenService(int expiracaoMinutos = 60) => new(Options.Create(new JwtSettings
    {
        SecretKey = Chave,
        Issuer = Emissor,
        Audience = Publico,
        ExpiracaoMinutos = expiracaoMinutos
    }));

    /// <summary>Le o token emitido para inspecao do payload (claims cruas).</summary>
    public static JwtSecurityToken LerToken(string token) =>
        new JwtSecurityTokenHandler().ReadJwtToken(token);
}
