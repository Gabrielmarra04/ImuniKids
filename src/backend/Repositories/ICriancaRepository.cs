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

    /// Atualiza os dados de identificacao da crianca (nome, nascimento, sexo, CPF e alergia).
    /// Devolve false quando a crianca nao existe mais.
    Task<bool> AtualizarAsync(Crianca crianca, CancellationToken cancellationToken);

    Task AdicionarVacinacaoAsync(string criancaId, Vacinacao vacinacao, CancellationToken cancellationToken);

    Task AdicionarCrescimentoAsync(string criancaId, RegistroCrescimento registro, CancellationToken cancellationToken);

    /// Criancas vinculadas ao responsavel, somente com nome, responsaveis e autorizacoes de acesso.
    Task<IReadOnlyList<Crianca>> ListarPorResponsavelAsync(string responsavelId, CancellationToken cancellationToken);

    /// Criancas com ao menos uma solicitacao de acesso do profissional, somente com nome e autorizacoes de acesso.
    Task<IReadOnlyList<Crianca>> ListarComSolicitacaoDoProfissionalAsync(string profissionalId, CancellationToken cancellationToken);

    /// Grava a solicitacao somente se o profissional nao tiver outra pendente ou aprovada dentro do prazo
    /// para a crianca. Verificacao e gravacao sao uma unica operacao atomica no banco.
    Task<bool> AdicionarAutorizacaoAsync(
        string criancaId,
        AutorizacaoAcesso autorizacao,
        DateTime agora,
        CancellationToken cancellationToken);

    /// Grava a resposta somente se o responsavel for vinculado a crianca e a solicitacao ainda estiver
    /// pendente e dentro do prazo, em uma unica operacao atomica: dois responsaveis
    /// respondendo ao mesmo tempo nao sobrescrevem um ao outro.
    Task<bool> ResponderAutorizacaoAsync(
        string criancaId,
        string autorizacaoId,
        string responsavelId,
        string status,
        DateTime dataResposta,
        DateTime? dataExpiracao,
        CancellationToken cancellationToken);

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