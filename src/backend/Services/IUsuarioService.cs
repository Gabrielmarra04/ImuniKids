using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Services;

public interface IUsuarioService
{
    Task<Usuario?> ObterPorEmailAsync(string email, CancellationToken cancellationToken);

    Task<Usuario?> ObterPorCpfAsync(string cpf, CancellationToken cancellationToken);

    Task<Usuario> CriarAsync(
        string nomeCompleto,
        string cpf,
        string parentesco,
        string email,
        string telefone,
        string senha,
        CancellationToken cancellationToken);

    bool VerificarSenha(Usuario usuario, string senha);

    Task<bool> AtualizarSenhaAsync(string usuarioId, string novaSenha, CancellationToken cancellationToken);

    Task<Usuario?> ObterPorIdAsync(string id, CancellationToken cancellationToken);

    /// Atualiza nome, e-mail e telefone do responsavel (RF-117).
    Task<bool> AtualizarPerfilAsync(
        string usuarioId,
        string nomeCompleto,
        string email,
        string telefone,
        CancellationToken cancellationToken);
}
