using ImuniKids.Backend.Models;
using ImuniKids.Backend.Tests.Suporte;
using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;

namespace ImuniKids.Backend.Tests;

public class VacinacaoEndpointTests : IClassFixture<ApiFactory>
{
    private const string CriancaSemVacinas = "650000000000000000000102";
    private const string Rota = "/api/v1/crianca/{0}/vacinacao";

    private readonly ApiFactory _factory;

    public VacinacaoEndpointTests(ApiFactory factory)
    {
        _factory = factory;
        _factory.Criancas
            .Adicionar(Dados.NovaCrianca(new[]
            {
                Dados.Vacina("BCG", new DateOnly(2026, 9, 2), dose: "Unica", lote: "ABC123"),
                Dados.Vacina("Hepatite B", new DateOnly(2026, 9, 2), dose: "1a dose", lote: "XYZ456"),
                Dados.Vacina("Pentavalente", new DateOnly(2026, 11, 2), dose: "2a dose", lote: "PNT789")
            }))
            .Adicionar(Dados.NovaCrianca(id: CriancaSemVacinas));
    }

    private HttpClient ClienteCom(string? token)
    {
        var cliente = _factory.CreateClient();
        if (token is not null)
        {
            cliente.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);
        }

        return cliente;
    }

    private static string Url(string criancaId) => string.Format(Rota, criancaId);

    private static async Task<string?> ErrorCode(HttpResponseMessage resposta)
    {
        var corpo = await resposta.Content.ReadFromJsonAsync<JsonElement>();
        return corpo.GetProperty("errorCode").GetString();
    }

    [Fact]
    public async Task Sem_token_retorna_401()
    {
        var resposta = await ClienteCom(null).GetAsync(Url(Dados.CriancaId));

        Assert.Equal(HttpStatusCode.Unauthorized, resposta.StatusCode);
        Assert.Contains(resposta.Headers.WwwAuthenticate, h => h.Scheme == "Bearer");
        Assert.Equal("TOKEN_AUSENTE", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Token_assinado_com_outra_chave_retorna_401()
    {
        var token = TokenDeTeste.Gerar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel,
            chave: "outra-chave-de-teste-com-mais-de-32-caracteres-999");

        var resposta = await ClienteCom(token).GetAsync(Url(Dados.CriancaId));

        Assert.Equal(HttpStatusCode.Unauthorized, resposta.StatusCode);
        Assert.Equal("TOKEN_INVALIDO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Token_expirado_retorna_401()
    {
        var token = TokenDeTeste.Gerar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel,
            validade: TimeSpan.FromHours(-1));

        var resposta = await ClienteCom(token).GetAsync(Url(Dados.CriancaId));

        Assert.Equal(HttpStatusCode.Unauthorized, resposta.StatusCode);
        Assert.Equal("TOKEN_EXPIRADO", await ErrorCode(resposta));
    }

    [Theory]
    [InlineData(null, TiposUsuario.Responsavel)]
    [InlineData(Dados.ResponsavelVinculado, null)]
    public async Task Token_valido_sem_id_ou_tipo_de_usuario_retorna_401(string? usuarioId, string? tipo)
    {
        var resposta = await ClienteCom(TokenDeTeste.Gerar(usuarioId, tipo)).GetAsync(Url(Dados.CriancaId));

        Assert.Equal(HttpStatusCode.Unauthorized, resposta.StatusCode);
        Assert.Equal("TOKEN_INVALIDO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Responsavel_vinculado_recebe_200_com_o_contrato_do_endpoint_5()
    {
        var token = TokenDeTeste.Gerar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        var resposta = await ClienteCom(token).GetAsync(Url(Dados.CriancaId));

        Assert.Equal(HttpStatusCode.OK, resposta.StatusCode);
        var lista = await resposta.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(JsonValueKind.Array, lista.ValueKind);
        Assert.Equal(new[] { "Pentavalente", "BCG", "Hepatite B" },
            lista.EnumerateArray().Select(item => item.GetProperty("vacina").GetString()));

        var bcg = lista.EnumerateArray().Single(item => item.GetProperty("vacina").GetString() == "BCG");
        Assert.Equal(new[] { "dataAplicacao", "dose", "id", "lote", "profissional", "vacina" },
            bcg.EnumerateObject().Select(p => p.Name).OrderBy(n => n, StringComparer.Ordinal));
        Assert.Equal("2026-09-02", bcg.GetProperty("dataAplicacao").GetString());
        Assert.Equal("Unica", bcg.GetProperty("dose").GetString());
        Assert.Equal("ABC123", bcg.GetProperty("lote").GetString());
        Assert.Equal(24, bcg.GetProperty("id").GetString()!.Length);

        var profissional = bcg.GetProperty("profissional");
        Assert.Equal(new[] { "id", "nome" }, profissional.EnumerateObject().Select(p => p.Name).OrderBy(n => n, StringComparer.Ordinal));
        Assert.Equal(Dados.Profissional, profissional.GetProperty("id").GetString());
        Assert.Equal(Dados.NomeDoProfissional, profissional.GetProperty("nome").GetString());
    }

    [Fact]
    public async Task Crianca_sem_vacinas_retorna_200_com_lista_vazia()
    {
        var token = TokenDeTeste.Gerar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        var resposta = await ClienteCom(token).GetAsync(Url(CriancaSemVacinas));

        Assert.Equal(HttpStatusCode.OK, resposta.StatusCode);
        var lista = await resposta.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(0, lista.GetArrayLength());
    }

    [Fact]
    public async Task Responsavel_nao_vinculado_recebe_403_acesso_negado()
    {
        var token = TokenDeTeste.Gerar(Dados.OutroResponsavel, TiposUsuario.Responsavel);

        var resposta = await ClienteCom(token).GetAsync(Url(Dados.CriancaId));

        Assert.Equal(HttpStatusCode.Forbidden, resposta.StatusCode);
        Assert.Equal("ACESSO_NEGADO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Crianca_inexistente_recebe_404()
    {
        var token = TokenDeTeste.Gerar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        var resposta = await ClienteCom(token).GetAsync(Url("650000000000000000009999"));

        Assert.Equal(HttpStatusCode.NotFound, resposta.StatusCode);
        Assert.Equal("CRIANCA_NAO_ENCONTRADA", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Id_invalido_recebe_404_e_nao_500()
    {
        var token = TokenDeTeste.Gerar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        var resposta = await ClienteCom(token).GetAsync(Url("abc"));

        Assert.Equal(HttpStatusCode.NotFound, resposta.StatusCode);
        Assert.Equal("CRIANCA_NAO_ENCONTRADA", await ErrorCode(resposta));
    }
}
