using ImuniKids.Backend.Data;
using ImuniKids.Backend.Models;
using MongoDB.Driver;

namespace ImuniKids.Backend.Repositories;

public sealed class ResponsavelRepository : IResponsavelRepository
{
    private readonly MongoDbContext _context;

    public ResponsavelRepository(MongoDbContext context)
    {
        _context = context;
    }

    public async Task<bool> ExisteAsync(string responsavelId, CancellationToken cancellationToken)
    {
        return await _context.Usuarios
            .Find(usuario => usuario.Id == responsavelId && usuario.TipoUsuario == TiposUsuario.Responsavel)
            .AnyAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<Usuario>> ObterNomesAsync(IEnumerable<string> ids, CancellationToken cancellationToken)
    {
        var filtro = Builders<Usuario>.Filter.And(
            Builders<Usuario>.Filter.In(usuario => usuario.Id, ids),
            Builders<Usuario>.Filter.Eq(usuario => usuario.TipoUsuario, TiposUsuario.Responsavel));

        return await _context.Usuarios
            .Find(filtro)
            .Project<Usuario>(Builders<Usuario>.Projection.Include(usuario => usuario.NomeCompleto))
            .ToListAsync(cancellationToken);
    }
}
