using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using MongoDB.Bson;

namespace ImuniKids.Backend.Tests.Suporte;

internal sealed class CriancaRepositoryFake : ICriancaRepository
{
    private readonly Dictionary<string, Crianca> _criancas = new();
    private readonly object _trava = new();

    public int Consultas { get; private set; }

    /// <summary>Executa logo antes de uma gravacao condicional, para simular outra requisicao chegando antes.</summary>
    public Action? AntesDaGravacao { get; set; }

    public CriancaRepositoryFake Adicionar(Crianca crianca)
    {
        _criancas[crianca.Id!] = crianca;
        return this;
    }

    public Crianca Obter(string id) => _criancas[id];

    public Task<Crianca?> ObterPorIdAsync(string id, CancellationToken cancellationToken)
    {
        Consultas++;
        return Task.FromResult(_criancas.GetValueOrDefault(id));
    }

    public Task<Crianca?> ObterPorCpfAsync(string cpf, CancellationToken cancellationToken)
    {
        Consultas++;
        return Task.FromResult(_criancas.Values.FirstOrDefault(crianca => crianca.Cpf == cpf));
    }

    public Task<List<Crianca>> ObterTodasAsync(CancellationToken cancellationToken = default) =>
        Task.FromResult(_criancas.Values.ToList());

    public Task<List<Crianca>> ObterPorResponsavelAsync(string responsavelId, CancellationToken cancellationToken = default) =>
        Task.FromResult(_criancas.Values.Where(c => c.Responsaveis.Contains(responsavelId)).ToList());

    public Task<List<Crianca>> ObterPorIdsAsync(List<string> ids, CancellationToken cancellationToken = default) =>
        Task.FromResult(ids.Select(id => _criancas.GetValueOrDefault(id))
            .Where(c => c is not null)
            .Select(c => c!)
            .ToList());

    public Task AdicionarMarcoDesenvolvimentoAsync(string criancaId, MarcoDesenvolvimento marco, CancellationToken cancellationToken) =>
        Task.CompletedTask;

    public Task<bool> AtualizarMarcoDesenvolvimentoAsync(string criancaId, string marcoId, MarcoDesenvolvimento marco, CancellationToken cancellationToken) =>
        Task.FromResult(false);

    public Task<bool> RemoverMarcoDesenvolvimentoAsync(string criancaId, string marcoId, CancellationToken cancellationToken) =>
        Task.FromResult(false);

    public Task AdicionarAnexoAsync(string criancaId, Anexo anexo, CancellationToken cancellationToken) =>
        Task.CompletedTask;

    public Task<bool> AtualizarAnexoAsync(string criancaId, string anexoId, Anexo anexo, CancellationToken cancellationToken) =>
        Task.FromResult(false);

    public Task<bool> RemoverAnexoAsync(string criancaId, string anexoId, CancellationToken cancellationToken) =>
        Task.FromResult(false);

    public Task<Crianca> CriarAsync(Crianca crianca, CancellationToken cancellationToken)
    {
        crianca.Id ??= ObjectId.GenerateNewId().ToString();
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

    public Task AdicionarCrescimentoAsync(string criancaId, RegistroCrescimento registro, CancellationToken cancellationToken)
    {
        _criancas.GetValueOrDefault(criancaId)?.Crescimento.Add(registro);
        return Task.CompletedTask;
    }

    public Task AdicionarVacinacaoAsync(string criancaId, Vacinacao vacinacao, CancellationToken cancellationToken)
    {
        _criancas.GetValueOrDefault(criancaId)?.Vacinacoes.Add(vacinacao);
        return Task.CompletedTask;
    }

    public Task<IReadOnlyList<Crianca>> ListarPorResponsavelAsync(string responsavelId, CancellationToken cancellationToken)
    {
        IReadOnlyList<Crianca> criancas = _criancas.Values
            .Where(crianca => crianca.Responsaveis.Contains(responsavelId))
            .ToList();

        return Task.FromResult(criancas);
    }

    public Task<IReadOnlyList<Crianca>> ListarComSolicitacaoDoProfissionalAsync(
        string profissionalId,
        CancellationToken cancellationToken)
    {
        IReadOnlyList<Crianca> criancas = _criancas.Values
            .Where(crianca => crianca.AutorizacoesAcesso.Any(a => a.ProfissionalId == profissionalId))
            .ToList();

        return Task.FromResult(criancas);
    }

    public Task<bool> AdicionarAutorizacaoAsync(
        string criancaId,
        AutorizacaoAcesso autorizacao,
        DateTime agora,
        CancellationToken cancellationToken)
    {
        lock (_trava)
        {
            AntesDaGravacao?.Invoke();

            var crianca = _criancas.GetValueOrDefault(criancaId);
            var temEmAberto = crianca?.AutorizacoesAcesso.Any(a =>
                a.ProfissionalId == autorizacao.ProfissionalId && a.EstaEmAbertoEm(agora)) ?? true;

            if (crianca is null || temEmAberto)
            {
                return Task.FromResult(false);
            }

            crianca.AutorizacoesAcesso.Add(autorizacao);
            return Task.FromResult(true);
        }
    }

    public Task<bool> ResponderAutorizacaoAsync(
        string criancaId,
        string autorizacaoId,
        string responsavelId,
        string status,
        DateTime dataResposta,
        DateTime? dataExpiracao,
        CancellationToken cancellationToken)
    {
        lock (_trava)
        {
            AntesDaGravacao?.Invoke();

            var crianca = _criancas.GetValueOrDefault(criancaId);
            var autorizacao = crianca?.AutorizacoesAcesso.FirstOrDefault(a => a.Id == autorizacaoId);
            var aguardandoResposta = crianca is not null
                && autorizacao is not null
                && crianca.Responsaveis.Contains(responsavelId)
                && autorizacao.Status == StatusAutorizacao.Pendente
                && autorizacao.PrazoResposta > dataResposta;

            if (!aguardandoResposta)
            {
                return Task.FromResult(false);
            }

            autorizacao!.Status = status;
            autorizacao.DataResposta = dataResposta;
            autorizacao.DataExpiracao = dataExpiracao;
            return Task.FromResult(true);
        }
    }
}
