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

    /// <summary>
    /// Criação de alerta de campanha de vacinação. 
    /// O alerta será enviado para os responsáveis das crianças que se enquadram na faixa etária alvo da campanha, 
    /// através do canal especificado (push notification, e-mail ou ambos).
    /// </summary>
    /// <param name="dto">Dados para criar o alerta da campanha</param>
    /// <returns>Dados de retorno após a criação dos alertas</returns>
//{
 // "cns": "700003140745308",
 // "cnes": "2099675",
 // "senha": "Senha1234"
//}
    /// <param name="cancellationToken">Cancelation token</param>
    /// <returns>Dados de retorno após a criação dos alertas</returns>
    [HttpPost("alerta")]
    [ProducesResponseType(typeof(AlertaCampanhaResponseDto), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    
    public async Task<IActionResult> CriarAlerta([FromBody] CriarAlertaCampanhaRequestDto dto, CancellationToken cancellationToken)
    {
        var profissionalId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? string.Empty;
        var cnes = User.FindFirstValue("cnes") ?? string.Empty;
        var estabelecimento = User.FindFirstValue("estabelecimento") ?? string.Empty;

        var alertaCriado = await _campanhaService.CriarAlertaAsync(dto, profissionalId, cnes, estabelecimento, cancellationToken);

        return Created($"api/v1/campanha/alerta/{alertaCriado.Id}", alertaCriado);
    }
}