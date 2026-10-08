using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;

namespace ImuniKids.Backend.Tests.Suporte;

internal sealed class NotificacaoRepositoryFake : INotificacaoRepository
{
    public List<Notificacao> Criadas { get; } = new();

    /// <summary>Simula o banco de notificacoes fora do ar.</summary>
    public bool Falhar { get; set; }

    public Task CriarAsync(IReadOnlyCollection<Notificacao> notificacoes, CancellationToken cancellationToken)
    {
        if (Falhar)
        {
            throw new InvalidOperationException("Banco de notificacoes indisponivel.");
        }

        Criadas.AddRange(notificacoes);
        return Task.CompletedTask;
    }
}
