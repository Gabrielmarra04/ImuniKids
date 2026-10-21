using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace ImuniKids.Backend.Tests;

public class TestDataSeederTests
{
    private static TestResponsavelSettings Configuracao(bool enabled = true) => new()
    {
        Enabled = enabled,
        NomeCompleto = "Maria Silva",
        Cpf = "22334455628",
        Parentesco = "Mãe",
        Email = "responsavel@imunikids.com",
        Telefone = "11987654321",
        Senha = "Teste123"
    };

    private static (TestDataSeeder Seeder, UsuarioServiceFake Usuarios) Criar(bool enabled = true)
    {
        var usuarios = new UsuarioServiceFake();
        var cadastro = new AuthResponsavelService(usuarios, JwtDeTeste.CriarTokenService(), new CpfValidator());

        // Provider real (com IServiceScopeFactory) resolvendo o cadastro real,
        // que por sua vez usa o IUsuarioService fake.
        var services = new ServiceCollection();
        services.AddSingleton(cadastro);
        var provider = services.BuildServiceProvider();

        var settings = Options.Create(new SeedSettings { TestResponsavel = Configuracao(enabled) });
        var seeder = new TestDataSeeder(
            provider.GetRequiredService<IServiceScopeFactory>(),
            settings,
            NullLogger<TestDataSeeder>.Instance);

        return (seeder, usuarios);
    }

    [Fact]
    public async Task StartAsync_cria_conta_de_teste_quando_nao_existe()
    {
        var (seeder, usuarios) = Criar();

        await seeder.StartAsync(CancellationToken.None);

        var conta = await usuarios.ObterPorEmailAsync("responsavel@imunikids.com", CancellationToken.None);
        Assert.NotNull(conta);
        Assert.Equal("22334455628", conta!.Cpf);
        Assert.Equal(TiposUsuario.Responsavel, conta.TipoUsuario);
    }

    [Fact]
    public async Task StartAsync_e_idempotente_e_nao_duplica_a_conta()
    {
        var (seeder, usuarios) = Criar();

        await seeder.StartAsync(CancellationToken.None);
        await seeder.StartAsync(CancellationToken.None);

        Assert.Equal(1, usuarios.Total);
    }

    [Fact]
    public async Task StartAsync_nao_cria_nada_quando_desabilitado()
    {
        var (seeder, usuarios) = Criar(enabled: false);

        await seeder.StartAsync(CancellationToken.None);

        Assert.Equal(0, usuarios.Total);
    }
}
