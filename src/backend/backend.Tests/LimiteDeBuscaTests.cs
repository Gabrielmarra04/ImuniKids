using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.Tests.Suporte;
using Microsoft.Extensions.DependencyInjection;
using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;

namespace ImuniKids.Backend.Tests;

public class LimiteDeBuscaTests : IClassFixture<LimiteDeBuscaTests.ApiComLimiteDeDuasBuscas>
{
    private const string UrlBusca = "/api/v1/crianca/busca";

    private readonly ApiComLimiteDeDuasBuscas _factory;

    public LimiteDeBuscaTests(ApiComLimiteDeDuasBuscas factory)
    {
        _factory = factory;
        _factory.Criancas.Adicionar(Dados.NovaCrianca());
    }

    public sealed class ApiComLimiteDeDuasBuscas : ApiFactory
    {
        protected override void ConfigurarServicos(IServiceCollection services) =>
            services.PostConfigure<AutorizacaoSettings>(settings => settings.LimiteBuscasPorMinuto = 2);
    }

    private Task<HttpResponseMessage> Buscar(string profissionalId)
    {
        var cliente = _factory.CreateClient();
        cliente.DefaultRequestHeaders.Authorization =
            new AuthenticationHeaderValue("Bearer", TokenDeTeste.Profissional(profissionalId));

        return cliente.PostAsJsonAsync(UrlBusca, new { cpf = Dados.Cpf });
    }

    [Fact]
    public async Task Busca_alem_do_limite_por_minuto_retorna_429_somente_para_quem_excedeu()
    {
        Assert.Equal(HttpStatusCode.OK, (await Buscar(Dados.Profissional)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await Buscar(Dados.Profissional)).StatusCode);

        var excedida = await Buscar(Dados.Profissional);

        Assert.Equal(HttpStatusCode.TooManyRequests, excedida.StatusCode);
        Assert.NotNull(excedida.Headers.RetryAfter);
        var corpo = await excedida.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal("LIMITE_DE_BUSCAS_EXCEDIDO", corpo.GetProperty("errorCode").GetString());

        Assert.Equal(HttpStatusCode.OK, (await Buscar(Dados.OutroProfissional)).StatusCode);
    }
}
