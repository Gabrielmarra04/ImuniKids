using ImuniKids.Backend.Models.Datasus;

namespace ImuniKids.Backend.Clients;

public interface IDatasusCnesClient
{
    Task<IReadOnlyList<ProfissionalCnes>> BuscarProfissionaisPorCnsAsync(string cns, CancellationToken cancellationToken);

    Task<ProfissionalCnesDetalhe?> BuscarDetalheProfissionalAsync(string id, CancellationToken cancellationToken);

    Task<EstabelecimentoCnes?> BuscarEstabelecimentoAsync(string cnes, CancellationToken cancellationToken);
}
