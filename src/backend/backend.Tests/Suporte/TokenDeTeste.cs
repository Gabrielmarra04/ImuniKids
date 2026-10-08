using ImuniKids.Backend.Models;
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
        TimeSpan? validade = null,
        IReadOnlyDictionary<string, string>? claimsAdicionais = null)
    {
        var agora = DateTime.UtcNow;
        var duracao = validade ?? TimeSpan.FromHours(1);

        var claims = new Dictionary<string, object>();
        if (usuarioId is not null) claims["sub"] = usuarioId;
        if (tipoUsuario is not null)
        {
            // Como o TokenService: o perfil vai em "tipoUsuario" e em "role" (usado por [Authorize(Roles)]).
            claims["tipoUsuario"] = tipoUsuario;
            claims["role"] = tipoUsuario;
        }

        foreach (var (nome, valor) in claimsAdicionais ?? new Dictionary<string, string>())
        {
            claims[nome] = valor;
        }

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

    /// <summary>Token de profissional com as claims que o AuthService grava no login.</summary>
    public static string Profissional(string id = Dados.Profissional, TimeSpan? validade = null) =>
        Gerar(id, TiposUsuario.Profissional, validade: validade, claimsAdicionais: new Dictionary<string, string>
        {
            ["nome"] = Dados.NomeDoProfissional,
            ["cnes"] = Dados.Cnes,
            ["estabelecimento"] = Dados.Estabelecimento
        });

    public static string Responsavel(string id = Dados.ResponsavelVinculado, TimeSpan? validade = null) =>
        Gerar(id, TiposUsuario.Responsavel, validade: validade, claimsAdicionais: new Dictionary<string, string>
        {
            ["nome"] = Dados.NomeDoResponsavel
        });
}
