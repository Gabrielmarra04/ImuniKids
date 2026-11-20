using ImuniKids.Backend.Data;
using ImuniKids.Backend.Models;
using MongoDB.Bson;
using MongoDB.Driver;
using MongoDB.Driver.Linq;

namespace ImuniKids.Backend.Repositories;

public sealed class CriancaRepository : ICriancaRepository
{
    private const string IdentificadorDaSolicitacao = "solicitacao";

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

    public async Task<bool> AtualizarAsync(Crianca crianca, CancellationToken cancellationToken)
    {
        var filtro = Builders<Crianca>.Filter.Eq(c => c.Id, crianca.Id);
        var atualizacao = Builders<Crianca>.Update
            .Set(c => c.NomeCompleto, crianca.NomeCompleto)
            .Set(c => c.DataNascimento, crianca.DataNascimento)
            .Set(c => c.Sexo, crianca.Sexo)
            .Set(c => c.Cpf, crianca.Cpf)
            .Set(c => c.Alergia, crianca.Alergia);

        var resultado = await _context.Criancas.UpdateOneAsync(
            filtro,
            atualizacao,
            cancellationToken: cancellationToken);

        return resultado.MatchedCount > 0;
    }

    public async Task AdicionarVacinacaoAsync(string criancaId, Vacinacao vacinacao, CancellationToken cancellationToken)
    {
    var filter = Builders<Crianca>.Filter.Eq(c => c.Id, criancaId);
    var update = Builders<Crianca>.Update.Push(c => c.Vacinacoes, vacinacao);

    await _context.Criancas.UpdateOneAsync(filter, update, cancellationToken: cancellationToken);
    }

    public async Task AdicionarCrescimentoAsync(string criancaId, RegistroCrescimento registro, CancellationToken cancellationToken)
    {
        var filter = Builders<Crianca>.Filter.Eq(c => c.Id, criancaId);
        var update = Builders<Crianca>.Update.Push(c => c.Crescimento, registro);

        await _context.Criancas.UpdateOneAsync(filter, update, cancellationToken: cancellationToken);
    }

