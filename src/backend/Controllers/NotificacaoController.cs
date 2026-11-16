using System.Security.Claims;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ImuniKids.Backend.Controllers;

[ApiController]
[Route("api/v1/responsavel")]
[Authorize(Roles = "responsavel")] 
public class NotificacaoController : ControllerBase
{
    private readonly NotificacaoService _notificacaoService;

    public NotificacaoController(NotificacaoService notificacaoService)
    {
        _notificacaoService = notificacaoService;
    }

    private string ObterUsuarioId() =>
        User.FindFirstValue(ClaimTypes.NameIdentifier) ?? string.Empty;

    private string ObterUsuarioNome() =>
    User.FindFirstValue("nome") ??
    User.FindFirstValue(ClaimTypes.Name) ??
    User.FindFirstValue(ClaimTypes.GivenName) ??
    "Responsavel";


    [HttpGet("home")]
    public async Task<IActionResult> ObterHome(CancellationToken cancellationToken)
    {
        var result = await _notificacaoService.ObterHomeAsync(
            ObterUsuarioId(), ObterUsuarioNome(), cancellationToken);
        return Ok(result);
    }

    
    [HttpGet("notificacoes")]
    public async Task<IActionResult> ListarNotificacoes([FromQuery] bool? somenteNaoLidas)
    {
        var result = await _notificacaoService.ListarNotificacoesAsync(
            ObterUsuarioId(), somenteNaoLidas);
        return Ok(result);
    }

    
    [HttpPatch("notificacoes/{id}/lida")]
    public async Task<IActionResult> MarcarComoLida(string id)
    {
        var ok = await _notificacaoService.MarcarLidaAsync(id, ObterUsuarioId());

        if (!ok)
            return NotFound(new
            {
                errorCode = "NOTIFICACAO_NAO_ENCONTRADA",
                message = "Notificacao nao encontrada."
            });

        return NoContent();  
    }
}