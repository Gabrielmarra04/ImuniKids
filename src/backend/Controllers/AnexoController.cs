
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
        if (usuario is null) return Unauthorized();

        var resultado = await _service.ListarAsync(
            criancaId, usuario, cancellationToken);

        return resultado.Status switch
        {
            StatusAnexo.Ok => Ok(resultado.Dados),
            StatusAnexo.IdInvalido => BadRequest("ID da criança inválido."),
            StatusAnexo.CriancaNaoEncontrada => NotFound("Criança não encontrada."),
            StatusAnexo.SemAcesso => RespostasAcessoCrianca.Negar(this, resultado.MotivoSemAcesso),
            _ => StatusCode(500)
        };
    }

    [HttpPost]
    [Consumes("multipart/form-data")]
    public async Task<IActionResult> Enviar(
        string criancaId,
        [FromForm] EnviarAnexoRequest request,
        CancellationToken cancellationToken)
    {
        var usuario = UsuarioAutenticado.From(User);
        if (usuario is null) return Unauthorized();

        var resultado = await _service.EnviarAsync(
            criancaId, request, usuario, cancellationToken);

        return resultado.Status switch
        {
            StatusAnexo.Ok => CreatedAtAction(
                nameof(Listar),
                new { criancaId },
                resultado.Dados),

            StatusAnexo.IdInvalido => BadRequest("ID da criança inválido."),
            StatusAnexo.CriancaNaoEncontrada => NotFound("Criança não encontrada."),
            StatusAnexo.SemAcesso => RespostasAcessoCrianca.Negar(this, resultado.MotivoSemAcesso),
            StatusAnexo.ArquivoInvalido => BadRequest("Formato ou tipo de arquivo inválido."),
            StatusAnexo.ArquivoMuitoGrande => StatusCode(413, "O arquivo excede o limite de 10 MB."),
            StatusAnexo.ArquivoVazio => BadRequest("O arquivo está vazio."),
            _ => StatusCode(500)
        };
    }

    [HttpGet("{anexoId}/download")]
    public async Task<IActionResult> Baixar(
        string criancaId,
        string anexoId,
        CancellationToken cancellationToken)
    {
        var usuario = UsuarioAutenticado.From(User);
        if (usuario is null) return Unauthorized();

        var resultado = await _service.BaixarAsync(
            criancaId, anexoId, usuario, cancellationToken);

        return resultado.Status switch
        {
            StatusAnexo.Ok => CriarDownload(resultado.Dados),
            StatusAnexo.IdInvalido => BadRequest("ID da criança inválido."),
            StatusAnexo.CriancaNaoEncontrada => NotFound("Criança não encontrada."),
            StatusAnexo.AnexoNaoEncontrado => NotFound("Anexo não encontrado."),
            StatusAnexo.SemAcesso => RespostasAcessoCrianca.Negar(this, resultado.MotivoSemAcesso),
            _ => StatusCode(500)
        };
    }

    private IActionResult CriarDownload(object? dados)
    {
        if (dados is not BaixarAnexoResponse arquivo)
        {
            return StatusCode(500);
        }

        return File(
            arquivo.Conteudo,
            arquivo.TipoConteudo,
            arquivo.NomeArquivo);
    }

    [HttpPatch("{anexoId}")]
    public async Task<IActionResult> Atualizar(
        string criancaId,
        string anexoId,
        [FromBody] CriarAnexoRequest request,
        CancellationToken cancellationToken)
    {
        var usuario = UsuarioAutenticado.From(User);
        if (usuario is null) return Unauthorized();

        var resultado = await _service.AtualizarAsync(
            criancaId, anexoId, request, usuario, cancellationToken);

        return resultado.Status switch
        {
            StatusAnexo.Ok => Ok(resultado.Dados),
            StatusAnexo.IdInvalido => BadRequest("ID da criança inválido."),
            StatusAnexo.CriancaNaoEncontrada => NotFound("Criança não encontrada."),
            StatusAnexo.AnexoNaoEncontrado => NotFound("Anexo não encontrado."),
            StatusAnexo.SemAcesso => RespostasAcessoCrianca.Negar(this, resultado.MotivoSemAcesso),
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
        if (usuario is null) return Unauthorized();

        var resultado = await _service.RemoverAsync(
            criancaId, anexoId, usuario, cancellationToken);

        return resultado.Status switch
        {
            StatusAnexo.Ok => NoContent(),
            StatusAnexo.IdInvalido => BadRequest("ID da criança inválido."),
            StatusAnexo.CriancaNaoEncontrada => NotFound("Criança não encontrada."),
            StatusAnexo.AnexoNaoEncontrado => NotFound("Anexo não encontrado."),
            StatusAnexo.SemAcesso => RespostasAcessoCrianca.Negar(this, resultado.MotivoSemAcesso),
            _ => StatusCode(500)
        };
    }
}
