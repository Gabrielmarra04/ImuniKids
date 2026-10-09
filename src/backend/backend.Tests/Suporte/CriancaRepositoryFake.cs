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

    public Task AdicionarVacinacaoAsync(string criancaId, Vacinacao vacinacao, CancellationToken cancellationToken) 
    {
        if (_criancas.TryGetValue(criancaId, out var crianca))
        {
            crianca.Vacinacoes.Add(vacinacao);
        }

        return Task.CompletedTask;
    }

    // Demais membros de ICriancaRepository ainda não usados pelos testes; implementar quando algum teste precisar.

    public Task<Crianca?> ObterPorCpfAsync(string cpf, CancellationToken cancellationToken) =>
        Task.FromResult(_criancas.Values.FirstOrDefault(crianca => crianca.Cpf == cpf));

    public Task<Crianca> CriarAsync(Crianca crianca, CancellationToken cancellationToken)
    {
        crianca.Id ??= Guid.NewGuid().ToString("N")[..24];
        _criancas[crianca.Id] = crianca;

        return Task.FromResult(crianca);
    }

    public Task AdicionarMarcoDesenvolvimentoAsync(string criancaId, MarcoDesenvolvimento marco, CancellationToken cancellationToken) =>
        throw new NotImplementedException();

    public Task<bool> AtualizarMarcoDesenvolvimentoAsync(string criancaId, string marcoId, MarcoDesenvolvimento marco, CancellationToken cancellationToken) =>
        throw new NotImplementedException();

    public Task<bool> RemoverMarcoDesenvolvimentoAsync(string criancaId, string marcoId, CancellationToken cancellationToken) =>
        throw new NotImplementedException();

    public Task AdicionarAnexoAsync(string criancaId, Anexo anexo, CancellationToken cancellationToken) =>
        throw new NotImplementedException();

    public Task<bool> AtualizarAnexoAsync(string criancaId, string anexoId, Anexo anexo, CancellationToken cancellationToken) =>
        throw new NotImplementedException();

    public Task<bool> RemoverAnexoAsync(string criancaId, string anexoId, CancellationToken cancellationToken) =>
        throw new NotImplementedException();
}