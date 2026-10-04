using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;

namespace ImuniKids.Backend.Tests.Suporte;

internal sealed class CriancaRepositoryFake : ICriancaRepository
{
    private readonly Dictionary<string, Crianca> _criancas = new();

    public int Consultas { get; private set; }

    public CriancaRepositoryFake Adicionar(Crianca crianca)
    {
        _criancas[crianca.Id!] = crianca;
        return this;
    }

    public Task<Crianca?> ObterPorIdAsync(string id, CancellationToken cancellationToken)
    {
        Consultas++;
        return Task.FromResult(_criancas.GetValueOrDefault(id));
    }
}
