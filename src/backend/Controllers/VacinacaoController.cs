using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Security;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ImuniKids.Backend.Controllers;

[ApiController]
[Authorize]
[Route("api/v1/crianca/{criancaId}/vacinacao")]
public sealed class VacinacaoController : ControllerBase
{
    private readonly VacinacaoService _vacinacaoService;

    public VacinacaoController(VacinacaoService vacinacaoService)
    {
        _vacinacaoService = vacinacaoService;
    }

    [HttpGet]
    [ProducesResponseType(typeof(IReadOnlyList<VacinacaoResponse>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Listar(string criancaId, CancellationToken cancellationToken)
    {
        var usuarioId = User.ObterUsuarioId();
        var tipoUsuario = User.ObterTipoUsuario();
        if (usuarioId is null || tipoUsuario is null)
        {
            return Unauthorized();
        }

        var resultado = await _vacinacaoService.ListarAsync(criancaId, usuarioId, tipoUsuario, cancellationToken);

        return resultado.Status == StatusAcessoCrianca.Permitido
            ? Ok(resultado.Vacinacoes)
            : RespostasAcessoCrianca.Negar(this, resultado.Status);
    }
}
