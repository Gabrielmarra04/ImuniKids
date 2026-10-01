using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Security;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ImuniKids.Backend.Controllers;

[ApiController]
[Authorize(Roles = TiposUsuario.Responsavel)]
[Route("api/v1/crianca")]
public sealed class CriancaController : ControllerBase
{
    private readonly CriancaService _criancaService;

    public CriancaController(CriancaService criancaService)
    {
        _criancaService = criancaService;
    }

    [HttpPost("cadastro")]
    [ProducesResponseType(typeof(CriancaResponse), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<IActionResult> Cadastrar([FromBody] CadastroCriancaRequest request, CancellationToken cancellationToken)
    {
        var responsavelId = User.ObterUsuarioId();
        if (responsavelId is null)
        {
            return Unauthorized();
        }

        var resultado = await _criancaService.CadastrarAsync(request, responsavelId, cancellationToken);

        return resultado.Status switch
        {
            StatusCadastroCrianca.Ok => StatusCode(StatusCodes.Status201Created, resultado.Resposta),
            StatusCadastroCrianca.CpfInvalido => BadRequest(new
            {
                errorCode = "CPF_INVALIDO",
                message = "O CPF deve conter 11 digitos e possuir digito verificador valido."
            }),
            StatusCadastroCrianca.CpfJaCadastrado => Conflict(new
            {
                errorCode = "CRIANCA_JA_CADASTRADA",
                message = "Ja existe uma crianca cadastrada com este CPF."
            }),
            _ => BadRequest(new
            {
                errorCode = "DADOS_INVALIDOS",
                message = "Informe o nome, a data de nascimento, o sexo e o CPF da crianca."
            })
        };
    }
}
