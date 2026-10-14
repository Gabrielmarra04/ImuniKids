using ImuniKids.Backend.Clients;
using ImuniKids.Backend.Models.Datasus;

namespace ImuniKids.Backend.Tests.Suporte;

internal sealed class DatasusCnesClientFake : IDatasusCnesClient
{
    public IReadOnlyList<ProfissionalCnes> Profissionais { get; set; } = Array.Empty<ProfissionalCnes>();

    public ProfissionalCnesDetalhe? Detalhe { get; set; }

    public EstabelecimentoCnes? Estabelecimento { get; set; }

    public Exception? Falha { get; set; }

    public bool ConsultouProfissionais { get; private set; }

    public Task<IReadOnlyList<ProfissionalCnes>> BuscarProfissionaisPorCnsAsync(string cns, CancellationToken cancellationToken)
    {
        ConsultouProfissionais = true;

        return Falha is not null
            ? Task.FromException<IReadOnlyList<ProfissionalCnes>>(Falha)
            : Task.FromResult(Profissionais);
    }

    public Task<ProfissionalCnesDetalhe?> BuscarDetalheProfissionalAsync(string id, CancellationToken cancellationToken) =>
        Falha is not null
            ? Task.FromException<ProfissionalCnesDetalhe?>(Falha)
            : Task.FromResult(Detalhe);

    public Task<EstabelecimentoCnes?> BuscarEstabelecimentoAsync(string cnes, CancellationToken cancellationToken) =>
        Task.FromResult(Estabelecimento);
}
