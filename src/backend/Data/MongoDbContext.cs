using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.Models;
using Microsoft.Extensions.Options;
using MongoDB.Driver;

namespace ImuniKids.Backend.Data;

public sealed class MongoDbContext
{
    private readonly IMongoDatabase _database;

    public MongoDbContext(IOptions<MongoDbSettings> settings)
    {
        var client = new MongoClient(settings.Value.ConnectionString);
        _database = client.GetDatabase(settings.Value.DatabaseName);
    }

    public IMongoCollection<Usuario> Usuarios => _database.GetCollection<Usuario>("usuarios");

    public IMongoCollection<Profissional> Profissionais => _database.GetCollection<Profissional>("profissional");

    public IMongoCollection<Crianca> Criancas => _database.GetCollection<Crianca>("criancas");
}