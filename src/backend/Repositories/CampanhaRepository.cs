using ImuniKids.Backend.Data;
using ImuniKids.Backend.Models;
using MongoDB.Bson;
using MongoDB.Driver;

namespace ImuniKids.Backend.Repositories;

public class CampanhaRepository : ICampanhaRepository
{
    private readonly IMongoCollection<AlertaCampanha> _collection;

    public CampanhaRepository(MongoDbContext context)
    {
        _collection = context.Campanhas;
    }

    public async Task CriarAsync(AlertaCampanha alerta)
    {
        await _collection.InsertOneAsync(alerta);
    }

    public async Task AtualizarStatusAsync(string id, TipoStatusAlerta status)
    {
        var filter = Builders<AlertaCampanha>.Filter.Eq(a => a.Id, id);
        var update = Builders<AlertaCampanha>.Update.Set(a => a.Status, status);
        await _collection.UpdateOneAsync(filter, update);
    }
}
