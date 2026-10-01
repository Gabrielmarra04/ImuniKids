using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using MongoDB.Bson;

namespace ImuniKids.Backend.Services;

public sealed class AcessoCriancaService
{
    private readonly ICriancaRepository _criancas;

    public AcessoCriancaService(ICriancaRepository criancas)
    {
        _criancas = criancas;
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

        return tipoUsuario switch
        {
            TiposUsuario.Responsavel => VerificarResponsavel(crianca, usuarioId),
            _ => ResultadoAcessoCrianca.SemPermissao()
        };
    }

    private static ResultadoAcessoCrianca VerificarResponsavel(Crianca crianca, string responsavelId)
    {
        var vinculado = crianca.Responsaveis.Contains(responsavelId, StringComparer.OrdinalIgnoreCase);

        return vinculado
            ? ResultadoAcessoCrianca.Permitido(crianca)
            : ResultadoAcessoCrianca.SemPermissao();
    }
}
