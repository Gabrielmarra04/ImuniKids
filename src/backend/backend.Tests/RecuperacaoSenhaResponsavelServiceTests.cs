using System.Text.RegularExpressions;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Hosting.Internal;
using Microsoft.Extensions.Logging.Abstractions;

namespace ImuniKids.Backend.Tests;

/// Recuperacao de senha pela tela de login: codigo de 6 digitos por e-mail + nova senha.
public class RecuperacaoSenhaResponsavelServiceTests
{
    private const string Email = "ana@email.com";

    private readonly UsuarioServiceFake _usuarios = new();
    private readonly CodigoRecuperacaoSenhaRepositoryFake _codigos = new();
    private readonly EmailServiceFake _email = new();
    private readonly RelogioFake _relogio = new(new DateTimeOffset(2026, 12, 1, 12, 0, 0, TimeSpan.Zero));
    private readonly RecuperacaoSenhaResponsavelService _servico;

    public RecuperacaoSenhaResponsavelServiceTests()
    {
        _usuarios.Adicionar(new Usuario
        {
            Id = "u1",
            TipoUsuario = TiposUsuario.Responsavel,
            NomeCompleto = "Ana Carvalho",
            Email = Email,
            SenhaHash = "senhaAntiga"
        });

        _servico = new RecuperacaoSenhaResponsavelService(
            _usuarios,
            _codigos,
            _email,
            _relogio,
            new HostingEnvironment { EnvironmentName = Environments.Production },
            NullLogger<RecuperacaoSenhaResponsavelService>.Instance);
    }

    private Task<ResultadoRecuperacaoSenhaResponsavel> Solicitar(string email = Email) =>
        _servico.SolicitarAsync(new SolicitarRecuperacaoSenhaRequest { Email = email }, CancellationToken.None);

    private Task<ResultadoRecuperacaoSenhaResponsavel> Confirmar(string codigo, string novaSenha = "senhaNova123", string email = Email) =>
        _servico.ConfirmarAsync(
            new ConfirmarRecuperacaoSenhaRequest { Email = email, Codigo = codigo, NovaSenha = novaSenha },
            CancellationToken.None);

    private string CodigoDoUltimoEmail() =>
        Regex.Match(_email.Enviados[^1].Corpo, @"\b\d{6}\b").Value;

    private string SenhaAtual() => _usuarios.ObterPorEmailAsync(Email, CancellationToken.None).Result!.SenhaHash;

    private string CodigoErrado() => CodigoDoUltimoEmail() == "000000" ? "111111" : "000000";

    [Fact]
    public async Task Solicitar_envia_email_com_codigo_de_6_digitos_e_nao_grava_o_codigo_em_texto()
    {
        var resultado = await Solicitar();

        Assert.Equal(StatusRecuperacaoSenhaResponsavel.Ok, resultado.Status);
        var email = Assert.Single(_email.Enviados);
        Assert.Equal(Email, email.Destinatario);

        var codigo = CodigoDoUltimoEmail();
        Assert.Matches(@"^\d{6}$", codigo);

        var gravado = await _codigos.ObterAsync("u1", CancellationToken.None);
        Assert.NotNull(gravado);
        Assert.NotEqual(codigo, gravado!.CodigoHash);
        Assert.Equal(_relogio.Agora.UtcDateTime + RecuperacaoSenhaResponsavelService.Validade, gravado.ExpiraEm);
    }

    [Fact]
    public async Task Solicitar_com_email_sem_conta_responde_ok_sem_enviar_email()
    {
        var resultado = await Solicitar("ninguem@email.com");

        Assert.Equal(StatusRecuperacaoSenhaResponsavel.Ok, resultado.Status);
        Assert.Empty(_email.Enviados);
        Assert.Equal(0, _codigos.Total);
    }

    [Fact]
    public async Task Solicitar_com_email_invalido_retorna_dados_invalidos()
    {
        var resultado = await Solicitar("email-invalido");

        Assert.Equal(StatusRecuperacaoSenhaResponsavel.DadosInvalidos, resultado.Status);
    }

    [Fact]
    public async Task Solicitar_de_novo_em_menos_de_um_minuto_nao_reenvia()
    {
        await Solicitar();
        _relogio.Avancar(TimeSpan.FromSeconds(30));

        await Solicitar();

        Assert.Single(_email.Enviados);
    }

