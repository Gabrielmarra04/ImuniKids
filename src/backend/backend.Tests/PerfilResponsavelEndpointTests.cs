using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;

namespace ImuniKids.Backend.Tests;

/// RF-117 pela API: GET e PUT /api/v1/responsavel/perfil.
public class PerfilResponsavelEndpointTests : IClassFixture<PerfilResponsavelEndpointTests.ApiComUsuariosFake>
{
    private const string Url = "/api/v1/responsavel/perfil";

    public sealed class ApiComUsuariosFake : ApiFactory
    {
        internal UsuarioServiceFake Usuarios { get; private set; } = new();

        internal void Reiniciar() => Usuarios = new UsuarioServiceFake();

        protected override void ConfigurarServicos(IServiceCollection services)
        {
            services.RemoveAll<IUsuarioService>();
            services.AddScoped<IUsuarioService>(_ => Usuarios);
        }
    }

    private readonly ApiComUsuariosFake _factory;

    public PerfilResponsavelEndpointTests(ApiComUsuariosFake factory)
    {
        _factory = factory;
        _factory.Reiniciar();
        _factory.Usuarios
            .Adicionar(Conta(Dados.ResponsavelVinculado, "ana@email.com"))
            .Adicionar(Conta(Dados.OutroResponsavel, "outra@email.com"));
    }

    private static Usuario Conta(string id, string email) => new()
    {
        Id = id,
        TipoUsuario = TiposUsuario.Responsavel,
        NomeCompleto = Dados.NomeDoResponsavel,
        Cpf = Dados.Cpf,
        Parentesco = "Mãe",
        Email = email,
        Telefone = "31999990000",
        SenhaHash = "hash-secreto"
    };

    private HttpClient Cliente(string? token)
    {
        var cliente = _factory.CreateClient();
        if (token is not null)
        {
            cliente.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);
        }

