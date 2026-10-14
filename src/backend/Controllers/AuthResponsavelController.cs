using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ImuniKids.Backend.Controllers;

[AllowAnonymous]
[ApiController]
[Route("api/v1/auth/responsavel")]
public sealed class AuthResponsavelController : ControllerBase
{
    private readonly AuthResponsavelService _authService;

    public AuthResponsavelController(AuthResponsavelService authService)
    {
        _authService = authService;
    }

    [HttpPost("cadastro")]
    [ProducesResponseType(typeof(CadastroResponsavelResponse), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<IActionResult> Cadastrar([FromBody] CadastroResponsavelRequest request, CancellationToken cancellationToken)
    {
        var resultado = await _authService.CadastrarAsync(request, cancellationToken);

        return resultado.Status switch
        {
            StatusCadastroResponsavel.Ok => StatusCode(StatusCodes.Status201Created, resultado.Resposta),
            StatusCadastroResponsavel.CpfInvalido => BadRequest(new
            {
                errorCode = "CPF_INVALIDO",
                message = "O CPF deve conter 11 digitos e possuir digito verificador valido."
            }),
            StatusCadastroResponsavel.EmailJaCadastrado => Conflict(new
            {
                errorCode = "EMAIL_JA_CADASTRADO",
                message = "Ja existe uma conta cadastrada com este e-mail. Utilize o login."
            }),
            StatusCadastroResponsavel.CpfJaCadastrado => Conflict(new
            {
                errorCode = "CPF_JA_CADASTRADO",
                message = "Ja existe uma conta cadastrada com este CPF. Utilize o login."
            }),
            _ => BadRequest(new
            {
                errorCode = "DADOS_INVALIDOS",
                message = "Informe o nome completo, o parentesco, o telefone, um e-mail valido e uma senha com ao menos 6 caracteres."
            })
        };
    }

    [HttpPost("login")]
    [ProducesResponseType(typeof(LoginResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Login([FromBody] LoginResponsavelRequest request, CancellationToken cancellationToken)
    {
        var resultado = await _authService.LoginAsync(request, cancellationToken);

        return resultado.Status switch
        {
            StatusLoginResponsavel.Ok => Ok(resultado.Resposta),
            StatusLoginResponsavel.CredenciaisInvalidas => Unauthorized(new
            {
                errorCode = "CREDENCIAIS_INVALIDAS",
                message = "E-mail ou senha incorretos."
            }),
            _ => BadRequest(new
            {
                errorCode = "DADOS_INVALIDOS",
                message = "Informe o e-mail e a senha."
            })
        };
    }

    [HttpPost("recuperar-senha")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> RecuperarSenha(
        [FromBody] RecuperarSenhaResponsavelRequest request,
        CancellationToken cancellationToken)
    {
        var resultado = await _authService.RecuperarSenhaAsync(
            request,
            cancellationToken);

        return resultado.Status switch
        {
            StatusRecuperacaoSenhaResponsavel.Ok => NoContent(),

            StatusRecuperacaoSenhaResponsavel.ResponsavelNaoEncontrado => NotFound(new
            {
                errorCode = "RESPONSAVEL_NAO_ENCONTRADO",
                message = "Não foi encontrada uma conta de responsável com este e-mail."
            }),

            _ => BadRequest(new
            {
                errorCode = "DADOS_INVALIDOS",
                message = "Informe um e-mail válido e uma nova senha com ao menos 6 caracteres."
            })
        };
    }
}
