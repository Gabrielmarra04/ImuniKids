
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;

namespace ImuniKids.Backend.Tests.Suporte;

internal sealed class MarcoRepositoryFake : ICriancaRepository
{
    private readonly Dictionary<string, Crianca> _criancas = new();

    public MarcoRepositoryFake Adicionar(Crianca crianca)
    {
        _criancas[crianca.Id!] = crianca;
        return this;
    }

    public Task<Crianca?> ObterPorIdAsync(
        string id, CancellationToken cancellationToken) =>
        Task.FromResult(_criancas.GetValueOrDefault(id));

    public Task<Crianca?> ObterPorCpfAsync(
        string cpf, CancellationToken cancellationToken) =>
        Task.FromResult(_criancas.Values.FirstOrDefault(c => c.Cpf == cpf));

    public Task<List<Crianca>> ObterTodasAsync(CancellationToken cancellationToken = default) =>
        Task.FromResult(_criancas.Values.ToList());

    public Task<List<Crianca>> ObterPorResponsavelAsync(string responsavelId, CancellationToken cancellationToken = default) =>
        Task.FromResult(_criancas.Values.Where(c => c.Responsaveis.Contains(responsavelId)).ToList());

    public Task<List<Crianca>> ObterPorIdsAsync(List<string> ids, CancellationToken cancellationToken = default) =>
        Task.FromResult(ids.Select(id => _criancas.GetValueOrDefault(id)).Where(c => c is not null).Select(c => c!).ToList());

    public Task<Crianca> CriarAsync(
        Crianca crianca, CancellationToken cancellationToken)
    {
        crianca.Id ??= Guid.NewGuid().ToString("N")[..24];
        _criancas[crianca.Id] = crianca;
        return Task.FromResult(crianca);
    }

    public Task<bool> AtualizarAsync(Crianca crianca, CancellationToken cancellationToken)
    {
        if (!_criancas.ContainsKey(crianca.Id!))
        {
            return Task.FromResult(false);
        }

        _criancas[crianca.Id!] = crianca;
        return Task.FromResult(true);
    }

    public Task AdicionarCrescimentoAsync(
        string criancaId, RegistroCrescimento registro, CancellationToken cancellationToken) =>
        Task.CompletedTask;

    public Task AdicionarVacinacaoAsync(
        string criancaId, Vacinacao vacinacao, CancellationToken cancellationToken) =>
        Task.CompletedTask;

    public Task AdicionarAnexoAsync(
        string criancaId, Anexo anexo, CancellationToken cancellationToken) =>
        Task.CompletedTask;

    public Task<bool> AtualizarAnexoAsync(
        string criancaId, string anexoId, Anexo anexo, CancellationToken cancellationToken) =>
        Task.FromResult(false);

    public Task<bool> RemoverAnexoAsync(
        string criancaId, string anexoId, CancellationToken cancellationToken) =>
        Task.FromResult(false);

    public Task AdicionarMarcoDesenvolvimentoAsync(
        string criancaId, MarcoDesenvolvimento marco, CancellationToken cancellationToken)
    {
        if (_criancas.TryGetValue(criancaId, out var crianca))
            crianca.MarcosDesenvolvimento.Add(marco);

        return Task.CompletedTask;
    }

    public Task<bool> AtualizarMarcoDesenvolvimentoAsync(
        string criancaId, string marcoId, MarcoDesenvolvimento marco, CancellationToken cancellationToken)
    {
        if (!_criancas.TryGetValue(criancaId, out var crianca))
            return Task.FromResult(false);

        var existente = crianca.MarcosDesenvolvimento.FirstOrDefault(m => m.Id == marcoId);
        if (existente is null)
            return Task.FromResult(false);

        existente.FaixaEtaria = marco.FaixaEtaria;
        existente.DataAvaliacao = marco.DataAvaliacao;
        existente.Marcos = marco.Marcos;
        existente.Observacoes = marco.Observacoes;

        return Task.FromResult(true);
    }

    public Task<bool> RemoverMarcoDesenvolvimentoAsync(
        string criancaId, string marcoId, CancellationToken cancellationToken)
    {
        if (!_criancas.TryGetValue(criancaId, out var crianca))
            return Task.FromResult(false);

        var marco = crianca.MarcosDesenvolvimento.FirstOrDefault(m => m.Id == marcoId);
        return Task.FromResult(marco is not null && crianca.MarcosDesenvolvimento.Remove(marco));
    }

    // Autorizacao de acesso (RF-111): nao usada pelos testes de marcos.
    public Task<IReadOnlyList<Crianca>> ListarPorResponsavelAsync(string responsavelId, CancellationToken cancellationToken) =>
        Task.FromResult<IReadOnlyList<Crianca>>(_criancas.Values.Where(c => c.Responsaveis.Contains(responsavelId)).ToList());

    public Task<IReadOnlyList<Crianca>> ListarComSolicitacaoDoProfissionalAsync(string profissionalId, CancellationToken cancellationToken) =>
        Task.FromResult<IReadOnlyList<Crianca>>(_criancas.Values.Where(c => c.AutorizacoesAcesso.Any(a => a.ProfissionalId == profissionalId)).ToList());

    public Task<bool> AdicionarAutorizacaoAsync(string criancaId, AutorizacaoAcesso autorizacao, DateTime agora, CancellationToken cancellationToken) =>
        Task.FromResult(false);

    public Task<bool> ResponderAutorizacaoAsync(string criancaId, string autorizacaoId, string responsavelId, string status, DateTime dataResposta, DateTime? dataExpiracao, CancellationToken cancellationToken) =>
        Task.FromResult(false);
}
