using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.Models;
using Microsoft.Extensions.Options;
using MongoDB.Bson.Serialization.Conventions;
using MongoDB.Driver;
using MongoDB.Driver.GridFS;

namespace ImuniKids.Backend.Data;

public sealed class MongoDbContext
{
private readonly IMongoDatabase _database;
 private readonly GridFSBucket _arquivos;

    static MongoDbContext()
    {
        var convencoes = new ConventionPack
        {
            new CamelCaseElementNameConvention(),
            new IgnoreExtraElementsConvention(true),
            new IgnoreIfNullConvention(true)
        };

        ConventionRegistry.Register(
            "ImuniKids",
            convencoes,
            tipo => tipo.Namespace?.StartsWith("ImuniKids.Backend.Models") == true);
    }

    public MongoDbContext(IOptions<MongoDbSettings> settings)
    {
        var client = new MongoClient(settings.Value.ConnectionString);
        _database = client.GetDatabase(settings.Value.DatabaseName);

        _arquivos = new GridFSBucket(
            _database,
            new GridFSBucketOptions
            {
                BucketName = "anexos"
            });
    }
    
    public GridFSBucket Arquivos => _arquivos;
    public IMongoCollection<Usuario> Usuarios => _database.GetCollection<Usuario>("usuarios");

    public IMongoCollection<Profissional> Profissionais => _database.GetCollection<Profissional>("profissional");

    public IMongoCollection<Crianca> Criancas => _database.GetCollection<Crianca>("criancas");

    public IMongoCollection<Notificacao> Notificacoes => _database.GetCollection<Notificacao>("notificacoes");

    public IMongoCollection<AlertaCampanha> Campanhas => _database.GetCollection<AlertaCampanha>("campanhas");

    public IMongoCollection<CodigoRecuperacaoSenha> CodigosRecuperacaoSenha =>
        _database.GetCollection<CodigoRecuperacaoSenha>("codigosRecuperacaoSenha");
}