using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Security;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ImuniKids.Backend.Controllers;

/// RF-117: perfil do responsavel autenticado. 
[ApiController]
[Route("api/v1/responsavel/perfil")]
[Authorize(Roles = TiposUsuario.Responsavel)]
public sealed class ResponsavelController : ControllerBase
{
    private readonly PerfilResponsavelService _service;

    public ResponsavelController(PerfilResponsavelService service)
    {
        _service = service;
    }

    [HttpGet]
    [ProducesResponseType(typeof(PerfilResponsavelResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Obter(CancellationToken cancellationToken)
    {
        var responsavelId = User.ObterUsuarioId();
        if (responsavelId is null)
        {
            return Unauthorized(RespostasDeAutenticacao.TokenInvalido);
        }

        var resultado = await _service.ObterAsync(responsavelId, cancellationToken);

        return resultado.Status == StatusPerfilResponsavel.Ok
            ? Ok(resultado.Resposta)
            : Falha(resultado.Status);
    }

    [HttpPut]
    [ProducesResponseType(typeof(PerfilResponsavelResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status404NotFound)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status409Conflict)]
    public async Task<IActionResult> Atualizar(
        [FromBody] AtualizarPerfilResponsavelRequest request,
        CancellationToken cancellationToken)
    {
        var responsavelId = User.ObterUsuarioId();
        if (responsavelId is null)
        {
            return Unauthorized(RespostasDeAutenticacao.TokenInvalido);
        }

        var resultado = await _service.AtualizarAsync(responsavelId, request, cancellationToken);

        return resultado.Status == StatusPerfilResponsavel.Ok
            ? Ok(resultado.Resposta)
            : Falha(resultado.Status);
    }

    /// Troca a senha do responsavel autenticado, confirmando a senha atual.
    [HttpPut("senha")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> AlterarSenha(
        [FromBody] AlterarSenhaResponsavelRequest request,
        CancellationToken cancellationToken)
    {
        var responsavelId = User.ObterUsuarioId();
        if (responsavelId is null)
        {
            return Unauthorized(RespostasDeAutenticacao.TokenInvalido);
        }

        var resultado = await _service.AlterarSenhaAsync(responsavelId, request, cancellationToken);

        return resultado.Status switch
        {
            StatusPerfilResponsavel.Ok => NoContent(),
            StatusPerfilResponsavel.DadosInvalidos => BadRequest(new ErroResponse(
                "DADOS_INVALIDOS",
                "Informe a senha atual e uma nova senha com ao menos 6 caracteres.")),
            _ => Falha(resultado.Status)
        };
    }

    private IActionResult Falha(StatusPerfilResponsavel status) => status switch
    {
        StatusPerfilResponsavel.SenhaAtualIncorreta => BadRequest(new ErroResponse(
            "SENHA_ATUAL_INCORRETA",
            "A senha atual esta incorreta.")),
        StatusPerfilResponsavel.NaoEncontrado => NotFound(new ErroResponse(
            "RESPONSAVEL_NAO_ENCONTRADO",
            "Conta de responsavel nao encontrada.")),
        StatusPerfilResponsavel.EmailJaCadastrado => Conflict(new ErroResponse(
            "EMAIL_JA_CADASTRADO",
            "Ja existe outra conta cadastrada com este e-mail.")),
        _ => BadRequest(new ErroResponse(
            "DADOS_INVALIDOS",
            "Informe o nome completo (3 a 120 caracteres), um e-mail valido e um telefone com DDD (10 ou 11 digitos)."))
    };
}
