using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Repositories;

public interface IResponsavelRepository
{
    Task<bool> ExisteAsync(string responsavelId, CancellationToken cancellationToken);

    /// Responsaveis com os ids informados, somente com id e nome (sem CPF, contato ou senha).
    Task<IReadOnlyList<Usuario>> ObterNomesAsync(IEnumerable<string> ids, CancellationToken cancellationToken);
}
