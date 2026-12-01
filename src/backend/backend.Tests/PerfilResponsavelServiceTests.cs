using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;

namespace ImuniKids.Backend.Tests;

/// RF-117: consulta e edicao do perfil do responsavel (nome, e-mail e telefone).
public class PerfilResponsavelServiceTests
{
    private const string Id = Dados.ResponsavelVinculado;

    private readonly UsuarioServiceFake _usuarios = new();
    private readonly PerfilResponsavelService _servico;

    public PerfilResponsavelServiceTests()
    {
        _usuarios.Adicionar(Responsavel(Id, "ana@email.com"));
        _servico = new PerfilResponsavelService(_usuarios);
    }

    private static Usuario Responsavel(string id, string email) => new()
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

    private static AtualizarPerfilResponsavelRequest Edicao(
        string? nome = "Ana Souza",
        string? email = "ana.souza@email.com",
        string? telefone = "31999990000") =>
        new() { NomeCompleto = nome, Email = email, Telefone = telefone };

    [Fact]
    public async Task Consulta_devolve_os_dados_do_proprio_responsavel()
    {
        var resultado = await _servico.ObterAsync(Id, CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.Ok, resultado.Status);
        var perfil = resultado.Resposta!;
        Assert.Equal(Id, perfil.Id);
        Assert.Equal(Dados.NomeDoResponsavel, perfil.NomeCompleto);
        Assert.Equal("ana@email.com", perfil.Email);
        Assert.Equal(Dados.Cpf, perfil.Cpf);
        Assert.Equal("Mãe", perfil.Parentesco);
        Assert.Equal("31999990000", perfil.Telefone);
    }

    [Fact]
    public async Task Consulta_de_conta_inexistente_retorna_nao_encontrado()
    {
        var resultado = await _servico.ObterAsync(Dados.OutroResponsavel, CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.NaoEncontrado, resultado.Status);
    }

    [Fact]
    public async Task Consulta_de_conta_que_nao_e_responsavel_retorna_nao_encontrado()
    {
        _usuarios.Adicionar(new Usuario { Id = Dados.Profissional, TipoUsuario = TiposUsuario.Profissional });

        var resultado = await _servico.ObterAsync(Dados.Profissional, CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.NaoEncontrado, resultado.Status);
    }

    [Fact]
    public async Task Edicao_salva_nome_e_email_normalizados()
    {
        var resultado = await _servico.AtualizarAsync(
            Id,
            Edicao(nome: "  Ana Souza  ", email: "  Ana.Souza@Email.com "),
            CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.Ok, resultado.Status);
        Assert.Equal("Ana Souza", resultado.Resposta!.NomeCompleto);
        Assert.Equal("ana.souza@email.com", resultado.Resposta.Email);

        var salvo = await _usuarios.ObterPorIdAsync(Id, CancellationToken.None);
        Assert.Equal("Ana Souza", salvo!.NomeCompleto);
        Assert.Equal("ana.souza@email.com", salvo.Email);
    }

    [Theory]
    [InlineData("(11) 98765-4321", "11987654321")]
    [InlineData("11 3333-4444", "1133334444")]
    public async Task Edicao_salva_o_telefone_somente_com_digitos(string informado, string esperado)
    {
        var resultado = await _servico.AtualizarAsync(Id, Edicao(telefone: informado), CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.Ok, resultado.Status);
        Assert.Equal(esperado, resultado.Resposta!.Telefone);
        var salvo = await _usuarios.ObterPorIdAsync(Id, CancellationToken.None);
        Assert.Equal(esperado, salvo!.Telefone);
    }

    [Fact]
    public async Task Edicao_nao_altera_cpf_parentesco_nem_senha()
    {
        await _servico.AtualizarAsync(Id, Edicao(), CancellationToken.None);

        var salvo = await _usuarios.ObterPorIdAsync(Id, CancellationToken.None);
        Assert.Equal(Dados.Cpf, salvo!.Cpf);
        Assert.Equal("Mãe", salvo.Parentesco);
        Assert.Equal("hash-secreto", salvo.SenhaHash);
    }

    [Fact]
    public async Task Edicao_mantendo_o_proprio_email_e_permitida()
    {
        var resultado = await _servico.AtualizarAsync(Id, Edicao(email: "ana@email.com"), CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.Ok, resultado.Status);
        Assert.Equal("ana@email.com", resultado.Resposta!.Email);
    }

