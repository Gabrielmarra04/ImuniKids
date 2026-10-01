using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Repositories;

public interface ICriancaRepository
{
    Task<Crianca?> ObterPorIdAsync(string id, CancellationToken cancellationToken);
}
