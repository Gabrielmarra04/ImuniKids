using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ImuniKids.Backend.Controllers;

[AllowAnonymous]
[ApiController]
[Route("api/v1/auth/profissional")]
public sealed class AuthProfissionalController : ControllerBase
{
    private readonly ConsultaProfissionalService _consultaService;
    private readonly AuthService _authService;

    public AuthProfissionalController(ConsultaProfissionalService consultaService, AuthService authService)
    {
        _consultaService = consultaService;
        _authService = authService;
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

    [HttpPost("primeiro-acesso")]
    [ProducesResponseType(typeof(PrimeiroAcessoProfissionalResponse), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    [ProducesResponseType(StatusCodes.Status503ServiceUnavailable)]
    public async Task<IActionResult> PrimeiroAcesso([FromBody] PrimeiroAcessoProfissionalRequest request, CancellationToken cancellationToken)
    {
        var resultado = await _authService.PrimeiroAcessoAsync(request, cancellationToken);

        return resultado.Status switch
        {
            StatusPrimeiroAcesso.Ok => StatusCode(StatusCodes.Status201Created, resultado.Resposta),
            StatusPrimeiroAcesso.CnsInvalido => BadRequest(new
            {
                errorCode = "CNS_INVALIDO",
                message = "O CNS deve conter 15 digitos e possuir digito verificador valido."
            }),
            StatusPrimeiroAcesso.DadosInvalidos => BadRequest(new
            {
                errorCode = "DADOS_INVALIDOS",
                message = "Informe o CNES da unidade e uma senha com ao menos 6 caracteres."
            }),
            StatusPrimeiroAcesso.ProfissionalNaoEncontrado => NotFound(new
            {
                errorCode = "PROFISSIONAL_NAO_ENCONTRADO",
                message = "Nenhum profissional foi encontrado para o CNS informado."
            }),
            StatusPrimeiroAcesso.CnesNaoVinculado => BadRequest(new
            {
                errorCode = "CNES_NAO_VINCULADO",
                message = "O CNES informado nao e um vinculo ativo do profissional."
            }),
            StatusPrimeiroAcesso.ContaJaExiste => Conflict(new
            {
                errorCode = "CONTA_JA_EXISTE",
                message = "Ja existe uma conta para este CNS. Utilize o login."
            }),
            _ => StatusCode(StatusCodes.Status503ServiceUnavailable, new
            {
                errorCode = "DATASUS_INDISPONIVEL",
                message = "Nao foi possivel consultar o DATASUS no momento. Tente novamente."
            })
        };
    }

    [HttpPost("login")]
    [ProducesResponseType(typeof(LoginResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status503ServiceUnavailable)]
    public async Task<IActionResult> Login([FromBody] LoginProfissionalRequest request, CancellationToken cancellationToken)
    {
        var resultado = await _authService.LoginAsync(request, cancellationToken);

        return resultado.Status switch
        {
            StatusLogin.Ok => Ok(resultado.Resposta),
            StatusLogin.CnsInvalido => BadRequest(new
            {
                errorCode = "CNS_INVALIDO",
                message = "O CNS deve conter 15 digitos e possuir digito verificador valido."
            }),
            StatusLogin.DadosInvalidos => BadRequest(new
            {
                errorCode = "DADOS_INVALIDOS",
                message = "Informe o CNS, o CNES da unidade e a senha."
            }),
            StatusLogin.CredenciaisInvalidas => Unauthorized(new
            {
                errorCode = "CREDENCIAIS_INVALIDAS",
                message = "CNS ou senha incorretos."
            }),
            StatusLogin.ProfissionalNaoEncontrado => NotFound(new
            {
                errorCode = "PROFISSIONAL_NAO_ENCONTRADO",
                message = "Nenhum profissional foi encontrado para o CNS informado."
            }),
            StatusLogin.CnesNaoVinculado => BadRequest(new
            {
                errorCode = "CNES_NAO_VINCULADO",
                message = "O CNES informado nao e um vinculo ativo do profissional."
            }),
            _ => StatusCode(StatusCodes.Status503ServiceUnavailable, new
            {
                errorCode = "DATASUS_INDISPONIVEL",
                message = "Nao foi possivel consultar o DATASUS no momento. Tente novamente."
            })
        };
    }
}