    [Fact]
    public async Task Edicao_com_email_de_outra_conta_retorna_email_ja_cadastrado()
    {
        _usuarios.Adicionar(Responsavel(Dados.OutroResponsavel, "outra@email.com"));

        var resultado = await _servico.AtualizarAsync(Id, Edicao(email: "outra@email.com"), CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.EmailJaCadastrado, resultado.Status);
        var salvo = await _usuarios.ObterPorIdAsync(Id, CancellationToken.None);
        Assert.Equal("ana@email.com", salvo!.Email);
    }

    [Fact]
    public async Task Edicao_recusada_pelo_indice_unico_retorna_email_ja_cadastrado()
    {
        // Outra requisicao grava o mesmo e-mail depois da verificacao do servico.
        _usuarios.SimularCorridaDeEmail = true;

        var resultado = await _servico.AtualizarAsync(Id, Edicao(), CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.EmailJaCadastrado, resultado.Status);
        var salvo = await _usuarios.ObterPorIdAsync(Id, CancellationToken.None);
        Assert.Equal("ana@email.com", salvo!.Email);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    [InlineData("Al")]
    public async Task Edicao_com_nome_invalido_retorna_dados_invalidos(string? nome)
    {
        var resultado = await _servico.AtualizarAsync(Id, Edicao(nome: nome), CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.DadosInvalidos, resultado.Status);
    }

    [Fact]
    public async Task Edicao_com_nome_acima_de_120_caracteres_retorna_dados_invalidos()
    {
        var resultado = await _servico.AtualizarAsync(Id, Edicao(nome: new string('a', 121)), CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.DadosInvalidos, resultado.Status);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("sem-arroba")]
    [InlineData("ana@semponto")]
    public async Task Edicao_com_email_invalido_retorna_dados_invalidos(string? email)
    {
        var resultado = await _servico.AtualizarAsync(Id, Edicao(email: email), CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.DadosInvalidos, resultado.Status);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("123456789")]
    [InlineData("319999900001")]
    public async Task Edicao_com_telefone_invalido_retorna_dados_invalidos(string? telefone)
    {
        var resultado = await _servico.AtualizarAsync(Id, Edicao(telefone: telefone), CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.DadosInvalidos, resultado.Status);
        var salvo = await _usuarios.ObterPorIdAsync(Id, CancellationToken.None);
        Assert.Equal("31999990000", salvo!.Telefone);
    }

    [Fact]
    public async Task Edicao_de_conta_inexistente_retorna_nao_encontrado()
    {
        var resultado = await _servico.AtualizarAsync(Dados.OutroResponsavel, Edicao(), CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.NaoEncontrado, resultado.Status);
    }

    private static AlterarSenhaResponsavelRequest TrocaDeSenha(string senhaAtual = "hash-secreto", string novaSenha = "senhaNova123") =>
        new() { SenhaAtual = senhaAtual, NovaSenha = novaSenha };

    private async Task<string> SenhaGravada() =>
        (await _usuarios.ObterPorIdAsync(Id, CancellationToken.None))!.SenhaHash;

    [Fact]
    public async Task Troca_de_senha_com_a_senha_atual_correta_grava_a_nova()
    {
        var resultado = await _servico.AlterarSenhaAsync(Id, TrocaDeSenha(), CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.Ok, resultado.Status);
        Assert.Equal("senhaNova123", await SenhaGravada());
    }

    [Fact]
    public async Task Troca_de_senha_com_a_senha_atual_errada_nao_altera()
    {
        var resultado = await _servico.AlterarSenhaAsync(Id, TrocaDeSenha(senhaAtual: "errada"), CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.SenhaAtualIncorreta, resultado.Status);
        Assert.Equal("hash-secreto", await SenhaGravada());
    }

    [Theory]
    [InlineData("", "senhaNova123")]
    [InlineData("hash-secreto", "12345")]
    [InlineData("hash-secreto", "      ")]
    public async Task Troca_de_senha_com_dados_invalidos_retorna_dados_invalidos(string senhaAtual, string novaSenha)
    {
        var resultado = await _servico.AlterarSenhaAsync(Id, TrocaDeSenha(senhaAtual, novaSenha), CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.DadosInvalidos, resultado.Status);
        Assert.Equal("hash-secreto", await SenhaGravada());
    }

    [Fact]
    public async Task Troca_de_senha_de_conta_inexistente_retorna_nao_encontrado()
    {
        var resultado = await _servico.AlterarSenhaAsync(Dados.OutroResponsavel, TrocaDeSenha(), CancellationToken.None);

        Assert.Equal(StatusPerfilResponsavel.NaoEncontrado, resultado.Status);
    }
}
