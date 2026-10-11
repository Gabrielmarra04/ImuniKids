using System.Security.Claims;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Controllers;

[ApiController]
[Route("api/v1/campanha")]
[Authorize(Roles = TiposUsuario.Profissional)]
public class CampanhaController : ControllerBase
{
    private readonly CampanhaService _campanhaService;

    public CampanhaController(CampanhaService campanhaService)
    {
        _campanhaService = campanhaService;
    }

    [HttpPost("alerta")]
    public async Task<IActionResult> CriarAlerta([FromBody] CriarAlertaCampanhaRequestDto dto, CancellationToken cancellationToken)
    {
        var profissionalId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? string.Empty;
        var cnes = User.FindFirstValue("cnes") ?? string.Empty;
        var estabelecimento = User.FindFirstValue("estabelecimento") ?? string.Empty;

        var alertaCriado = await _campanhaService.CriarAlertaAsync(dto, profissionalId, cnes, estabelecimento, cancellationToken);

        // retorna a URL do recurso criado
        return Created($"api/v1/campanha/alerta/{alertaCriado.Id}", alertaCriado);
    }
}