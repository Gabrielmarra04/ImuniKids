using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using MongoDB.Bson;

namespace ImuniKids.Backend.Services;

/// <summary>
/// Quem pode ler ou registrar dados de saude de uma crianca (Endpoints 3 a 8). Regras 2 a 4 da secao 5.1
/// do contexto.md: o responsavel vinculado sempre pode; o profissional, so com aprovacao dentro do prazo.
/// </summary>
public sealed class AcessoCriancaService
{
    private readonly ICriancaRepository _criancas;
    private readonly TimeProvider _relogio;

    public AcessoCriancaService(ICriancaRepository criancas, TimeProvider relogio)
    {
        _criancas = criancas;
        _relogio = relogio;
    }

    public async Task<ResultadoAcessoCrianca> VerificarAsync(
        string criancaId,
        string usuarioId,
        string tipoUsuario,
        CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(criancaId, out _))
        {
            return ResultadoAcessoCrianca.CriancaNaoEncontrada();
        }

        var crianca = await _criancas.ObterPorIdAsync(criancaId, cancellationToken);
        if (crianca is null)
        {
            return ResultadoAcessoCrianca.CriancaNaoEncontrada();
        }

        var status = Avaliar(crianca, usuarioId, tipoUsuario, _relogio.GetUtcNow().UtcDateTime);

        return status == StatusAcessoCrianca.Permitido
            ? ResultadoAcessoCrianca.Permitido(crianca)
            : ResultadoAcessoCrianca.Negado(status);
    }

    /// <summary>Regra pura, reaproveitada por services que carregam a crianca com projecao propria.</summary>
    public static StatusAcessoCrianca Avaliar(Crianca crianca, string usuarioId, string tipoUsuario, DateTime agora)
    {
        return tipoUsuario switch
        {
            TiposUsuario.Responsavel => VerificarResponsavel(crianca, usuarioId),
            TiposUsuario.Profissional => VerificarProfissional(crianca, usuarioId, agora),
            _ => StatusAcessoCrianca.SemPermissao
        };
    }

    private static StatusAcessoCrianca VerificarResponsavel(Crianca crianca, string responsavelId)
    {
        var vinculado = crianca.Responsaveis.Contains(responsavelId, StringComparer.OrdinalIgnoreCase);

        return vinculado
            ? StatusAcessoCrianca.Permitido
            : StatusAcessoCrianca.SemPermissao;
    }

    private static StatusAcessoCrianca VerificarProfissional(Crianca crianca, string profissionalId, DateTime agora)
    {
        var autorizacoes = crianca.AutorizacoesAcesso
            .Where(a => string.Equals(a.ProfissionalId, profissionalId, StringComparison.OrdinalIgnoreCase))
            .ToList();

        if (autorizacoes.Any(a => a.LiberaAcessoEm(agora)))
        {
            return StatusAcessoCrianca.Permitido;
        }

        // A mensagem segue a solicitacao mais recente: se ela e uma aprovacao vencida, o acesso expirou;
        // se e pendente (mesmo sem resposta no prazo) ou negada, o acesso nunca foi concedido.
        var ultima = autorizacoes.MaxBy(a => a.DataSolicitacao);

        return ultima?.Status == StatusAutorizacao.Aprovado
            ? StatusAcessoCrianca.AutorizacaoExpirada
            : StatusAcessoCrianca.AutorizacaoNaoConcedida;
    }
}
