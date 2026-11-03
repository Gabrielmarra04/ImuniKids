using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.DTOs;
using Microsoft.Extensions.Options;

namespace ImuniKids.Backend.Services;

/// <summary>
/// Cria automaticamente a conta de teste do responsável no startup, **somente
/// se ela ainda não existir** e se <c>Seed:TestResponsavel:Enabled</c> for
/// <c>true</c> (ligado por padrão apenas em appsettings.Development.json).
///
/// Garantias:
/// * idempotente — usa o fluxo real de cadastro, que devolve
///   <see cref="StatusCadastroResponsavel.EmailJaCadastrado"/> quando a conta
///   já existe (o seeder apenas registra em log e não duplica);
/// * reutiliza as regras de negócio de <see cref="AuthResponsavelService"/>
///   (validação de CPF, normalização de e-mail/telefone, hash BCrypt da senha);
/// * nunca derruba a API — qualquer falha é registrada em log e o host segue.
/// </summary>
public sealed class TestDataSeeder : IHostedService
{
    private readonly IServiceScopeFactory _scopeFactory;
    private readonly SeedSettings _settings;
    private readonly ILogger<TestDataSeeder> _logger;

    public TestDataSeeder(
        IServiceScopeFactory scopeFactory,
        IOptions<SeedSettings> settings,
        ILogger<TestDataSeeder> logger)
    {
        _scopeFactory = scopeFactory;
        _settings = settings.Value;
        _logger = logger;
    }

    public async Task StartAsync(CancellationToken cancellationToken)
    {
        var responsavel = _settings.TestResponsavel;
        if (!responsavel.Enabled)
        {
            return;
        }

        try
        {
            using var scope = _scopeFactory.CreateScope();
            var cadastro = scope.ServiceProvider.GetRequiredService<AuthResponsavelService>();

            var resultado = await cadastro.CadastrarAsync(
                new CadastroResponsavelRequest
                {
                    NomeCompleto = responsavel.NomeCompleto,
                    Cpf = responsavel.Cpf,
                    Parentesco = responsavel.Parentesco,
                    Email = responsavel.Email,
                    Telefone = responsavel.Telefone,
                    Senha = responsavel.Senha
                },
                cancellationToken);

            switch (resultado.Status)
            {
                case StatusCadastroResponsavel.Ok:
                    _logger.LogInformation(
                        "Conta de teste criada automaticamente: {Email}.",
                        responsavel.Email);
                    break;

                case StatusCadastroResponsavel.EmailJaCadastrado:
                    _logger.LogInformation(
                        "Conta de teste já existe, nada a fazer: {Email}.",
                        responsavel.Email);
                    break;

                case StatusCadastroResponsavel.CpfJaCadastrado:
                    _logger.LogWarning(
                        "Conta de teste não criada: o CPF configurado ({Cpf}) já pertence a outra conta.",
                        responsavel.Cpf);
                    break;

                default:
                    _logger.LogWarning(
                        "Conta de teste não criada ({Status}); revise a seção Seed:TestResponsavel.",
                        resultado.Status);
                    break;
            }
        }
        catch (Exception ex)
        {
            // Seed é um auxílio de desenvolvimento: nunca deve impedir o boot.
            _logger.LogError(ex, "Falha ao criar a conta de teste automaticamente.");
        }

        await SemearCriancaAsync(cancellationToken);
        await SemearProfissionalAsync(cancellationToken);
    }

    /// <summary>
    /// Cria a criança de teste vinculada ao responsável de teste se ainda não
    /// existir criança com o CPF configurado. Usa o fluxo real de cadastro
    /// (<see cref="CriancaService"/>), com as mesmas validações da API.
    /// </summary>
    private async Task SemearCriancaAsync(CancellationToken cancellationToken)
    {
        var crianca = _settings.TestCrianca;
        if (!crianca.Enabled)
        {
            return;
        }

        try
        {
            using var scope = _scopeFactory.CreateScope();
            var usuarios = scope.ServiceProvider.GetRequiredService<IUsuarioService>();
            var cadastro = scope.ServiceProvider.GetRequiredService<CriancaService>();

            var email = _settings.TestResponsavel.Email.Trim().ToLowerInvariant();
            var responsavel = await usuarios.ObterPorEmailAsync(email, cancellationToken);
            if (responsavel?.Id is null)
            {
                _logger.LogWarning(
                    "Criança de teste não criada: o responsável de teste ({Email}) não existe.",
                    email);
                return;
            }

            var resultado = await cadastro.CadastrarAsync(
                new CadastroCriancaRequest
                {
                    NomeCompleto = crianca.NomeCompleto,
                    DataNascimento = crianca.DataNascimento,
                    Sexo = crianca.Sexo,
                    Cpf = crianca.Cpf,
                    Alergia = crianca.Alergia
                },
                responsavel.Id,
                cancellationToken);

            switch (resultado.Status)
            {
                case StatusCadastroCrianca.Ok:
                    _logger.LogInformation(
                        "Criança de teste criada automaticamente: {Id}, vinculada a {Email}.",
                        resultado.Resposta!.Id,
                        email);
                    break;

                case StatusCadastroCrianca.CpfJaCadastrado:
                    _logger.LogInformation("Criança de teste já existe, nada a fazer.");
                    break;

                default:
                    _logger.LogWarning(
                        "Criança de teste não criada ({Status}); revise a seção Seed:TestCrianca.",
                        resultado.Status);
                    break;
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Falha ao criar a criança de teste automaticamente.");
        }
    }

    /// <summary>
    /// Cria a conta do profissional de teste (CNS real do DATASUS) se ela
    /// ainda não existir. O login do profissional sempre revalida CNS/CNES no
    /// DATASUS, então o CNS configurado precisa existir lá.
    /// </summary>
    private async Task SemearProfissionalAsync(CancellationToken cancellationToken)
    {
        var profissional = _settings.TestProfissional;
        if (!profissional.Enabled)
        {
            return;
        }

        try
        {
            using var scope = _scopeFactory.CreateScope();
            var cnsValidator = scope.ServiceProvider.GetRequiredService<CnsValidator>();
            var profissionais = scope.ServiceProvider.GetRequiredService<IProfissionalService>();

            var cns = CnsValidator.Normalizar(profissional.Cns);
            if (!cnsValidator.EhValido(cns))
            {
                _logger.LogWarning(
                    "Profissional de teste não criado: CNS configurado ({Cns}) é inválido.",
                    profissional.Cns);
                return;
            }

            var existente = await profissionais.ObterPorCnsAsync(cns!, cancellationToken);
            if (existente is not null)
            {
                _logger.LogInformation("Profissional de teste já existe, nada a fazer: CNS {Cns}.", cns);
                return;
            }

            await profissionais.CriarAsync(cns!, profissional.Senha, cancellationToken);
            _logger.LogInformation("Profissional de teste criado automaticamente: CNS {Cns}.", cns);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Falha ao criar o profissional de teste automaticamente.");
        }
    }

    public Task StopAsync(CancellationToken cancellationToken) => Task.CompletedTask;
}
