using System.IdentityModel.Tokens.Jwt;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;

namespace ImuniKids.Backend.Tests;

public class AuthResponsavelServiceTests
{
    private readonly UsuarioServiceFake _usuarios = new();
    private readonly AuthResponsavelService _servico;

    public AuthResponsavelServiceTests()
    {
        _servico = new AuthResponsavelService(_usuarios, JwtDeTeste.CriarTokenService(), new CpfValidator());
    }

    private static CadastroResponsavelRequest Cadastro(
        string nome = "Ana Carvalho",
        string cpf = "123.456.789-09",
        string parentesco = "Mãe",
        string email = "ana@email.com",
        string telefone = "(31) 99999-0000",
        string senha = "123456") =>
        new()
        {
            NomeCompleto = nome,
            Cpf = cpf,
            Parentesco = parentesco,
            Email = email,
            Telefone = telefone,
            Senha = senha
        };

    private static LoginResponsavelRequest Login(string email = "ana@email.com", string senha = "123456") =>
        new() { Email = email, Senha = senha };

    [Fact]
    public async Task Cadastro_cria_conta_com_dados_normalizados()
    {
        var resultado = await _servico.CadastrarAsync(Cadastro(), CancellationToken.None);

        Assert.Equal(StatusCadastroResponsavel.Ok, resultado.Status);
        var resposta = resultado.Resposta!;
        Assert.Equal("12345678909", resposta.Cpf);
        Assert.Equal("31999990000", resposta.Telefone);
        Assert.Equal("ana@email.com", resposta.Email);
        Assert.NotNull(await _usuarios.ObterPorEmailAsync("ana@email.com", CancellationToken.None));
    }

    [Fact]
    public async Task Cadastro_com_email_duplicado_retorna_email_ja_cadastrado()
    {
        _usuarios.Adicionar(new Usuario { Id = "u1", Email = "ana@email.com", Cpf = "98765432100" });

        var resultado = await _servico.CadastrarAsync(Cadastro(), CancellationToken.None);

        Assert.Equal(StatusCadastroResponsavel.EmailJaCadastrado, resultado.Status);
    }

    [Fact]
    public async Task Cadastro_recusado_pelo_indice_unico_retorna_email_ja_cadastrado()
    {
        // Outra requisicao cadastra o mesmo e-mail depois da verificacao do servico.
        _usuarios.SimularCorridaDeEmail = true;

        var resultado = await _servico.CadastrarAsync(Cadastro(), CancellationToken.None);

        Assert.Equal(StatusCadastroResponsavel.EmailJaCadastrado, resultado.Status);
        Assert.Equal(0, _usuarios.Total);
    }

    [Fact]
    public async Task Cadastro_com_cpf_duplicado_retorna_cpf_ja_cadastrado()
    {
        _usuarios.Adicionar(new Usuario { Id = "u1", Email = "outra@email.com", Cpf = "12345678909" });

        var resultado = await _servico.CadastrarAsync(Cadastro(), CancellationToken.None);

        Assert.Equal(StatusCadastroResponsavel.CpfJaCadastrado, resultado.Status);
    }

    [Fact]
    public async Task Cadastro_com_cpf_invalido_retorna_cpf_invalido()
    {
        var resultado = await _servico.CadastrarAsync(Cadastro(cpf: "123.456.789-08"), CancellationToken.None);

        Assert.Equal(StatusCadastroResponsavel.CpfInvalido, resultado.Status);
    }

    [Fact]
    public async Task Cadastro_com_nome_invalido_retorna_dados_invalidos()
    {
        var resultado = await _servico.CadastrarAsync(Cadastro(nome: "Al"), CancellationToken.None);

        Assert.Equal(StatusCadastroResponsavel.DadosInvalidos, resultado.Status);
    }

    [Fact]
    public async Task Cadastro_com_parentesco_invalido_retorna_dados_invalidos()
    {
        var resultado = await _servico.CadastrarAsync(Cadastro(parentesco: "M"), CancellationToken.None);

        Assert.Equal(StatusCadastroResponsavel.DadosInvalidos, resultado.Status);
    }

    [Fact]
    public async Task Cadastro_com_telefone_invalido_retorna_dados_invalidos()
    {
        var resultado = await _servico.CadastrarAsync(Cadastro(telefone: "319999"), CancellationToken.None);

        Assert.Equal(StatusCadastroResponsavel.DadosInvalidos, resultado.Status);
    }

    [Fact]
    public async Task Cadastro_com_email_invalido_retorna_dados_invalidos()
    {
        var resultado = await _servico.CadastrarAsync(Cadastro(email: "anaemail"), CancellationToken.None);

        Assert.Equal(StatusCadastroResponsavel.DadosInvalidos, resultado.Status);
    }

