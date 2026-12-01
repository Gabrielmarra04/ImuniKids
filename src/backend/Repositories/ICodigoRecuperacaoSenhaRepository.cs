using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Repositories;

public interface ICodigoRecuperacaoSenhaRepository
{
    Task<CodigoRecuperacaoSenha?> ObterAsync(string usuarioId, CancellationToken cancellationToken);

    Task SalvarAsync(CodigoRecuperacaoSenha codigo, CancellationToken cancellationToken);

    Task<CodigoRecuperacaoSenha?> RegistrarTentativaAsync(
        string usuarioId,
        DateTime agora,
        int maximoTentativas,
        CancellationToken cancellationToken);

    Task RemoverAsync(string usuarioId, CancellationToken cancellationToken);
}
