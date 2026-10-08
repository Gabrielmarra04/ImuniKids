using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Repositories;

public interface INotificacaoRepository
{
    Task CriarAsync(IReadOnlyCollection<Notificacao> notificacoes, CancellationToken cancellationToken);
}
