using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ImuniKids.Backend.Controllers;

[ApiController]
[Authorize]
[Route("api/v1/crianca/{criancaId}/crescimento")]
public sealed class CrescimentoController : ControllerBase
{
    private readonly CrescimentoService _service;

    public CrescimentoController(CrescimentoService service)
    {
        _service = service;
    }

    /// <summary>Endpoint 7 (RF-108): historico de crescimento, do mais recente ao mais antigo.</summary>
    [HttpGet]
    [ProducesResponseType(typeof(IReadOnlyList<CrescimentoItemResponse>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Listar(string criancaId, CancellationToken cancellationToken)
    {
        var usuario = UsuarioAutenticado.From(User);
        if (usuario is null)
        {
            return Unauthorized();
        }

        var resultado = await _service.ConsultarAsync(criancaId, usuario, cancellationToken);

        return resultado.Status switch
        {
            StatusConsultaCrescimento.Ok => Ok(resultado.Registros),
            StatusConsultaCrescimento.IdInvalido => BadRequest(new
            {
                errorCode = "ID_INVALIDO",
                message = "O identificador da crianca e invalido."
            }),
            StatusConsultaCrescimento.CriancaNaoEncontrada => NotFound(new
            {
                errorCode = "CRIANCA_NAO_ENCONTRADA",
                message = "Nenhuma crianca foi encontrada para o identificador informado."
            }),
            StatusConsultaCrescimento.AutorizacaoExpirada => StatusCode(StatusCodes.Status403Forbidden, new
            {
                errorCode = "AUTORIZACAO_EXPIRADA",
                message = "A autorizacao de acesso a esta crianca expirou."
            }),
            StatusConsultaCrescimento.AutorizacaoNaoConcedida => StatusCode(StatusCodes.Status403Forbidden, new
            {
                errorCode = "AUTORIZACAO_NAO_CONCEDIDA",
                message = "O responsavel ainda nao autorizou o acesso a esta crianca."
            }),
            _ => StatusCode(StatusCodes.Status403Forbidden, new
            {
                errorCode = "ACESSO_NEGADO",
                message = "Voce nao possui permissao para acessar os dados desta crianca."
            })
        };
    }
}