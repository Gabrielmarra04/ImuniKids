using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;
using System.Text;

namespace ImuniKids.Backend.Tests.Suporte;

internal static class TokenDeTeste
{
    public static string Gerar(
        string? usuarioId,
        string? tipoUsuario,
        string chave = ApiFactory.Chave,
        TimeSpan? validade = null)
    {
        var agora = DateTime.UtcNow;
        var duracao = validade ?? TimeSpan.FromHours(1);

        var claims = new Dictionary<string, object>();
        if (usuarioId is not null) claims["sub"] = usuarioId;
        if (tipoUsuario is not null) claims["tipoUsuario"] = tipoUsuario;

        var descritor = new SecurityTokenDescriptor
        {
            Claims = claims,
            Issuer = ApiFactory.Emissor,
            Audience = ApiFactory.Publico,
            NotBefore = duracao < TimeSpan.Zero ? agora + duracao - TimeSpan.FromHours(1) : agora,
            Expires = agora + duracao,
            SigningCredentials = new SigningCredentials(
                new SymmetricSecurityKey(Encoding.UTF8.GetBytes(chave)),
                SecurityAlgorithms.HmacSha256)
        };

        return new JsonWebTokenHandler().CreateToken(descritor);
    }
}
