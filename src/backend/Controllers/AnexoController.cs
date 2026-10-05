using ImuniKids.Backend.DTOs.Anexos;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ImuniKids.Backend.Controllers;

[ApiController]
[Authorize]
[Route("api/v1/crianca/{criancaId}/anexos")]
public sealed class AnexoController : ControllerBase
{
    private readonly AnexoService _service;

    public AnexoController(AnexoService service)
    {
        _service = service;
    }

    [HttpGet]
    public async Task<IActionResult> Listar(
        string criancaId,
        CancellationToken cancellationToken)
    {
        var usuario = UsuarioAutenticado.From(User);

        if (usuario is null)
        {
            return Unauthorized();
        }

        var resultado = await _service.ListarAsync(
            criancaId,
            usuario,
            cancellationToken);

        return resultado.Status switch
        {
            StatusAnexo.Ok => Ok(resultado.Dados),
            StatusAnexo.IdInvalido => BadRequest("ID da criança inválido."),
            StatusAnexo.CriancaNaoEncontrada => NotFound("Criança não encontrada."),
            StatusAnexo.SemAcesso => Forbid(),
            _ => StatusCode(500)
        };
    }

    [HttpPost]
    public async Task<IActionResult> Adicionar(
        string criancaId,
        [FromBody] CriarAnexoRequest request,
        CancellationToken cancellationToken)
    {
        var usuario = UsuarioAutenticado.From(User);

        if (usuario is null)
        {
            return Unauthorized();
        }

        var resultado = await _service.AdicionarAsync(
            criancaId,
            request,
            usuario,
            cancellationToken);

        return resultado.Status switch
        {
            StatusAnexo.Ok => CreatedAtAction(
                nameof(Listar),
                new { criancaId },
                resultado.Dados),
            StatusAnexo.IdInvalido => BadRequest("ID da criança inválido."),
            StatusAnexo.CriancaNaoEncontrada => NotFound("Criança não encontrada."),
            StatusAnexo.SemAcesso => Forbid(),
            _ => StatusCode(500)
        };
    }

    [HttpPatch("{anexoId}")]
    public async Task<IActionResult> Atualizar(
        string criancaId,
        string anexoId,
        [FromBody] CriarAnexoRequest request,
        CancellationToken cancellationToken)
    {
        var usuario = UsuarioAutenticado.From(User);

        if (usuario is null)
        {
            return Unauthorized();
        }

        var resultado = await _service.AtualizarAsync(
            criancaId,
            anexoId,
            request,
            usuario,
            cancellationToken);

        return resultado.Status switch
        {
            StatusAnexo.Ok => Ok(resultado.Dados),
            StatusAnexo.IdInvalido => BadRequest("ID da criança inválido."),
            StatusAnexo.CriancaNaoEncontrada => NotFound("Criança não encontrada."),
            StatusAnexo.AnexoNaoEncontrado => NotFound("Anexo não encontrado."),
            StatusAnexo.SemAcesso => Forbid(),
            _ => StatusCode(500)
        };
    }

    [HttpDelete("{anexoId}")]
    public async Task<IActionResult> Remover(
        string criancaId,
        string anexoId,
        CancellationToken cancellationToken)
    {
        var usuario = UsuarioAutenticado.From(User);

        if (usuario is null)
        {
            return Unauthorized();
        }

        var resultado = await _service.RemoverAsync(
            criancaId,
            anexoId,
            usuario,
            cancellationToken);

        return resultado.Status switch
        {
            StatusAnexo.Ok => NoContent(),
            StatusAnexo.IdInvalido => BadRequest("ID da criança inválido."),
            StatusAnexo.CriancaNaoEncontrada => NotFound("Criança não encontrada."),
            StatusAnexo.AnexoNaoEncontrado => NotFound("Anexo não encontrado."),
            StatusAnexo.SemAcesso => Forbid(),
            _ => StatusCode(500)
        };
    }
}