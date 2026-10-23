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
    private static SeedSettings Configuracao(bool responsavelEnabled = true, bool profissionalEnabled = false) => new()
    {
        TestResponsavel = new TestResponsavelSettings
        {
            Enabled = responsavelEnabled,
            NomeCompleto = "Maria Silva",
            Cpf = "22334455628",
            Parentesco = "Mãe",
            Email = "responsavel@imunikids.com",
            Telefone = "11987654321",
            Senha = "Teste123"
        },
        TestProfissional = new TestProfissionalSettings
        {
            Enabled = profissionalEnabled,
            Cns = "700406463990141",
            Senha = "Teste123"
        }
    };

    private static (TestDataSeeder Seeder, UsuarioServiceFake Usuarios, ProfissionalServiceFake Profissionais) Criar(
        bool responsavelEnabled = true,
        bool profissionalEnabled = false)
    {
        var usuarios = new UsuarioServiceFake();
        var profissionais = new ProfissionalServiceFake();
        var cadastro = new AuthResponsavelService(usuarios, JwtDeTeste.CriarTokenService(), new CpfValidator());

        // Provider real (com IServiceScopeFactory) resolvendo os serviços reais,
        // que por sua vez usam os fakes de persistência.
        var services = new ServiceCollection();
        services.AddSingleton(cadastro);
        services.AddSingleton<IProfissionalService>(profissionais);
        services.AddSingleton(new CnsValidator());
        var provider = services.BuildServiceProvider();

        var settings = Options.Create(Configuracao(responsavelEnabled, profissionalEnabled));
        var seeder = new TestDataSeeder(
            provider.GetRequiredService<IServiceScopeFactory>(),
            settings,
            NullLogger<TestDataSeeder>.Instance);

        return (seeder, usuarios, profissionais);
    }

    [Fact]
    public async Task StartAsync_cria_conta_de_teste_quando_nao_existe()
    {
        var (seeder, usuarios, _) = Criar();

        await seeder.StartAsync(CancellationToken.None);

        var conta = await usuarios.ObterPorEmailAsync("responsavel@imunikids.com", CancellationToken.None);
        Assert.NotNull(conta);
        Assert.Equal("22334455628", conta!.Cpf);
        Assert.Equal(TiposUsuario.Responsavel, conta.TipoUsuario);
    }

    [Fact]
    public async Task StartAsync_e_idempotente_e_nao_duplica_a_conta()
    {
        var (seeder, usuarios, _) = Criar();

        await seeder.StartAsync(CancellationToken.None);
        await seeder.StartAsync(CancellationToken.None);

        Assert.Equal(1, usuarios.Total);
    }

    [Fact]
    public async Task StartAsync_nao_cria_nada_quando_desabilitado()
    {
        var (seeder, usuarios, profissionais) = Criar(responsavelEnabled: false, profissionalEnabled: false);

        await seeder.StartAsync(CancellationToken.None);

        Assert.Equal(0, usuarios.Total);
        Assert.Equal(0, profissionais.Total);
    }

    [Fact]
    public async Task StartAsync_cria_profissional_de_teste_quando_nao_existe()
    {
        var (seeder, _, profissionais) = Criar(profissionalEnabled: true);

        await seeder.StartAsync(CancellationToken.None);

        var conta = await profissionais.ObterPorCnsAsync("700406463990141", CancellationToken.None);
        Assert.NotNull(conta);
        Assert.Equal("700406463990141", conta!.Cns);
    }

    [Fact]
    public async Task StartAsync_e_idempotente_e_nao_duplica_o_profissional()
    {
        var (seeder, _, profissionais) = Criar(profissionalEnabled: true);

        await seeder.StartAsync(CancellationToken.None);
        await seeder.StartAsync(CancellationToken.None);

        Assert.Equal(1, profissionais.Total);
    }

    [Fact]
    public async Task StartAsync_nao_cria_profissional_com_cns_invalido()
    {
        var (seeder, _, profissionais) = Criar(profissionalEnabled: false);
        var settings = Options.Create(new SeedSettings
        {
            TestResponsavel = new TestResponsavelSettings { Enabled = false },
            TestProfissional = new TestProfissionalSettings { Enabled = true, Cns = "123", Senha = "Teste123" }
        });

        // Recria o seeder com o CNS inválido, mantendo os mesmos fakes.
        var services = new ServiceCollection();
        services.AddSingleton<IProfissionalService>(profissionais);
        services.AddSingleton(new CnsValidator());
        var provider = services.BuildServiceProvider();
        var invalido = new TestDataSeeder(
            provider.GetRequiredService<IServiceScopeFactory>(),
            settings,
            NullLogger<TestDataSeeder>.Instance);

        await invalido.StartAsync(CancellationToken.None);

        Assert.Equal(0, profissionais.Total);
    }
}
