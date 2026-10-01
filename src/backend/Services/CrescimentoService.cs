using ImuniKids.Backend.Data;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using MongoDB.Bson;
using MongoDB.Driver;

namespace ImuniKids.Backend.Services;

/// <summary>RF-108: historico de crescimento da crianca (Endpoint 7), com IMC e idade em meses.</summary>
public sealed class CrescimentoService
{
    private readonly MongoDbContext _db;

    public CrescimentoService(MongoDbContext db)
    {
        _db = db;
    }

    public async Task<ResultadoConsultaCrescimento> ConsultarAsync(
        string criancaId,
        UsuarioAutenticado usuario,
        CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(criancaId, out _))
        {
            return ResultadoConsultaCrescimento.De(StatusConsultaCrescimento.IdInvalido);
        }

        // Traz so os campos necessarios (a crianca tem vacinas, anexos etc. que nao interessam aqui).
        var projecao = Builders<Crianca>.Projection
            .Include(c => c.DataNascimento)
            .Include(c => c.Responsaveis)
            .Include(c => c.Crescimento)
            .Include(c => c.AutorizacoesAcesso);

        var crianca = await _db.Criancas
            .Find(c => c.Id == criancaId)
            .Project<Crianca>(projecao)
            .FirstOrDefaultAsync(cancellationToken);

        if (crianca is null)
        {
            return ResultadoConsultaCrescimento.De(StatusConsultaCrescimento.CriancaNaoEncontrada);
        }

        var falhaDeAcesso = VerificarAcesso(crianca, usuario);
        if (falhaDeAcesso is not null)
        {
            return ResultadoConsultaCrescimento.De(falhaDeAcesso.Value);
        }

        var registros = crianca.Crescimento
            .OrderByDescending(r => r.DataConsulta)
            .Select(r => new CrescimentoItemResponse
            {
                Id = r.Id,
                DataConsulta = r.DataConsulta,
                IdadeMeses = CrescimentoCalculator.CalcularIdadeEmMeses(crianca.DataNascimento, r.DataConsulta),
                Peso = r.Peso,
                Altura = r.Altura,
                PerimetroCefalico = r.PerimetroCefalico,
                Imc = CrescimentoCalculator.CalcularImc(r.Peso, r.Altura)
            })
            .ToList();

        return ResultadoConsultaCrescimento.Ok(registros);
    }

    /// <summary>Regras da secao 5.1 do contexto.md. Retorna null quando o acesso esta liberado.</summary>
    private static StatusConsultaCrescimento? VerificarAcesso(Crianca crianca, UsuarioAutenticado usuario)
    {
        if (usuario.EhResponsavel)
        {
            return crianca.Responsaveis.Contains(usuario.Id)
                ? null
                : StatusConsultaCrescimento.ResponsavelNaoVinculado;
        }

        if (usuario.EhProfissional)
        {
            var ultima = crianca.AutorizacoesAcesso
                .Where(a => a.ProfissionalId == usuario.Id)
                .OrderByDescending(a => a.DataSolicitacao)
                .FirstOrDefault();

            if (ultima is null || ultima.Status != StatusAutorizacao.Aprovado)
            {
                return StatusConsultaCrescimento.AutorizacaoNaoConcedida;
            }

            if (ultima.DataExpiracao is null || ultima.DataExpiracao <= DateTime.UtcNow)
            {
                return StatusConsultaCrescimento.AutorizacaoExpirada;
            }

            return null;
        }

        return StatusConsultaCrescimento.ResponsavelNaoVinculado;
    }
}