using ImuniKids.Backend.Data;
using ImuniKids.Backend.Models;
using MongoDB.Driver;

namespace ImuniKids.Backend.Repositories;

public class NotificacaoRepository : INotificacaoRepository
{
    private readonly IMongoCollection<Notificacao> _collection;

    public NotificacaoRepository(MongoDbContext context)
    {
        _collection = context.Notificacoes;
    }

    public async Task<List<Notificacao>> ObterPorResponsavelAsync(string responsavelId, bool? somenteNaoLidas)
    {
        var filter = Builders<Notificacao>.Filter.Eq(n => n.ResponsavelId, responsavelId);
        if (somenteNaoLidas == true) filter &= Builders<Notificacao>.Filter.Eq(n => n.Lida, false);

        return await _collection.Find(filter).SortByDescending(n => n.Data).ToListAsync();
    }

    public async Task<int> ObterNaoLidasCountAsync(string responsavelId)
    {
        return (int)await _collection.CountDocumentsAsync(n => n.ResponsavelId == responsavelId && !n.Lida);
    }

    public async Task<bool> MarcarComoLidaAsync(string id, string responsavelId)
    {
        var filter = Builders<Notificacao>.Filter.And(
            Builders<Notificacao>.Filter.Eq(n => n.Id, id),
            Builders<Notificacao>.Filter.Eq(n => n.ResponsavelId, responsavelId)
        );
        var update = Builders<Notificacao>.Update.Set(n => n.Lida, true);
        var result = await _collection.UpdateOneAsync(filter, update);
        return result.ModifiedCount > 0;
    }

    public async Task CriarMuitosAsync(IEnumerable<Notificacao> notificacoes)
    {
        await _collection.InsertManyAsync(notificacoes);
    }
}