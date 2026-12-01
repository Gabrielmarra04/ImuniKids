using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;

namespace ImuniKids.Backend.Tests.Suporte;

/// Mesmas regras do repositorio MongoDB: um codigo por responsavel e tentativa consumida so se o codigo valer.
internal sealed class CodigoRecuperacaoSenhaRepositoryFake : ICodigoRecuperacaoSenhaRepository
{
    private readonly Dictionary<string, CodigoRecuperacaoSenha> _codigos = new();

    internal int Total => _codigos.Count;

    public Task<CodigoRecuperacaoSenha?> ObterAsync(string usuarioId, CancellationToken cancellationToken) =>
        Task.FromResult(_codigos.GetValueOrDefault(usuarioId));

    public Task SalvarAsync(CodigoRecuperacaoSenha codigo, CancellationToken cancellationToken)
    {
        _codigos[codigo.UsuarioId] = codigo;
        return Task.CompletedTask;
    }

    public Task<CodigoRecuperacaoSenha?> RegistrarTentativaAsync(
        string usuarioId,
        DateTime agora,
        int maximoTentativas,
        CancellationToken cancellationToken)
    {
        if (!_codigos.TryGetValue(usuarioId, out var codigo)
            || codigo.ExpiraEm <= agora
            || codigo.Tentativas >= maximoTentativas)
        {
            return Task.FromResult<CodigoRecuperacaoSenha?>(null);
        }

        codigo.Tentativas++;
        return Task.FromResult<CodigoRecuperacaoSenha?>(codigo);
    }

    public Task RemoverAsync(string usuarioId, CancellationToken cancellationToken)
    {
        _codigos.Remove(usuarioId);
        return Task.CompletedTask;
    }
}
