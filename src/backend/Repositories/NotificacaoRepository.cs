using ImuniKids.Backend.Data;
using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Repositories;

public sealed class NotificacaoRepository : INotificacaoRepository
{
    private readonly MongoDbContext _context;

    public NotificacaoRepository(MongoDbContext context)
    {
        _context = context;
    }

    public async Task CriarAsync(IReadOnlyCollection<Notificacao> notificacoes, CancellationToken cancellationToken)
    {
        if (notificacoes.Count == 0)
        {
            return;
        }

        await _context.Notificacoes.InsertManyAsync(notificacoes, cancellationToken: cancellationToken);
    }
}
