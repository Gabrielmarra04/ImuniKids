using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Repositories;

public interface INotificacaoRepository
{
    Task<List<Notificacao>> ObterPorResponsavelAsync(string responsavelId, bool? somenteNaoLidas);
    Task<int> ObterNaoLidasCountAsync(string responsavelId);
    Task<bool> MarcarComoLidaAsync(string id, string responsavelId);
    Task CriarMuitosAsync(IEnumerable<Notificacao> notificacoes);
}