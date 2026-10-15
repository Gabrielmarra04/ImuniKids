using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;

namespace ImuniKids.Backend.Tests.Suporte;

internal sealed class ResponsavelRepositoryFake : IResponsavelRepository
{
    private readonly Dictionary<string, Usuario> _responsaveis = new();

    public ResponsavelRepositoryFake Adicionar(string id, string nomeCompleto)
    {
        _responsaveis[id] = new Usuario
        {
            Id = id,
            NomeCompleto = nomeCompleto,
            TipoUsuario = TiposUsuario.Responsavel
        };

        return this;
    }

    public Task<bool> ExisteAsync(string responsavelId, CancellationToken cancellationToken) =>
        Task.FromResult(_responsaveis.ContainsKey(responsavelId));

    public Task<IReadOnlyList<Usuario>> ObterNomesAsync(IEnumerable<string> ids, CancellationToken cancellationToken)
    {
        IReadOnlyList<Usuario> encontrados = ids
            .Where(_responsaveis.ContainsKey)
            .Select(id => _responsaveis[id])
            .ToList();

        return Task.FromResult(encontrados);
    }
}
