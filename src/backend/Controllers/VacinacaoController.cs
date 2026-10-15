using System.Collections.Generic;
using ImuniKids.Backend.Configuration;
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

        var resultado = await _vacinacaoService.ListarAsync(criancaId, usuarioId, tipoUsuario, cancellationToken);

        return resultado.Status == StatusAcessoCrianca.Permitido
            ? Ok(resultado.Vacinacoes)
            : RespostasAcessoCrianca.Negar(this, resultado.Status);
    }

    [HttpPost]
    [Authorize(Roles = "profissional")]
    [ProducesResponseType(typeof(VacinacaoResponse), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Registrar(
        string criancaId,
        [FromBody] RegistrarVacinacaoRequest request,
        CancellationToken cancellationToken)
    {
        var usuarioId = User.ObterUsuarioId();
        var tipoUsuario = User.ObterTipoUsuario();
        if (usuarioId is null || tipoUsuario is null)
        {
            return Unauthorized(RespostasDeAutenticacao.TokenInvalido);
        }

        var profissionalNome = User.ObterNome();

        var resultado = await _vacinacaoService.RegistrarAsync(
            criancaId,
            usuarioId,
            tipoUsuario,
            profissionalNome,
            request,
            cancellationToken);

        return resultado.Status == StatusAcessoCrianca.Permitido
            ? StatusCode(StatusCodes.Status201Created, resultado.Vacinacao)
            : RespostasAcessoCrianca.Negar(this, resultado.Status);
    }
}