    public async Task<IReadOnlyList<Crianca>> ListarPorResponsavelAsync(string responsavelId, CancellationToken cancellationToken)
    {
        var projecao = Builders<Crianca>.Projection
            .Include(c => c.NomeCompleto)
            .Include(c => c.Responsaveis)
            .Include(c => c.AutorizacoesAcesso);

        return await _context.Criancas
            .Find(Builders<Crianca>.Filter.AnyEq(c => c.Responsaveis, responsavelId))
            .Project<Crianca>(projecao)
            .ToListAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<Crianca>> ListarComSolicitacaoDoProfissionalAsync(
        string profissionalId,
        CancellationToken cancellationToken)
    {
        var projecao = Builders<Crianca>.Projection
            .Include(c => c.NomeCompleto)
            .Include(c => c.AutorizacoesAcesso);

        return await _context.Criancas
            .Find(FiltroComSolicitacaoDoProfissional(profissionalId))
            .Project<Crianca>(projecao)
            .ToListAsync(cancellationToken);
    }

    /// Criancas em que o profissional fez ao menos uma solicitacao de acesso (Endpoint 15).
    public static FilterDefinition<Crianca> FiltroComSolicitacaoDoProfissional(string profissionalId) =>
        Builders<Crianca>.Filter.ElemMatch(
            c => c.AutorizacoesAcesso,
            Builders<AutorizacaoAcesso>.Filter.Eq(a => a.ProfissionalId, profissionalId));

    public async Task<bool> AdicionarAutorizacaoAsync(
        string criancaId,
        AutorizacaoAcesso autorizacao,
        DateTime agora,
        CancellationToken cancellationToken)
    {
        var filtro = FiltroSemSolicitacaoEmAberto(criancaId, autorizacao.ProfissionalId, agora);
        var update = Builders<Crianca>.Update.Push(c => c.AutorizacoesAcesso, autorizacao);

        var resultado = await _context.Criancas.UpdateOneAsync(filtro, update, cancellationToken: cancellationToken);

        return resultado.ModifiedCount == 1;
    }

    public async Task<bool> ResponderAutorizacaoAsync(
        string criancaId,
        string autorizacaoId,
        string responsavelId,
        string status,
        DateTime dataResposta,
        DateTime? dataExpiracao,
        CancellationToken cancellationToken)
    {
        var filtro = FiltroSolicitacaoAguardandoResposta(criancaId, autorizacaoId, responsavelId, dataResposta);
        var opcoes = new UpdateOptions { ArrayFilters = new[] { FiltroDaSolicitacao(autorizacaoId) } };

        var resultado = await _context.Criancas.UpdateOneAsync(
            filtro,
            AtualizacaoDaResposta(status, dataResposta, dataExpiracao),
            opcoes,
            cancellationToken);

        return resultado.ModifiedCount == 1;
    }

    ///A crianca, desde que o profissional nao tenha solicitacao pendente ou aprovada dentro do prazo.
    public static FilterDefinition<Crianca> FiltroSemSolicitacaoEmAberto(string criancaId, string profissionalId, DateTime agora)
    {
        var autorizacao = Builders<AutorizacaoAcesso>.Filter;
        var emAberto = autorizacao.And(
            autorizacao.Eq(a => a.ProfissionalId, profissionalId),
            autorizacao.Or(
                autorizacao.And(
                    autorizacao.Eq(a => a.Status, StatusAutorizacao.Pendente),
                    autorizacao.Gt(a => a.PrazoResposta, agora)),
                autorizacao.And(
                    autorizacao.Eq(a => a.Status, StatusAutorizacao.Aprovado),
                    autorizacao.Gt(a => a.DataExpiracao, agora))));

        var crianca = Builders<Crianca>.Filter;
        return crianca.And(
            crianca.Eq(c => c.Id, criancaId),
            crianca.Not(crianca.ElemMatch(c => c.AutorizacoesAcesso, emAberto)));
    }

    /// A crianca, desde que o responsavel seja vinculado e a solicitacao esteja pendente e no prazo.
    public static FilterDefinition<Crianca> FiltroSolicitacaoAguardandoResposta(
        string criancaId,
        string autorizacaoId,
        string responsavelId,
        DateTime agora)
    {
        var crianca = Builders<Crianca>.Filter;
        return crianca.And(
            crianca.Eq(c => c.Id, criancaId),
            crianca.AnyEq(c => c.Responsaveis, responsavelId),
            crianca.ElemMatch(c => c.AutorizacoesAcesso, a =>
                a.Id == autorizacaoId
                && a.Status == StatusAutorizacao.Pendente
                && a.PrazoResposta > agora));
    }

    // O filtro toca dois arrays (responsaveis e autorizacoesAcesso), o que deixa o operador posicional "$"
    // ambiguo; por isso a solicitacao a atualizar e identificada por arrayFilters ("$[solicitacao]").
    public static UpdateDefinition<Crianca> AtualizacaoDaResposta(string status, DateTime dataResposta, DateTime? dataExpiracao)
    {
        var atualizacao = Builders<Crianca>.Update
            .Set(c => c.AutorizacoesAcesso.AllMatchingElements(IdentificadorDaSolicitacao).Status, status)
            .Set(c => c.AutorizacoesAcesso.AllMatchingElements(IdentificadorDaSolicitacao).DataResposta, dataResposta);

        return dataExpiracao is null
            ? atualizacao
            : atualizacao.Set(c => c.AutorizacoesAcesso.AllMatchingElements(IdentificadorDaSolicitacao).DataExpiracao, dataExpiracao);
    }

    public static ArrayFilterDefinition FiltroDaSolicitacao(string autorizacaoId) =>
        new BsonDocumentArrayFilterDefinition<BsonDocument>(
            new BsonDocument($"{IdentificadorDaSolicitacao}._id", ObjectId.Parse(autorizacaoId)));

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
        var filter = Builders<Crianca>.Filter.And(
          Builders<Crianca>.Filter.Eq(c => c.Id, criancaId),
          Builders<Crianca>.Filter.ElemMatch(
            c => c.Anexos,
            a => a.Id == anexoId));

        anexo.Id = anexoId;

        var update = Builders<Crianca>.Update
        .Set(c => c.Anexos[-1], anexo);

        var resultado = await _context.Criancas.UpdateOneAsync(
            filter,
            update,
            cancellationToken: cancellationToken);

        return resultado.MatchedCount == 1;
    }

   
    public async Task<bool> RemoverAnexoAsync(
         string criancaId,
         string anexoId,
         CancellationToken cancellationToken)
    {
        var filter = Builders<Crianca>.Filter.And(
           Builders<Crianca>.Filter.Eq(c => c.Id, criancaId),
           Builders<Crianca>.Filter.ElemMatch(
             c => c.Anexos,
             a => a.Id == anexoId));

        var update = Builders<Crianca>.Update
           .PullFilter(c => c.Anexos, a => a.Id == anexoId);

        var resultado = await _context.Criancas.UpdateOneAsync(
           filter,
           update,
           cancellationToken: cancellationToken);

        return resultado.MatchedCount == 1;
    }

}
