using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Mvc;

namespace ImuniKids.Backend.Controllers;

[ApiController]
[Route("api/v1/auth/profissional")]
public sealed class AuthProfissionalController : ControllerBase
{
    private readonly ConsultaProfissionalService _consultaService;

    public AuthProfissionalController(ConsultaProfissionalService consultaService)
    {
        _consultaService = consultaService;
    }

    [HttpPost("consulta-cns")]
    [ProducesResponseType(typeof(ConsultaCnsResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status503ServiceUnavailable)]
    public async Task<IActionResult> ConsultarPorCns([FromBody] ConsultaCnsRequest request, CancellationToken cancellationToken)
    {
        var resultado = await _consultaService.ConsultarAsync(request.Cns, cancellationToken);

        return resultado.Status switch
        {
            StatusConsultaCns.Ok => Ok(resultado.Resposta),
            StatusConsultaCns.CnsInvalido => BadRequest(new
            {
                errorCode = "CNS_INVALIDO",
                message = "O CNS deve conter 15 digitos e possuir digito verificador valido."
            }),
            StatusConsultaCns.NaoEncontrado => NotFound(new
            {
                errorCode = "PROFISSIONAL_NAO_ENCONTRADO",
                message = "Nenhum profissional foi encontrado para o CNS informado."
            }),
            StatusConsultaCns.SemVinculos => NotFound(new
            {
                errorCode = "SEM_VINCULOS_ATIVOS",
                message = "O profissional nao possui vinculos ativos no CNES."
            }),
            _ => StatusCode(StatusCodes.Status503ServiceUnavailable, new
            {
                errorCode = "DATASUS_INDISPONIVEL",
                message = "Nao foi possivel consultar o DATASUS no momento. Tente novamente."
            })
        };
    }
}
