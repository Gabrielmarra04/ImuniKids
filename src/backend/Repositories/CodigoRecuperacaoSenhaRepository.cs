using ImuniKids.Backend.Data;
using ImuniKids.Backend.Models;
using MongoDB.Driver;

namespace ImuniKids.Backend.Repositories;

public sealed class CodigoRecuperacaoSenhaRepository : ICodigoRecuperacaoSenhaRepository
{
    private readonly MongoDbContext _context;

    public CodigoRecuperacaoSenhaRepository(MongoDbContext context)
    {
        _context = context;
    }

    public async Task<CodigoRecuperacaoSenha?> ObterAsync(string usuarioId, CancellationToken cancellationToken)
    {
        return await _context.CodigosRecuperacaoSenha
            .Find(codigo => codigo.UsuarioId == usuarioId)
            .FirstOrDefaultAsync(cancellationToken);
    }

    public Task SalvarAsync(CodigoRecuperacaoSenha codigo, CancellationToken cancellationToken)
    {
        return _context.CodigosRecuperacaoSenha.ReplaceOneAsync(
            existente => existente.UsuarioId == codigo.UsuarioId,
            codigo,
            new ReplaceOptions { IsUpsert = true },
            cancellationToken);
    }

    public async Task<CodigoRecuperacaoSenha?> RegistrarTentativaAsync(
        string usuarioId,
        DateTime agora,
        int maximoTentativas,
        CancellationToken cancellationToken)
    {
        return await _context.CodigosRecuperacaoSenha.FindOneAndUpdateAsync(
            codigo => codigo.UsuarioId == usuarioId
                && codigo.ExpiraEm > agora
                && codigo.Tentativas < maximoTentativas,
            Builders<CodigoRecuperacaoSenha>.Update.Inc(codigo => codigo.Tentativas, 1),
            new FindOneAndUpdateOptions<CodigoRecuperacaoSenha> { ReturnDocument = ReturnDocument.After },
            cancellationToken);
    }

    public Task RemoverAsync(string usuarioId, CancellationToken cancellationToken)
    {
        return _context.CodigosRecuperacaoSenha.DeleteOneAsync(
            codigo => codigo.UsuarioId == usuarioId,
            cancellationToken);
    }
}
