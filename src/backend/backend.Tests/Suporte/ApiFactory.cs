using ImuniKids.Backend.Repositories;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;

namespace ImuniKids.Backend.Tests.Suporte;

public class ApiFactory : WebApplicationFactory<Program>
{
    public const string Chave = "chave-de-teste-com-mais-de-32-caracteres-0123456789";
    public const string Emissor = "ImuniKids.Testes";
    public const string Publico = "ImuniKids.Testes.Clientes";

    internal CriancaRepositoryFake Criancas { get; } = new();

    internal ResponsavelRepositoryFake Responsaveis { get; } = new();

    internal NotificacaoRepositoryFake Notificacoes { get; } = new();

    // Parte do horario real para que os tokens de teste (emitidos com o relogio real) continuem validos.
    internal RelogioFake Relogio { get; } = new(DateTimeOffset.UtcNow);

    public ApiFactory()
    {
        Environment.SetEnvironmentVariable("Jwt__SecretKey", Chave);
        Environment.SetEnvironmentVariable("Jwt__Issuer", Emissor);
        Environment.SetEnvironmentVariable("Jwt__Audience", Publico);
    }

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        // Os testes nunca devem executar o seed contra um MongoDB externo.
        builder.ConfigureAppConfiguration((_, configuration) =>
        {
            configuration.AddInMemoryCollection(new Dictionary<string, string?>
            {
                ["Seed:TestResponsavel:Enabled"] = "false",
                ["Seed:TestProfissional:Enabled"] = "false",
                ["MongoDb:CriarIndicesNoStartup"] = "false"
            });
        });

        builder.ConfigureTestServices(services =>
        {
            services.RemoveAll<ICriancaRepository>();
            services.AddSingleton<ICriancaRepository>(Criancas);
            services.RemoveAll<IResponsavelRepository>();
            services.AddSingleton<IResponsavelRepository>(Responsaveis);
            services.RemoveAll<INotificacaoRepository>();
            services.AddSingleton<INotificacaoRepository>(Notificacoes);
            services.RemoveAll<TimeProvider>();
            services.AddSingleton<TimeProvider>(Relogio);

            ConfigurarServicos(services);
        });
    }

    /// <summary>Ajustes extras de uma suite especifica (ex.: limite de buscas menor).</summary>
    protected virtual void ConfigurarServicos(IServiceCollection services)
    {
    }
}
