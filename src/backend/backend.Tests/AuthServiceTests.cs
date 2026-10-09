using System.IdentityModel.Tokens.Jwt;
using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Models.Datasus;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace ImuniKids.Backend.Tests;

public class AuthServiceTests
{
    private const string Cns = "700406463990141";
    private const string Cnes = "0015245";
    private const string Senha = "123456";

    private readonly DatasusCnesClientFake _datasus = new();
    private readonly ProfissionalServiceFake _profissionais = new();
    private readonly AuthService _servico;

    public AuthServiceTests()
    {
        var consulta = new ConsultaProfissionalService(
            _datasus,
            new CnsValidator(),
            new CboMapper(),
            Options.Create(new DatasusOptions { EnriquecerEstabelecimentos = false }),
            NullLogger<ConsultaProfissionalService>.Instance);

        _servico = new AuthService(consulta, _profissionais, JwtDeTeste.CriarTokenService(), new CnsValidator());
    }

    private void DatasusComVinculoAtivo(string cnes = Cnes)
    {
        _datasus.Profissionais = new[] { new ProfissionalCnes { Id = "cnes-1", Nome = "Rodrigo", Cns = Cns } };
        _datasus.Detalhe = new ProfissionalCnesDetalhe
        {
            Nome = "Rodrigo Figueiredo",
            Cns = Cns,
            Vinculos = new List<VinculoCnes>
            {
                new() { Cnes = cnes, NomeFantasia = "UBS Centro", Existe = "0" }
            }
        };
    }

    private static PrimeiroAcessoProfissionalRequest PrimeiroAcesso(
        string cns = Cns, string cnes = Cnes, string senha = Senha) =>
        new() { Cns = cns, Cnes = cnes, Senha = senha };

    private static LoginProfissionalRequest Login(string cns = Cns, string cnes = Cnes, string senha = Senha) =>
        new() { Cns = cns, Cnes = cnes, Senha = senha };

    [Fact]
    public async Task Primeiro_acesso_cria_conta_com_cnes_ativo()
    {
        DatasusComVinculoAtivo();

        var resultado = await _servico.PrimeiroAcessoAsync(PrimeiroAcesso(), CancellationToken.None);

        Assert.Equal(StatusPrimeiroAcesso.Ok, resultado.Status);
        Assert.Equal(Cns, resultado.Resposta!.Cns);
        Assert.NotNull(await _profissionais.ObterPorCnsAsync(Cns, CancellationToken.None));
    }

    [Fact]
    public async Task Primeiro_acesso_com_cns_invalido_retorna_cns_invalido()
    {
        var resultado = await _servico.PrimeiroAcessoAsync(PrimeiroAcesso(cns: "123"), CancellationToken.None);

        Assert.Equal(StatusPrimeiroAcesso.CnsInvalido, resultado.Status);
    }

    [Fact]
    public async Task Primeiro_acesso_com_senha_curta_retorna_dados_invalidos()
    {
        var resultado = await _servico.PrimeiroAcessoAsync(PrimeiroAcesso(senha: "123"), CancellationToken.None);

        Assert.Equal(StatusPrimeiroAcesso.DadosInvalidos, resultado.Status);
    }

    [Fact]
    public async Task Primeiro_acesso_com_conta_existente_retorna_conta_ja_existe()
    {
        _profissionais.Adicionar(new Profissional { Id = "p1", Cns = Cns, SenhaHash = Senha });

        var resultado = await _servico.PrimeiroAcessoAsync(PrimeiroAcesso(), CancellationToken.None);

        Assert.Equal(StatusPrimeiroAcesso.ContaJaExiste, resultado.Status);
    }

    [Fact]
    public async Task Primeiro_acesso_com_cnes_fora_dos_vinculos_retorna_cnes_nao_vinculado()
    {
        DatasusComVinculoAtivo(cnes: "9999999");

        var resultado = await _servico.PrimeiroAcessoAsync(PrimeiroAcesso(), CancellationToken.None);

        Assert.Equal(StatusPrimeiroAcesso.CnesNaoVinculado, resultado.Status);
    }

    [Fact]
    public async Task Primeiro_acesso_com_datasus_fora_retorna_datasus_indisponivel()
    {
        _datasus.Falha = new HttpRequestException("falha simulada");

        var resultado = await _servico.PrimeiroAcessoAsync(PrimeiroAcesso(), CancellationToken.None);

        Assert.Equal(StatusPrimeiroAcesso.DatasusIndisponivel, resultado.Status);
    }

    [Fact]
    public async Task Login_gera_token_com_os_dados_do_profissional()
    {
        _profissionais.Adicionar(new Profissional { Id = "p1", Cns = Cns, SenhaHash = Senha });
        DatasusComVinculoAtivo();

        var resultado = await _servico.LoginAsync(Login(), CancellationToken.None);

        Assert.Equal(StatusLogin.Ok, resultado.Status);
        Assert.Equal(TiposUsuario.Profissional, resultado.Resposta!.TipoUsuario);

        var jwt = JwtDeTeste.LerToken(resultado.Resposta.Token);
        Assert.Equal("p1", jwt.Payload[JwtRegisteredClaimNames.Sub]?.ToString());
        Assert.Equal(Cnes, jwt.Payload["cnes"]?.ToString());
        Assert.Equal("Rodrigo Figueiredo", jwt.Payload["nome"]?.ToString());
    }

    [Fact]
    public async Task Login_com_senha_errada_retorna_credenciais_invalidas()
    {
        _profissionais.Adicionar(new Profissional { Id = "p1", Cns = Cns, SenhaHash = Senha });

        var resultado = await _servico.LoginAsync(Login(senha: "senha-errada"), CancellationToken.None);

        Assert.Equal(StatusLogin.CredenciaisInvalidas, resultado.Status);
    }

    [Fact]
    public async Task Login_com_cns_invalido_retorna_cns_invalido()
    {
        var resultado = await _servico.LoginAsync(Login(cns: "123"), CancellationToken.None);

        Assert.Equal(StatusLogin.CnsInvalido, resultado.Status);
    }

    [Fact]
    public async Task Login_com_cnes_nao_vinculado_retorna_cnes_nao_vinculado()
    {
        _profissionais.Adicionar(new Profissional { Id = "p1", Cns = Cns, SenhaHash = Senha });
        DatasusComVinculoAtivo(cnes: "9999999");

        var resultado = await _servico.LoginAsync(Login(), CancellationToken.None);

        Assert.Equal(StatusLogin.CnesNaoVinculado, resultado.Status);
    }

    [Fact]
    public async Task Login_com_datasus_fora_retorna_datasus_indisponivel()
    {
        _profissionais.Adicionar(new Profissional { Id = "p1", Cns = Cns, SenhaHash = Senha });
        _datasus.Falha = new HttpRequestException("falha simulada");

        var resultado = await _servico.LoginAsync(Login(), CancellationToken.None);

        Assert.Equal(StatusLogin.DatasusIndisponivel, resultado.Status);
    }
}