    [Fact]
    public async Task Novo_codigo_invalida_o_anterior()
    {
        await Solicitar();
        var primeiro = CodigoDoUltimoEmail();
        _relogio.Avancar(TimeSpan.FromMinutes(2));
        await Solicitar();
        var segundo = CodigoDoUltimoEmail();

        if (primeiro != segundo)
        {
            Assert.Equal(StatusRecuperacaoSenhaResponsavel.CodigoInvalido, (await Confirmar(primeiro)).Status);
        }

        Assert.Equal(StatusRecuperacaoSenhaResponsavel.Ok, (await Confirmar(segundo)).Status);
    }

    [Fact]
    public async Task Confirmar_com_codigo_certo_troca_a_senha_e_consome_o_codigo()
    {
        await Solicitar();
        var codigo = CodigoDoUltimoEmail();

        var resultado = await Confirmar(codigo);

        Assert.Equal(StatusRecuperacaoSenhaResponsavel.Ok, resultado.Status);
        Assert.Equal("senhaNova123", SenhaAtual());

        // Uso unico: o mesmo codigo nao vale de novo.
        var reuso = await Confirmar(codigo, novaSenha: "outraSenha1");
        Assert.Equal(StatusRecuperacaoSenhaResponsavel.CodigoInvalido, reuso.Status);
        Assert.Equal("senhaNova123", SenhaAtual());
    }

    [Fact]
    public async Task Confirmar_com_codigo_errado_nao_troca_a_senha()
    {
        await Solicitar();

        var resultado = await Confirmar(CodigoErrado());

        Assert.Equal(StatusRecuperacaoSenhaResponsavel.CodigoInvalido, resultado.Status);
        Assert.Equal("senhaAntiga", SenhaAtual());
    }

    [Fact]
    public async Task Confirmar_com_codigo_expirado_retorna_codigo_invalido()
    {
        await Solicitar();
        var codigo = CodigoDoUltimoEmail();
        _relogio.Avancar(RecuperacaoSenhaResponsavelService.Validade + TimeSpan.FromSeconds(1));

        var resultado = await Confirmar(codigo);

        Assert.Equal(StatusRecuperacaoSenhaResponsavel.CodigoInvalido, resultado.Status);
        Assert.Equal("senhaAntiga", SenhaAtual());
    }

    [Fact]
    public async Task Depois_de_5_tentativas_erradas_nem_o_codigo_certo_vale()
    {
        await Solicitar();
        var codigo = CodigoDoUltimoEmail();
        var errado = CodigoErrado();

        for (var i = 0; i < RecuperacaoSenhaResponsavelService.MaximoTentativas; i++)
        {
            Assert.Equal(StatusRecuperacaoSenhaResponsavel.CodigoInvalido, (await Confirmar(errado)).Status);
        }

        var resultado = await Confirmar(codigo);

        Assert.Equal(StatusRecuperacaoSenhaResponsavel.CodigoInvalido, resultado.Status);
        Assert.Equal("senhaAntiga", SenhaAtual());
    }

    [Fact]
    public async Task Confirmar_sem_ter_solicitado_retorna_codigo_invalido()
    {
        var resultado = await Confirmar("123456");

        Assert.Equal(StatusRecuperacaoSenhaResponsavel.CodigoInvalido, resultado.Status);
    }

    [Fact]
    public async Task Confirmar_com_email_sem_conta_retorna_codigo_invalido()
    {
        var resultado = await Confirmar("123456", email: "ninguem@email.com");

        Assert.Equal(StatusRecuperacaoSenhaResponsavel.CodigoInvalido, resultado.Status);
    }

    [Theory]
    [InlineData("12345", "senhaNova123")]
    [InlineData("1234567", "senhaNova123")]
    [InlineData("12a456", "senhaNova123")]
    [InlineData("123456", "12345")]
    public async Task Confirmar_com_codigo_ou_senha_fora_do_formato_retorna_dados_invalidos(string codigo, string novaSenha)
    {
        var resultado = await Confirmar(codigo, novaSenha);

        Assert.Equal(StatusRecuperacaoSenhaResponsavel.DadosInvalidos, resultado.Status);
    }
}
