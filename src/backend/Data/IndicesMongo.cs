using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.Models;
using Microsoft.Extensions.Options;
using MongoDB.Driver;

namespace ImuniKids.Backend.Data;

/// Indices que garantem regras de unicidade direto no MongoDB.
public static class IndicesMongo
{
    /// Nome do indice unico de e-mail dos responsaveis (um e-mail por login).
    public const string EmailResponsavelUnico = "ux_usuarios_email_responsavel";

    public static CreateIndexModel<Usuario> EmailResponsavel() => new(
        Builders<Usuario>.IndexKeys.Ascending(usuario => usuario.Email),
        new CreateIndexOptions<Usuario>
        {
            Name = EmailResponsavelUnico,
            Unique = true,
            PartialFilterExpression = Builders<Usuario>.Filter.Eq(
                usuario => usuario.TipoUsuario,
                TiposUsuario.Responsavel)
        });

    public const string CodigoRecuperacaoExpira = "ttl_codigos_recuperacao_senha_expira_em";

    public static CreateIndexModel<CodigoRecuperacaoSenha> CodigoRecuperacaoSenhaExpira() => new(
        Builders<CodigoRecuperacaoSenha>.IndexKeys.Ascending(codigo => codigo.ExpiraEm),
        new CreateIndexOptions
        {
            Name = CodigoRecuperacaoExpira,
            ExpireAfter = TimeSpan.Zero
        });

    /// Verdadeiro quando a escrita foi barrada pelo indice unico de e-mail.
    public static bool ViolouEmailUnico(MongoWriteException ex) =>
        ex.WriteError?.Category == ServerErrorCategory.DuplicateKey
        && ex.WriteError.Message.Contains(EmailResponsavelUnico, StringComparison.Ordinal);
}

public sealed class IndicesMongoInicializador : IHostedService
{
    private readonly MongoDbContext _context;
    private readonly MongoDbSettings _settings;
    private readonly ILogger<IndicesMongoInicializador> _logger;

    public IndicesMongoInicializador(
        MongoDbContext context,
        IOptions<MongoDbSettings> settings,
        ILogger<IndicesMongoInicializador> logger)
    {
        _context = context;
        _settings = settings.Value;
        _logger = logger;
    }

    public async Task StartAsync(CancellationToken cancellationToken)
    {
        if (!_settings.CriarIndicesNoStartup)
        {
            return;
        }

        try
        {
            await _context.Usuarios.Indexes.CreateOneAsync(
                IndicesMongo.EmailResponsavel(),
                cancellationToken: cancellationToken);

            _logger.LogInformation("Indice {Indice} garantido em usuarios.", IndicesMongo.EmailResponsavelUnico);
        }
        catch (MongoCommandException ex) when (ex.Code == 11000)
        {
            var duplicados = await EmailsDuplicadosAsync(cancellationToken);
            _logger.LogError(
                "Indice {Indice} nao criado: existem e-mails de responsavel repetidos ({Emails}). "
                + "Corrija as contas duplicadas e reinicie a API.",
                IndicesMongo.EmailResponsavelUnico,
                string.Join(", ", duplicados));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Falha ao criar o indice {Indice}.", IndicesMongo.EmailResponsavelUnico);
        }

        try
        {
            await _context.CodigosRecuperacaoSenha.Indexes.CreateOneAsync(
                IndicesMongo.CodigoRecuperacaoSenhaExpira(),
                cancellationToken: cancellationToken);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Falha ao criar o indice {Indice}.", IndicesMongo.CodigoRecuperacaoExpira);
        }
    }

    private async Task<IReadOnlyList<string>> EmailsDuplicadosAsync(CancellationToken cancellationToken)
    {
        try
        {
            var grupos = await _context.Usuarios
                .Aggregate()
                .Match(usuario => usuario.TipoUsuario == TiposUsuario.Responsavel)
                .Group(usuario => usuario.Email, grupo => new { Email = grupo.Key, Total = grupo.Count() })
                .Match(grupo => grupo.Total > 1)
                .ToListAsync(cancellationToken);

            return grupos.Select(grupo => grupo.Email).ToList();
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "Nao foi possivel listar os e-mails duplicados.");
            return Array.Empty<string>();
        }
    }

    public Task StopAsync(CancellationToken cancellationToken) => Task.CompletedTask;
}
