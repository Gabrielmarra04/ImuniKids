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

    public async Task<List<Crianca>> ObterPorResponsavelAsync(string responsavelId, CancellationToken cancellationToken = default)
    {
        return await _context.Criancas
            .Find(crianca => crianca.Responsaveis.Contains(responsavelId))
            .ToListAsync(cancellationToken);
    }

    public async Task<List<Crianca>> ObterTodasAsync(CancellationToken cancellationToken = default)
    {
        return await _context.Criancas
            .Find(_ => true)
            .ToListAsync(cancellationToken);
    }

    public async Task<List<Crianca>> ObterPorIdsAsync(List<string> ids, CancellationToken cancellationToken = default)
    {
        if (ids.Count == 0) return [];

        var filter = Builders<Crianca>.Filter.In(c => c.Id, ids);
        return await _context.Criancas
            .Find(filter)
            .ToListAsync(cancellationToken);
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

    public async Task AdicionarMarcoDesenvolvimentoAsync(
        string criancaId,
        MarcoDesenvolvimento marco,
        CancellationToken cancellationToken)
    {
        var filter = Builders<Crianca>.Filter.Eq(c => c.Id, criancaId);

        var update = Builders<Crianca>.Update
            .Push(c => c.MarcosDesenvolvimento, marco);

        await _context.Criancas.UpdateOneAsync(
            filter,
            update,
            cancellationToken: cancellationToken);
    }

    public async Task<bool> AtualizarMarcoDesenvolvimentoAsync(
        string criancaId,
        string marcoId,
        MarcoDesenvolvimento marco,
        CancellationToken cancellationToken)
    {
        var crianca = await _context.Criancas
            .Find(c => c.Id == criancaId)
            .FirstOrDefaultAsync(cancellationToken);

        if (crianca is null)
        {
            return false;
        }

        var indice = crianca.MarcosDesenvolvimento
            .FindIndex(m => m.Id == marcoId);

        if (indice < 0)
        {
            return false;
        }

        marco.Id = marcoId;

        crianca.MarcosDesenvolvimento[indice] = marco;

        await _context.Criancas.ReplaceOneAsync(
            c => c.Id == criancaId,
            crianca,
            cancellationToken: cancellationToken);

        return true;
    }

    public async Task<bool> RemoverMarcoDesenvolvimentoAsync(
        string criancaId,
        string marcoId,
        CancellationToken cancellationToken)
    {
        var crianca = await _context.Criancas
            .Find(c => c.Id == criancaId)
            .FirstOrDefaultAsync(cancellationToken);

        if (crianca is null)
        {
            return false;
        }

        var marco = crianca.MarcosDesenvolvimento
            .FirstOrDefault(m => m.Id == marcoId);

        if (marco is null)
        {
            return false;
        }

        crianca.MarcosDesenvolvimento.Remove(marco);

        await _context.Criancas.ReplaceOneAsync(
            c => c.Id == criancaId,
            crianca,
            cancellationToken: cancellationToken);

        return true;
    }
    
    public async Task AdicionarAnexoAsync(
        string criancaId,
        Anexo anexo,
        CancellationToken cancellationToken)
    {
        var filter = Builders<Crianca>.Filter.Eq(c => c.Id, criancaId);

        var update = Builders<Crianca>.Update
            .Push(c => c.Anexos, anexo);

        await _context.Criancas.UpdateOneAsync(
            filter,
            update,
            cancellationToken: cancellationToken);
    }

    public async Task<bool> AtualizarAnexoAsync(
        string criancaId,
        string anexoId,
        Anexo anexo,
        CancellationToken cancellationToken)
    {
        var crianca = await _context.Criancas
            .Find(c => c.Id == criancaId)
            .FirstOrDefaultAsync(cancellationToken);

        if (crianca is null)
        {
            return false;
        }

        var indice = crianca.Anexos
            .FindIndex(a => a.Id == anexoId);

        if (indice < 0)
        {
            return false;
        }

        anexo.Id = anexoId;

        crianca.Anexos[indice] = anexo;

        await _context.Criancas.ReplaceOneAsync(
            c => c.Id == criancaId,
            crianca,
            cancellationToken: cancellationToken);

        return true;
    }

    public async Task<bool> RemoverAnexoAsync(
        string criancaId,
        string anexoId,
        CancellationToken cancellationToken)
    {
        var crianca = await _context.Criancas
            .Find(c => c.Id == criancaId)
            .FirstOrDefaultAsync(cancellationToken);

        if (crianca is null)
        {
            return false;
        }

        var anexo = crianca.Anexos
            .FirstOrDefault(a => a.Id == anexoId);

        if (anexo is null)
        {
            return false;
        }

        crianca.Anexos.Remove(anexo);

        await _context.Criancas.ReplaceOneAsync(
            c => c.Id == criancaId,
            crianca,
            cancellationToken: cancellationToken);

        return true;
    }
}
