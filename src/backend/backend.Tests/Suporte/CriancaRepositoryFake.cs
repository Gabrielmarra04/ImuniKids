using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using MongoDB.Bson;

namespace ImuniKids.Backend.Tests.Suporte;

/// <summary>
/// Repositorio em memoria. As gravacoes condicionais seguem as mesmas condicoes dos filtros do
/// CriancaRepository (conferidos em MapeamentoMongoTests), sob uma trava que imita a atomicidade do banco.
/// </summary>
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

    public Task<Crianca> CriarAsync(Crianca crianca, CancellationToken cancellationToken)
    {
        crianca.Id ??= ObjectId.GenerateNewId().ToString();
        _criancas[crianca.Id] = crianca;
        return Task.FromResult(crianca);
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