        return cliente;
    }

    private HttpClient Responsavel(string id = Dados.ResponsavelVinculado) => Cliente(TokenDeTeste.Responsavel(id));

    private static async Task<JsonElement> Json(HttpResponseMessage resposta) =>
        await resposta.Content.ReadFromJsonAsync<JsonElement>();

    private static async Task<string?> ErrorCode(HttpResponseMessage resposta) =>
        (await Json(resposta)).GetProperty("errorCode").GetString();

    [Fact]
    public async Task Get_devolve_o_perfil_do_responsavel_do_token_sem_a_senha()
    {
        var resposta = await Responsavel().GetAsync(Url);

        Assert.Equal(HttpStatusCode.OK, resposta.StatusCode);
        var perfil = await Json(resposta);
        Assert.Equal(Dados.ResponsavelVinculado, perfil.GetProperty("id").GetString());
        Assert.Equal(Dados.NomeDoResponsavel, perfil.GetProperty("nomeCompleto").GetString());
        Assert.Equal("ana@email.com", perfil.GetProperty("email").GetString());
        Assert.Equal(Dados.Cpf, perfil.GetProperty("cpf").GetString());
        Assert.Equal("Mãe", perfil.GetProperty("parentesco").GetString());
        Assert.Equal("31999990000", perfil.GetProperty("telefone").GetString());
        Assert.False(perfil.TryGetProperty("senhaHash", out _));
    }

    [Fact]
    public async Task Get_sem_token_retorna_401_token_ausente()
    {
        var resposta = await Cliente(null).GetAsync(Url);

        Assert.Equal(HttpStatusCode.Unauthorized, resposta.StatusCode);
        Assert.Equal("TOKEN_AUSENTE", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Get_com_token_de_profissional_retorna_403()
    {
        var resposta = await Cliente(TokenDeTeste.Profissional()).GetAsync(Url);

        Assert.Equal(HttpStatusCode.Forbidden, resposta.StatusCode);
        Assert.Equal("ACESSO_NEGADO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Get_de_conta_removida_retorna_404()
    {
        var resposta = await Responsavel("650000000000000000009999").GetAsync(Url);

        Assert.Equal(HttpStatusCode.NotFound, resposta.StatusCode);
        Assert.Equal("RESPONSAVEL_NAO_ENCONTRADO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Put_atualiza_nome_email_e_telefone_e_o_get_seguinte_reflete_a_mudanca()
    {
        var cliente = Responsavel();

        var resposta = await cliente.PutAsJsonAsync(Url, new { nomeCompleto = "Ana Souza", email = "Ana.Souza@Email.com", telefone = "(11) 98765-4321" });

        Assert.Equal(HttpStatusCode.OK, resposta.StatusCode);
        var atualizado = await Json(resposta);
        Assert.Equal("Ana Souza", atualizado.GetProperty("nomeCompleto").GetString());
        Assert.Equal("ana.souza@email.com", atualizado.GetProperty("email").GetString());
        Assert.Equal("11987654321", atualizado.GetProperty("telefone").GetString());
        Assert.Equal(Dados.Cpf, atualizado.GetProperty("cpf").GetString());

        var consulta = await Json(await cliente.GetAsync(Url));
        Assert.Equal("Ana Souza", consulta.GetProperty("nomeCompleto").GetString());
        Assert.Equal("ana.souza@email.com", consulta.GetProperty("email").GetString());
        Assert.Equal("11987654321", consulta.GetProperty("telefone").GetString());
    }

    [Fact]
    public async Task Put_altera_somente_a_conta_do_token()
    {
        await Responsavel().PutAsJsonAsync(Url, new { nomeCompleto = "Ana Souza", email = "ana.souza@email.com", telefone = "11987654321" });

        var outro = await Json(await Responsavel(Dados.OutroResponsavel).GetAsync(Url));
        Assert.Equal(Dados.NomeDoResponsavel, outro.GetProperty("nomeCompleto").GetString());
        Assert.Equal("outra@email.com", outro.GetProperty("email").GetString());
        Assert.Equal("31999990000", outro.GetProperty("telefone").GetString());
    }

    [Fact]
    public async Task Put_com_email_de_outra_conta_retorna_409()
    {
        var resposta = await Responsavel().PutAsJsonAsync(Url, new { nomeCompleto = "Ana Souza", email = "outra@email.com", telefone = "11987654321" });

        Assert.Equal(HttpStatusCode.Conflict, resposta.StatusCode);
        Assert.Equal("EMAIL_JA_CADASTRADO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Put_com_dados_invalidos_retorna_400()
    {
        var resposta = await Responsavel().PutAsJsonAsync(Url, new { nomeCompleto = "Al", email = "invalido" });

        Assert.Equal(HttpStatusCode.BadRequest, resposta.StatusCode);
        Assert.Equal("DADOS_INVALIDOS", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Put_com_telefone_invalido_retorna_400()
    {
        var resposta = await Responsavel().PutAsJsonAsync(Url, new { nomeCompleto = "Ana Souza", email = "ana@email.com", telefone = "1234" });

        Assert.Equal(HttpStatusCode.BadRequest, resposta.StatusCode);
        Assert.Equal("DADOS_INVALIDOS", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Put_sem_token_retorna_401()
    {
        var resposta = await Cliente(null).PutAsJsonAsync(Url, new { nomeCompleto = "Ana Souza", email = "ana@email.com", telefone = "11987654321" });

        Assert.Equal(HttpStatusCode.Unauthorized, resposta.StatusCode);
    }

    [Fact]
    public async Task Home_mostra_o_nome_editado_sem_novo_login()
    {
        // Mesmo token de antes da edicao: a claim "nome" continua com o nome antigo.
        var cliente = Cliente(TokenDeTeste.Gerar(
            Dados.ResponsavelVinculado,
            TiposUsuario.Responsavel,
            claimsAdicionais: new Dictionary<string, string> { ["nome"] = Dados.NomeDoResponsavel }));

        var edicao = await cliente.PutAsJsonAsync(Url, new { nomeCompleto = "Ana Souza", email = "ana@email.com", telefone = "31999990000" });
        Assert.Equal(HttpStatusCode.OK, edicao.StatusCode);

        var home = await cliente.GetAsync("/api/v1/responsavel/home");

        Assert.Equal(HttpStatusCode.OK, home.StatusCode);
        var responsavel = (await Json(home)).GetProperty("responsavel");
        Assert.Equal(Dados.ResponsavelVinculado, responsavel.GetProperty("id").GetString());
        Assert.Equal("Ana Souza", responsavel.GetProperty("nome").GetString());
    }

    [Fact]
    public async Task Put_com_email_gravado_por_outra_requisicao_ao_mesmo_tempo_retorna_409()
    {
        _factory.Usuarios.SimularCorridaDeEmail = true;

        var resposta = await Responsavel().PutAsJsonAsync(Url, new { nomeCompleto = "Ana Souza", email = "nova@email.com", telefone = "31999990000" });

        Assert.Equal(HttpStatusCode.Conflict, resposta.StatusCode);
        Assert.Equal("EMAIL_JA_CADASTRADO", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Put_senha_com_a_senha_atual_correta_retorna_204()
    {
        var resposta = await Responsavel().PutAsJsonAsync(Url + "/senha", new { senhaAtual = "hash-secreto", novaSenha = "senhaNova123" });

        Assert.Equal(HttpStatusCode.NoContent, resposta.StatusCode);
        var conta = await _factory.Usuarios.ObterPorIdAsync(Dados.ResponsavelVinculado, CancellationToken.None);
        Assert.Equal("senhaNova123", conta!.SenhaHash);
    }

    [Fact]
    public async Task Put_senha_com_a_senha_atual_errada_retorna_400()
    {
        var resposta = await Responsavel().PutAsJsonAsync(Url + "/senha", new { senhaAtual = "errada", novaSenha = "senhaNova123" });

        Assert.Equal(HttpStatusCode.BadRequest, resposta.StatusCode);
        Assert.Equal("SENHA_ATUAL_INCORRETA", await ErrorCode(resposta));
    }

    [Fact]
    public async Task Put_senha_sem_token_retorna_401()
    {
        var resposta = await Cliente(null).PutAsJsonAsync(Url + "/senha", new { senhaAtual = "hash-secreto", novaSenha = "senhaNova123" });

        Assert.Equal(HttpStatusCode.Unauthorized, resposta.StatusCode);
    }
}
