using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ImuniKids.Backend.Controllers;

[ApiController]
[Authorize]
[Route("api/v1/crianca/{criancaId}/marcos-desenvolvimento")]
public sealed class MarcoDesenvolvimentoController : ControllerBase
{
    private readonly MarcoDesenvolvimentoService _service;

    public MarcoDesenvolvimentoController(MarcoDesenvolvimentoService service)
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
            StatusMarcoDesenvolvimento.Ok => Ok(resultado.Dados),

            StatusMarcoDesenvolvimento.IdInvalido => BadRequest(new
            {
                errorCode = "ID_INVALIDO",
                message = "O identificador da crianca e invalido."
            }),

            StatusMarcoDesenvolvimento.CriancaNaoEncontrada => NotFound(new
            {
                errorCode = "CRIANCA_NAO_ENCONTRADA",
                message = "Nenhuma crianca foi encontrada para o identificador informado."
            }),

            _ => StatusCode(StatusCodes.Status403Forbidden, new
            {
                errorCode = "ACESSO_NEGADO",
                message = "Voce nao possui permissao para acessar os dados desta crianca."
            })
        };
    }

    [HttpPost]
    public async Task<IActionResult> Registrar(
        string criancaId,
        CriarMarcoDesenvolvimentoRequest request,
        CancellationToken cancellationToken)
    {
        var usuario = UsuarioAutenticado.From(User);

        if (usuario is null)
        {
            return Unauthorized();
        }

        var resultado = await _service.RegistrarAsync(
            criancaId,
            request,
            usuario,
            cancellationToken);

        return resultado.Status switch
        {
            StatusMarcoDesenvolvimento.Ok => Ok(resultado.Dados),

            StatusMarcoDesenvolvimento.IdInvalido => BadRequest(new
            {
                errorCode = "ID_INVALIDO",
                message = "O identificador da crianca e invalido."
            }),

            StatusMarcoDesenvolvimento.CriancaNaoEncontrada => NotFound(new
            {
                errorCode = "CRIANCA_NAO_ENCONTRADA",
                message = "Nenhuma crianca foi encontrada para o identificador informado."
            }),

            _ => StatusCode(StatusCodes.Status403Forbidden, new
            {
                errorCode = "ACESSO_NEGADO",
                message = "Apenas profissionais autorizados podem registrar avaliacao."
            })
        };
    }

    [HttpPatch("{marcoId}")]
    public async Task<IActionResult> Atualizar(
        string criancaId,
        string marcoId,
        AtualizarMarcoDesenvolvimentoRequest request,
        CancellationToken cancellationToken)
    {
        var usuario = UsuarioAutenticado.From(User);

        if (usuario is null)
        {
            return Unauthorized();
        }

        var resultado = await _service.AtualizarAsync(
            criancaId,
            marcoId,
            request,
            usuario,
            cancellationToken);

        return resultado.Status switch
        {
            StatusMarcoDesenvolvimento.Ok => Ok(resultado.Dados),

            StatusMarcoDesenvolvimento.IdInvalido => BadRequest(new
            {
                errorCode = "ID_INVALIDO",
                message = "O identificador da crianca e invalido."
            }),

            StatusMarcoDesenvolvimento.CriancaNaoEncontrada => NotFound(new
            {
                errorCode = "CRIANCA_NAO_ENCONTRADA",
                message = "Nenhuma crianca foi encontrada para o identificador informado."
            }),

            StatusMarcoDesenvolvimento.MarcoNaoEncontrado => NotFound(new
            {
                errorCode = "MARCO_NAO_ENCONTRADO",
                message = "A avaliacao de marcos nao foi encontrada."
            }),

            _ => StatusCode(StatusCodes.Status403Forbidden, new
            {
                errorCode = "ACESSO_NEGADO",
                message = "Apenas profissionais autorizados podem alterar a avaliacao."
            })
        };
    }

    [HttpDelete("{marcoId}")]
    public async Task<IActionResult> Remover(
        string criancaId,
        string marcoId,
        CancellationToken cancellationToken)
    {
        var usuario = UsuarioAutenticado.From(User);

        if (usuario is null)
        {
            return Unauthorized();
        }

        var resultado = await _service.RemoverAsync(
            criancaId,
            marcoId,
            usuario,
            cancellationToken);

        return resultado.Status switch
        {
            StatusMarcoDesenvolvimento.Ok => NoContent(),

            StatusMarcoDesenvolvimento.IdInvalido => BadRequest(new
            {
                errorCode = "ID_INVALIDO",
                message = "O identificador da crianca e invalido."
            }),

            StatusMarcoDesenvolvimento.CriancaNaoEncontrada => NotFound(new
            {
                errorCode = "CRIANCA_NAO_ENCONTRADA",
                message = "Nenhuma crianca foi encontrada para o identificador informado."
            }),

            StatusMarcoDesenvolvimento.MarcoNaoEncontrado => NotFound(new
            {
                errorCode = "MARCO_NAO_ENCONTRADO",
                message = "A avaliacao de marcos nao foi encontrada."
            }),

            _ => StatusCode(StatusCodes.Status403Forbidden, new
            {
                errorCode = "ACESSO_NEGADO",
                message = "Apenas profissionais autorizados podem excluir a avaliacao."
            })
        };
    }
}