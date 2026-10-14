using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Services;

public interface IProfissionalService
{
    Task<Profissional?> ObterPorCnsAsync(string cns, CancellationToken cancellationToken);

    Task<Profissional> CriarAsync(string cns, string senha, CancellationToken cancellationToken);

    bool VerificarSenha(Profissional profissional, string senha);
}
