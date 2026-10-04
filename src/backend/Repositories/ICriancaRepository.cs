using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Repositories;

public interface ICriancaRepository
{
    Task<Crianca?> ObterPorIdAsync(string id, CancellationToken cancellationToken);

    Task<Crianca?> ObterPorCpfAsync(string cpf, CancellationToken cancellationToken);

    Task<Crianca> CriarAsync(Crianca crianca, CancellationToken cancellationToken);

    Task AdicionarVacinacaoAsync(string criancaId, Vacinacao vacinacao, CancellationToken cancellationToken);
}
