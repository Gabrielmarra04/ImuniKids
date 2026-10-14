using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;

namespace ImuniKids.Backend.Tests.Suporte;

internal sealed class NotificacaoRepositoryFake : INotificacaoRepository
{
    public List<Notificacao> Criadas { get; } = new();

    /// <summary>Simula o banco de notificacoes fora do ar.</summary>
    public bool Falhar { get; set; }

    public Task CriarMuitosAsync(IEnumerable<Notificacao> notificacoes)
    {
        if (Falhar)
        {
            throw new InvalidOperationException("Banco de notificacoes indisponivel.");
        }

        Criadas.AddRange(notificacoes);
        return Task.CompletedTask;
    }

    public Task<List<Notificacao>> ObterPorResponsavelAsync(string responsavelId, bool? somenteNaoLidas) =>
        Task.FromResult(Criadas
            .Where(n => n.ResponsavelId == responsavelId && (somenteNaoLidas != true || !n.Lida))
            .OrderByDescending(n => n.Data)
            .ToList());

    public Task<int> ObterNaoLidasCountAsync(string responsavelId) =>
        Task.FromResult(Criadas.Count(n => n.ResponsavelId == responsavelId && !n.Lida));

    public Task<bool> MarcarComoLidaAsync(string id, string responsavelId)
    {
        var notificacao = Criadas.FirstOrDefault(n => n.Id == id && n.ResponsavelId == responsavelId);
        if (notificacao is null)
        {
            return Task.FromResult(false);
        }

        notificacao.Lida = true;
        return Task.FromResult(true);
    }
}
