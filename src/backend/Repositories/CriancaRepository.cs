using ImuniKids.Backend.Data;
using ImuniKids.Backend.Models;
using MongoDB.Driver;

namespace ImuniKids.Backend.Repositories;

public sealed class CriancaRepository : ICriancaRepository
{
    private readonly MongoDbContext _context;

    public CriancaRepository(MongoDbContext context)
    {
        _context = context;
    }

    public async Task<Crianca?> ObterPorIdAsync(string id, CancellationToken cancellationToken)
    {
        return await _context.Criancas
            .Find(crianca => crianca.Id == id)
            .FirstOrDefaultAsync(cancellationToken);
    }

    public async Task<Crianca?> ObterPorCpfAsync(string cpf, CancellationToken cancellationToken)
    {
        return await _context.Criancas
            .Find(crianca => crianca.Cpf == cpf)
            .FirstOrDefaultAsync(cancellationToken);
    }

    public async Task<Crianca> CriarAsync(Crianca crianca, CancellationToken cancellationToken)
    {
        await _context.Criancas.InsertOneAsync(crianca, cancellationToken: cancellationToken);

        return crianca;
    }

    public async Task AdicionarVacinacaoAsync(string criancaId, Vacinacao vacinacao, CancellationToken cancellationToken)
    {
    var filter = Builders<Crianca>.Filter.Eq(c => c.Id, criancaId);
    var update = Builders<Crianca>.Update.Push(c => c.Vacinacoes, vacinacao);

    await _context.Criancas.UpdateOneAsync(filter, update, cancellationToken: cancellationToken);
    }
}
