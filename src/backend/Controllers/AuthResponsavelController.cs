using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace ImuniKids.Backend.Controllers;

[AllowAnonymous]
[ApiController]
[Route("api/v1/auth/responsavel")]
public sealed class AuthResponsavelController : ControllerBase
{
    private readonly AuthResponsavelService _authService;
    private readonly RecuperacaoSenhaResponsavelService _recuperacaoSenha;

    public AuthResponsavelController(
        AuthResponsavelService authService,
        RecuperacaoSenhaResponsavelService recuperacaoSenha)
    {
        _authService = authService;
        _recuperacaoSenha = recuperacaoSenha;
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

    /// envia um codigo de 6 digitos para o e-mail, se houver conta.
    [HttpPost("recuperar-senha/solicitar")]
    [EnableRateLimiting(LimiteDeBusca.PoliticaRecuperacaoSenha)]
    [ProducesResponseType(StatusCodes.Status202Accepted)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status429TooManyRequests)]
    public async Task<IActionResult> SolicitarRecuperacaoSenha(
        [FromBody] SolicitarRecuperacaoSenhaRequest request,
        CancellationToken cancellationToken)
    {
        var resultado = await _recuperacaoSenha.SolicitarAsync(request, cancellationToken);

        return resultado.Status == StatusRecuperacaoSenhaResponsavel.Ok
            ? Accepted()
            : BadRequest(new ErroResponse("DADOS_INVALIDOS", "Informe um e-mail valido."));
    }

    /// valida o codigo recebido por e-mail e grava a nova senha.
    [HttpPost("recuperar-senha/confirmar")]
    [EnableRateLimiting(LimiteDeBusca.PoliticaRecuperacaoSenha)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status429TooManyRequests)]
    public async Task<IActionResult> ConfirmarRecuperacaoSenha(
        [FromBody] ConfirmarRecuperacaoSenhaRequest request,
        CancellationToken cancellationToken)
    {
        var resultado = await _recuperacaoSenha.ConfirmarAsync(request, cancellationToken);

        return resultado.Status switch
        {
            StatusRecuperacaoSenhaResponsavel.Ok => NoContent(),
            StatusRecuperacaoSenhaResponsavel.CodigoInvalido => BadRequest(new ErroResponse(
                "CODIGO_INVALIDO",
                "Codigo invalido ou expirado. Solicite um novo codigo.")),
            _ => BadRequest(new ErroResponse(
                "DADOS_INVALIDOS",
                "Informe o e-mail, o codigo de 6 digitos e uma nova senha com ao menos 6 caracteres."))
        };
    }
}
