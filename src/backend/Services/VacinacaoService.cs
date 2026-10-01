using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Services;

public sealed class VacinacaoService
{
    private readonly AcessoCriancaService _acessoCrianca;

    public VacinacaoService(AcessoCriancaService acessoCrianca)
    {
        _acessoCrianca = acessoCrianca;
    }

    public async Task<ResultadoListaVacinacao> ListarAsync(
        string criancaId,
        string usuarioId,
        string tipoUsuario,
        CancellationToken cancellationToken)
    {
        var acesso = await _acessoCrianca.VerificarAsync(criancaId, usuarioId, tipoUsuario, cancellationToken);
        if (acesso.Status != StatusAcessoCrianca.Permitido)
        {
            return ResultadoListaVacinacao.SemAcesso(acesso.Status);
        }

        var vacinacoes = acesso.Crianca!.Vacinacoes
            .OrderByDescending(vacinacao => vacinacao.DataAplicacao)
            .ThenBy(vacinacao => vacinacao.Vacina, StringComparer.OrdinalIgnoreCase)
            .Select(ParaResposta)
            .ToList();

        return ResultadoListaVacinacao.Ok(vacinacoes);
    }

    private static VacinacaoResponse ParaResposta(Vacinacao vacinacao) => new()
    {
        Id = vacinacao.Id,
        Vacina = vacinacao.Vacina,
        DataAplicacao = vacinacao.DataAplicacao,
        Lote = vacinacao.Lote,
        Dose = vacinacao.Dose,
        Profissional = string.IsNullOrEmpty(vacinacao.ProfissionalId)
            ? null
            : new ProfissionalResumoDto
            {
                Id = vacinacao.ProfissionalId,
                Nome = vacinacao.ProfissionalNome
            }
    };
}
