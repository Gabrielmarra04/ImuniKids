using ImuniKids.Backend.Models;
using ImuniKids.Backend.Tests.Suporte;
using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;

namespace ImuniKids.Backend.Tests;

/// GET /api/v1/crianca e PUT /api/v1/crianca/{criancaId}: listagem e edicao
/// das criancas do responsavel autenticado (RF-102).
public class CriancaResponsavelEndpointTests : IClassFixture<ApiFactory>
{
    private readonly ApiFactory _factory;

    public CriancaResponsavelEndpointTests(ApiFactory factory)
    {
        _factory = factory;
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

    private static async Task<string?> ErrorCode(HttpResponseMessage resposta)
    {
        var corpo = await resposta.Content.ReadFromJsonAsync<JsonElement>();
        return corpo.GetProperty("errorCode").GetString();
    }

    private Crianca NovaCrianca(
        string id,
        string cpf,
        string nome = "Helena Carvalho",
        string responsavelId = Dados.ResponsavelVinculado)
    {
        var crianca = Dados.NovaCrianca(id: id);
        crianca.NomeCompleto = nome;
        crianca.Cpf = cpf;
        crianca.Responsaveis = new List<string> { responsavelId };
        return crianca;
    }

    private static object Corpo(
        string nome = "Helena Souza",
        string dataNascimento = "2024-05-10",
        string sexo = "feminino",
        string cpf = "52998224725",
        string? alergia = null) => new
    {
        nomeCompleto = nome,
        dataNascimento,
        sexo,
        cpf,
        alergia
    };

    [Fact]
    public async Task Lista_sem_token_retorna_401()
    {
        var resposta = await ClienteCom(null).GetAsync("/api/v1/crianca");

        Assert.Equal(HttpStatusCode.Unauthorized, resposta.StatusCode);
    }

    [Fact]
    public async Task Lista_com_profissional_retorna_403()
    {
        var token = TokenDeTeste.Gerar(Dados.Profissional, TiposUsuario.Profissional);

        var resposta = await ClienteCom(token).GetAsync("/api/v1/crianca");

        Assert.Equal(HttpStatusCode.Forbidden, resposta.StatusCode);
    }

    [Fact]
    public async Task Lista_devolve_somente_as_criancas_do_responsavel_em_ordem_alfabetica()
    {
        const string responsavel = "650000000000000000000888";
        _factory.Criancas
            .Adicionar(NovaCrianca("650000000000000000000881", "11144477735", "Zeca", responsavel))
            .Adicionar(NovaCrianca("650000000000000000000882", "39053344705", "Ana Clara", responsavel))
            .Adicionar(NovaCrianca("650000000000000000000883", "93541134780", "Helena Carvalho", Dados.OutroResponsavel));

        var token = TokenDeTeste.Gerar(responsavel, TiposUsuario.Responsavel);
        var resposta = await ClienteCom(token).GetAsync("/api/v1/crianca");

        Assert.Equal(HttpStatusCode.OK, resposta.StatusCode);
        Assert.True(resposta.Headers.CacheControl?.NoStore);

        var criancas = await resposta.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(2, criancas.GetArrayLength());
        Assert.Equal(
            new[] { "Ana Clara", "Zeca" },
            criancas.EnumerateArray().Select(c => c.GetProperty("nomeCompleto").GetString()));
        Assert.Equal(
            new[] { "39053344705", "11144477735" },
            criancas.EnumerateArray().Select(c => c.GetProperty("cpf").GetString()));
    }

    [Fact]
    public async Task Atualizar_grava_os_dados_e_devolve_a_crianca()
    {
        const string criancaId = "650000000000000000000301";
        _factory.Criancas.Adicionar(NovaCrianca(criancaId, "12345678909"));
        var token = TokenDeTeste.Gerar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        var resposta = await ClienteCom(token).PutAsJsonAsync(
            $"/api/v1/crianca/{criancaId}",
            Corpo(nome: "Helena Souza", cpf: "529.982.247-25", alergia: "poeira"));

        Assert.Equal(HttpStatusCode.OK, resposta.StatusCode);

        var corpo = await resposta.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(criancaId, corpo.GetProperty("id").GetString());
        Assert.Equal("Helena Souza", corpo.GetProperty("nomeCompleto").GetString());
        Assert.Equal("52998224725", corpo.GetProperty("cpf").GetString());
        Assert.Equal("poeira", corpo.GetProperty("alergia").GetString());

        var persistida = _factory.Criancas.Obter(criancaId);
        Assert.Equal("Helena Souza", persistida.NomeCompleto);
        Assert.Equal("52998224725", persistida.Cpf);
        Assert.Equal("poeira", persistida.Alergia);
        Assert.Contains(Dados.ResponsavelVinculado, persistida.Responsaveis);
    }

    [Fact]
    public async Task Atualizar_com_profissional_retorna_403()
    {
        const string criancaId = "650000000000000000000302";
        _factory.Criancas.Adicionar(NovaCrianca(criancaId, "52998224725"));
        var token = TokenDeTeste.Gerar(Dados.Profissional, TiposUsuario.Profissional);

        var resposta = await ClienteCom(token).PutAsJsonAsync(
            $"/api/v1/crianca/{criancaId}",
            Corpo());

        Assert.Equal(HttpStatusCode.Forbidden, resposta.StatusCode);
    }

    [Fact]
    public async Task Atualizar_crianca_de_outro_responsavel_retorna_403()
    {
        const string criancaId = "650000000000000000000303";
        _factory.Criancas.Adicionar(NovaCrianca(criancaId, "11144477735", responsavelId: Dados.OutroResponsavel));
        var token = TokenDeTeste.Gerar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        var resposta = await ClienteCom(token).PutAsJsonAsync(
            $"/api/v1/crianca/{criancaId}",
            Corpo(cpf: "11144477735"));

        Assert.Equal(HttpStatusCode.Forbidden, resposta.StatusCode);
        Assert.Equal("ACESSO_NEGADO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Atualizar_id_inexistente_retorna_404()
    {
        var token = TokenDeTeste.Gerar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        var resposta = await ClienteCom(token).PutAsJsonAsync("/api/v1/crianca/abc", Corpo());

        Assert.Equal(HttpStatusCode.NotFound, resposta.StatusCode);
        Assert.Equal("CRIANCA_NAO_ENCONTRADA", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Atualizar_com_cpf_de_outra_crianca_retorna_409()
    {
        const string criancaId = "650000000000000000000304";
        _factory.Criancas
            .Adicionar(NovaCrianca(criancaId, "93541134780"))
            .Adicionar(NovaCrianca("650000000000000000000305", "98765432100", "Outra Crianca"));
        var token = TokenDeTeste.Gerar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        var resposta = await ClienteCom(token).PutAsJsonAsync(
            $"/api/v1/crianca/{criancaId}",
            Corpo(cpf: "98765432100"));

        Assert.Equal(HttpStatusCode.Conflict, resposta.StatusCode);
        Assert.Equal("CRIANCA_JA_CADASTRADA", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Atualizar_com_dados_invalidos_retorna_400()
    {
        const string criancaId = "650000000000000000000306";
        _factory.Criancas.Adicionar(NovaCrianca(criancaId, "39053344705"));
        var token = TokenDeTeste.Gerar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        var resposta = await ClienteCom(token).PutAsJsonAsync(
            $"/api/v1/crianca/{criancaId}",
            Corpo(nome: "He", cpf: "39053344705"));

        Assert.Equal(HttpStatusCode.BadRequest, resposta.StatusCode);
        Assert.Equal("DADOS_INVALIDOS", await ErrorCode(resposta));
    }
}
