using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using ImuniKids.Backend.Configuration;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;

namespace ImuniKids.Backend.Services;

public sealed record TokenGerado(string Token, DateTimeOffset ExpiraEm);

public sealed class TokenService
{
    private readonly JwtSettings _settings;

    public TokenService(IOptions<JwtSettings> settings)
    {
        _settings = settings.Value;
    }

    public TokenGerado GerarToken(string usuarioId, string tipoUsuario, IEnumerable<Claim>? claimsAdicionais = null)
    {
        var expiraEm = DateTimeOffset.UtcNow.AddMinutes(_settings.ExpiracaoMinutos);

        var claims = new List<Claim>
        {
            new(JwtRegisteredClaimNames.Sub, usuarioId),
            new(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString()),
            new(ClaimTypes.Role, tipoUsuario),
            new("tipoUsuario", tipoUsuario)
        };

        if (claimsAdicionais is not null)
        {
            claims.AddRange(claimsAdicionais);
        }

        var credenciais = new SigningCredentials(
            new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_settings.SecretKey)),
            SecurityAlgorithms.HmacSha256);

        var token = new JwtSecurityToken(
            issuer: _settings.Issuer,
            audience: _settings.Audience,
            claims: claims,
            notBefore: DateTime.UtcNow,
            expires: expiraEm.UtcDateTime,
            signingCredentials: credenciais);

        return new TokenGerado(new JwtSecurityTokenHandler().WriteToken(token), expiraEm);
    }
}
