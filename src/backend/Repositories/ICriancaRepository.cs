using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Repositories;

public interface ICriancaRepository
{
    Task<Crianca?> ObterPorIdAsync(string id, CancellationToken cancellationToken);

    Task<Crianca?> ObterPorCpfAsync(string cpf, CancellationToken cancellationToken);

    Task<List<Crianca>> ObterPorResponsavelAsync(string responsavelId, CancellationToken cancellationToken = default);

    Task<List<Crianca>> ObterTodasAsync(CancellationToken cancellationToken = default);

    Task<List<Crianca>> ObterPorIdsAsync(List<string> ids, CancellationToken cancellationToken = default);

    Task<Crianca> CriarAsync(Crianca crianca, CancellationToken cancellationToken);

    Task AdicionarVacinacaoAsync(string criancaId, Vacinacao vacinacao, CancellationToken cancellationToken);

    Task AdicionarMarcoDesenvolvimentoAsync(
    string criancaId,
    MarcoDesenvolvimento marco,
    CancellationToken cancellationToken);

    Task<bool> AtualizarMarcoDesenvolvimentoAsync(
        string criancaId,
        string marcoId,
        MarcoDesenvolvimento marco,
        CancellationToken cancellationToken);

    Task<bool> RemoverMarcoDesenvolvimentoAsync(
        string criancaId,
        string marcoId,
        CancellationToken cancellationToken);

    Task AdicionarAnexoAsync(
    string criancaId,
    Anexo anexo,
    CancellationToken cancellationToken);

    Task<bool> AtualizarAnexoAsync(
        string criancaId,
        string anexoId,
        Anexo anexo,
        CancellationToken cancellationToken);

    Task<bool> RemoverAnexoAsync(
        string criancaId,
        string anexoId,
        CancellationToken cancellationToken);
}