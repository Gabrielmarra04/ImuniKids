using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.RegularExpressions;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;

namespace ImuniKids.Backend.Tests;

/// Recuperacao de senha pela API: POST /api/v1/auth/responsavel/recuperar-senha/{solicitar,confirmar}.
public class RecuperacaoSenhaEndpointTests : IClassFixture<RecuperacaoSenhaEndpointTests.ApiComRecuperacaoFake>
{
    private const string UrlSolicitar = "/api/v1/auth/responsavel/recuperar-senha/solicitar";
    private const string UrlConfirmar = "/api/v1/auth/responsavel/recuperar-senha/confirmar";

    public sealed class ApiComRecuperacaoFake : ApiFactory
    {
        internal UsuarioServiceFake Usuarios { get; private set; } = new();

        internal CodigoRecuperacaoSenhaRepositoryFake Codigos { get; private set; } = new();

        internal EmailServiceFake Email { get; private set; } = new();

        internal void Reiniciar()
        {
            Usuarios = new UsuarioServiceFake();
            Codigos = new CodigoRecuperacaoSenhaRepositoryFake();
            Email = new EmailServiceFake();
        }

        protected override void ConfigurarServicos(IServiceCollection services)
        {
            services.RemoveAll<IUsuarioService>();
            services.AddScoped<IUsuarioService>(_ => Usuarios);
            services.RemoveAll<ICodigoRecuperacaoSenhaRepository>();
            services.AddScoped<ICodigoRecuperacaoSenhaRepository>(_ => Codigos);
            services.RemoveAll<IEmailService>();
            services.AddScoped<IEmailService>(_ => Email);
        }
    }

    private readonly ApiComRecuperacaoFake _factory;

    public RecuperacaoSenhaEndpointTests(ApiComRecuperacaoFake factory)
    {
        _factory = factory;
        _factory.Reiniciar();
        _factory.Usuarios.Adicionar(new Usuario
        {
            Id = Dados.ResponsavelVinculado,
            TipoUsuario = TiposUsuario.Responsavel,
            NomeCompleto = Dados.NomeDoResponsavel,
            Email = "ana@email.com",
            SenhaHash = "senhaAntiga"
        });
    }

    private static async Task<string?> ErrorCode(HttpResponseMessage resposta) =>
        (await resposta.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("errorCode").GetString();

    [Fact]
    public async Task Fluxo_completo_troca_a_senha_com_o_codigo_recebido_por_email()
    {
        var cliente = _factory.CreateClient();

        var solicitar = await cliente.PostAsJsonAsync(UrlSolicitar, new { email = "ana@email.com" });
        Assert.Equal(HttpStatusCode.Accepted, solicitar.StatusCode);

        var codigo = Regex.Match(Assert.Single(_factory.Email.Enviados).Corpo, @"\b\d{6}\b").Value;

        var confirmar = await cliente.PostAsJsonAsync(UrlConfirmar, new { email = "ana@email.com", codigo, novaSenha = "senhaNova123" });

        Assert.Equal(HttpStatusCode.NoContent, confirmar.StatusCode);
        var conta = await _factory.Usuarios.ObterPorIdAsync(Dados.ResponsavelVinculado, CancellationToken.None);
        Assert.Equal("senhaNova123", conta!.SenhaHash);
    }

    [Fact]
    public async Task Solicitar_com_email_sem_conta_tambem_retorna_202()
    {
        var resposta = await _factory.CreateClient().PostAsJsonAsync(UrlSolicitar, new { email = "ninguem@email.com" });

        Assert.Equal(HttpStatusCode.Accepted, resposta.StatusCode);
        Assert.Empty(_factory.Email.Enviados);
    }

    [Fact]
    public async Task Confirmar_com_codigo_errado_retorna_400_codigo_invalido()
    {
        var resposta = await _factory.CreateClient().PostAsJsonAsync(UrlConfirmar, new { email = "ana@email.com", codigo = "123456", novaSenha = "senhaNova123" });

        Assert.Equal(HttpStatusCode.BadRequest, resposta.StatusCode);
        Assert.Equal("CODIGO_INVALIDO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Endpoint_antigo_que_trocava_a_senha_so_com_o_email_nao_existe_mais()
    {
        var resposta = await _factory.CreateClient().PostAsJsonAsync(
            "/api/v1/auth/responsavel/recuperar-senha",
            new { email = "ana@email.com", novaSenha = "senhaNova123" });

        Assert.Equal(HttpStatusCode.NotFound, resposta.StatusCode);
        var conta = await _factory.Usuarios.ObterPorIdAsync(Dados.ResponsavelVinculado, CancellationToken.None);
        Assert.Equal("senhaAntiga", conta!.SenhaHash);
    }
}
