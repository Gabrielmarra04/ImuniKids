using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;
using Microsoft.IdentityModel.Tokens;

namespace ImuniKids.Backend.Tests;

public class TokenServiceTests
{
    private readonly TokenService _servico = JwtDeTeste.CriarTokenService();

    [Fact]
    public void Token_contem_identificacao_perfil_e_claims_extras()
    {
        var token = _servico.GerarToken("usuario-1", TiposUsuario.Responsavel, new[]
        {
            new Claim("nome", "Ana Carvalho")
        });

        var jwt = JwtDeTeste.LerToken(token.Token);

        Assert.Equal("usuario-1", jwt.Payload[JwtRegisteredClaimNames.Sub]?.ToString());
        // O ClaimTypes.Role e serializado com o nome longo do .NET; a validacao o entrega como
        // papel do usuario para o [Authorize(Roles = ...)] (ver teste de validacao abaixo).
        Assert.Equal(TiposUsuario.Responsavel, jwt.Payload[ClaimTypes.Role]?.ToString());
        Assert.Equal(TiposUsuario.Responsavel, jwt.Payload["tipoUsuario"]?.ToString());
        Assert.Equal("Ana Carvalho", jwt.Payload["nome"]?.ToString());
    }

    [Fact]
    public void Token_expira_no_prazo_configurado()
    {
        var antes = DateTimeOffset.UtcNow;

        var token = JwtDeTeste.CriarTokenService(30).GerarToken("usuario-1", TiposUsuario.Profissional);

        var depois = DateTimeOffset.UtcNow;
        Assert.InRange(token.ExpiraEm, antes.AddMinutes(30), depois.AddMinutes(30));
    }

    [Fact]
    public void Token_assinado_com_a_mesma_chave_e_aceito_na_validacao()
    {
        var token = _servico.GerarToken("usuario-1", TiposUsuario.Responsavel);

        var principal = new JwtSecurityTokenHandler().ValidateToken(token.Token, ParametrosDeValidacao(), out _);

        Assert.Equal("usuario-1", principal.FindFirstValue(ClaimTypes.NameIdentifier));
        Assert.Equal(TiposUsuario.Responsavel, principal.FindFirstValue(ClaimTypes.Role));
        Assert.True(principal.IsInRole(TiposUsuario.Responsavel));
    }

    [Fact]
    public void Token_assinado_com_outra_chave_e_rejeitado()
    {
        var token = _servico.GerarToken("usuario-1", TiposUsuario.Responsavel);
        var parametros = ParametrosDeValidacao("outra-chave-de-teste-com-mais-de-32-caracteres-999");

        Assert.ThrowsAny<SecurityTokenException>(() =>
            new JwtSecurityTokenHandler().ValidateToken(token.Token, parametros, out _));
    }

    private static TokenValidationParameters ParametrosDeValidacao(string chave = JwtDeTeste.Chave) => new()
    {
        ValidateIssuer = true,
        ValidateAudience = true,
        ValidateLifetime = true,
        ValidateIssuerSigningKey = true,
        ValidIssuer = JwtDeTeste.Emissor,
        ValidAudience = JwtDeTeste.Publico,
        IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(chave))
    };
}