    [Fact]
    public async Task Cadastro_com_senha_curta_retorna_dados_invalidos()
    {
        var resultado = await _servico.CadastrarAsync(Cadastro(senha: "123"), CancellationToken.None);

        Assert.Equal(StatusCadastroResponsavel.DadosInvalidos, resultado.Status);
    }

    [Fact]
    public async Task Login_gera_token_do_responsavel()
    {
        _usuarios.Adicionar(new Usuario
        {
            Id = "650000000000000000000001",
            Email = "ana@email.com",
            Cpf = "12345678909",
            NomeCompleto = "Ana Carvalho",
            SenhaHash = "123456"
        });

        var resultado = await _servico.LoginAsync(Login(), CancellationToken.None);

        Assert.Equal(StatusLoginResponsavel.Ok, resultado.Status);
        Assert.Equal(TiposUsuario.Responsavel, resultado.Resposta!.TipoUsuario);

        var jwt = JwtDeTeste.LerToken(resultado.Resposta.Token);
        Assert.Equal("650000000000000000000001", jwt.Payload[JwtRegisteredClaimNames.Sub]?.ToString());
        Assert.Equal(TiposUsuario.Responsavel, jwt.Payload["tipoUsuario"]?.ToString());
        Assert.Equal("Ana Carvalho", jwt.Payload["nome"]?.ToString());
    }

    [Fact]
    public async Task Login_com_senha_errada_retorna_credenciais_invalidas()
    {
        _usuarios.Adicionar(new Usuario { Id = "u1", Email = "ana@email.com", SenhaHash = "123456" });

        var resultado = await _servico.LoginAsync(Login(senha: "senha-errada"), CancellationToken.None);

        Assert.Equal(StatusLoginResponsavel.CredenciaisInvalidas, resultado.Status);
    }

    [Fact]
    public async Task Login_com_email_inexistente_retorna_credenciais_invalidas()
    {
        var resultado = await _servico.LoginAsync(Login(email: "outra@email.com"), CancellationToken.None);

        Assert.Equal(StatusLoginResponsavel.CredenciaisInvalidas, resultado.Status);
    }

    [Fact]
    public async Task Login_com_dados_invalidos_retorna_dados_invalidos()
    {
        var resultado = await _servico.LoginAsync(Login(email: "anaemail"), CancellationToken.None);

        Assert.Equal(StatusLoginResponsavel.DadosInvalidos, resultado.Status);
    }

    private static RecuperarSenhaResponsavelRequest Recuperacao(
        string email = "ana@email.com",
        string novaSenha = "senhaNova123") =>
        new()
        {
            Email = email,
            NovaSenha = novaSenha
        };

    [Fact]
    public async Task Recuperacao_com_dados_validos_atualiza_senha()
    {
        _usuarios.Adicionar(new Usuario
        {
            Id = "u1",
            Email = "ana@email.com",
            TipoUsuario = TiposUsuario.Responsavel,
            SenhaHash = "senhaAntiga"
        });

        var resultado = await _servico.RecuperarSenhaAsync(
            Recuperacao(), CancellationToken.None);

        Assert.Equal(StatusRecuperacaoSenhaResponsavel.Ok, resultado.Status);

        var login = await _servico.LoginAsync(
            Login(senha: "senhaNova123"), CancellationToken.None);

        Assert.Equal(StatusLoginResponsavel.Ok, login.Status);
    }

    [Fact]
    public async Task Recuperacao_com_email_inexistente_retorna_nao_encontrado()
    {
        var resultado = await _servico.RecuperarSenhaAsync(
            Recuperacao(), CancellationToken.None);

        Assert.Equal(
            StatusRecuperacaoSenhaResponsavel.ResponsavelNaoEncontrado,
            resultado.Status);
    }

    [Fact]
    public async Task Recuperacao_com_senha_curta_retorna_dados_invalidos()
    {
        var resultado = await _servico.RecuperarSenhaAsync(
            Recuperacao(novaSenha: "12345"), CancellationToken.None);

        Assert.Equal(
            StatusRecuperacaoSenhaResponsavel.DadosInvalidos,
            resultado.Status);
    }

    [Fact]
    public async Task Recuperacao_com_email_invalido_retorna_dados_invalidos()
    {
        var resultado = await _servico.RecuperarSenhaAsync(
            Recuperacao(email: "email-invalido"), CancellationToken.None);

        Assert.Equal(
            StatusRecuperacaoSenhaResponsavel.DadosInvalidos,
            resultado.Status);
    }

}
