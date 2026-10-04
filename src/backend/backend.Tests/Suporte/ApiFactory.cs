using ImuniKids.Backend.Repositories;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;

namespace ImuniKids.Backend.Tests.Suporte;

public sealed class ApiFactory : WebApplicationFactory<Program>
{
    public const string Chave = "chave-de-teste-com-mais-de-32-caracteres-0123456789";
    public const string Emissor = "ImuniKids.Testes";
    public const string Publico = "ImuniKids.Testes.Clientes";

    internal CriancaRepositoryFake Criancas { get; } = new();

    public ApiFactory()
    {
        Environment.SetEnvironmentVariable("Jwt__SecretKey", Chave);
        Environment.SetEnvironmentVariable("Jwt__Issuer", Emissor);
        Environment.SetEnvironmentVariable("Jwt__Audience", Publico);
    }

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.ConfigureTestServices(services =>
        {
            services.RemoveAll<ICriancaRepository>();
            services.AddSingleton<ICriancaRepository>(Criancas);
        });
    }
}
