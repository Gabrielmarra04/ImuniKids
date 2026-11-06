using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Security;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ImuniKids.Backend.Controllers;

[ApiController]
[Authorize]
[Route("api/v1/crianca")]
public sealed class CriancaController : ControllerBase
{
    private readonly CriancaService _criancaService;
    private readonly IdentificacaoCriancaService _identificacaoService;

    public CriancaController(CriancaService criancaService, IdentificacaoCriancaService identificacaoService)
    {
        _criancaService = criancaService;
        _identificacaoService = identificacaoService;
    }

    [HttpPost("cadastro")]
    [Authorize(Roles = TiposUsuario.Responsavel)]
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

    [HttpGet("{criancaId}")]
    [ResponseCache(NoStore = true, Location = ResponseCacheLocation.None)]
    [ProducesResponseType(typeof(CriancaDetalheResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Obter(string criancaId, CancellationToken cancellationToken)
    {
        var usuarioId = User.ObterUsuarioId();
        var tipoUsuario = User.ObterTipoUsuario();
        if (usuarioId is null || tipoUsuario is null)
        {
            return Unauthorized(RespostasDeAutenticacao.TokenInvalido);
        }

        var resultado = await _identificacaoService.ObterAsync(criancaId, usuarioId, tipoUsuario, cancellationToken);

        return resultado.Status == StatusAcessoCrianca.Permitido
            ? Ok(resultado.Crianca)
            : RespostasAcessoCrianca.Negar(this, resultado.Status);
    }
}
