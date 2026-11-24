using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Security;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ImuniKids.Backend.Controllers;

/// Endpoint 16 (RF-119): historico de consultas da crianca, da mais recente para a mais antiga.
[ApiController]
[Authorize]
[Route("api/v1/crianca/{criancaId}/historico")]
public sealed class HistoricoConsultasController : ControllerBase
{
    private readonly HistoricoConsultasService _service;

    public HistoricoConsultasController(HistoricoConsultasService service)
    {
        _service = service;
    }

    [HttpGet]
    [ProducesResponseType(typeof(IReadOnlyList<ConsultaHistoricoResponse>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Listar(string criancaId, CancellationToken cancellationToken)
    {
        var usuarioId = User.ObterUsuarioId();
        var tipoUsuario = User.ObterTipoUsuario();
        if (usuarioId is null || tipoUsuario is null)
        {
            return Unauthorized(RespostasDeAutenticacao.TokenInvalido);
        }

        var resultado = await _service.ListarAsync(criancaId, usuarioId, tipoUsuario, cancellationToken);

        return resultado.Status == StatusAcessoCrianca.Permitido
            ? Ok(resultado.Consultas)
            : RespostasAcessoCrianca.Negar(this, resultado.Status);
    }
}
