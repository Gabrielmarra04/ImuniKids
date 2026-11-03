using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Security;
using ImuniKids.Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace ImuniKids.Backend.Controllers;

/// RF-111: autorizacao de acesso do profissional aos dados da crianca (Endpoints 10 a 15 do contexto.md).
/// Nenhuma resposta vai para cache: o painel consulta a situacao repetidamente e precisa do valor atual,
/// e os dados de um menor nao devem ficar guardados no navegador ou em proxies.
[ApiController]
[Authorize]
[Route("api/v1")]
[ResponseCache(NoStore = true, Location = ResponseCacheLocation.None)]
public sealed class AutorizacaoAcessoController : ControllerBase
{
    private readonly AutorizacaoAcessoService _service;

    public AutorizacaoAcessoController(AutorizacaoAcessoService service)
    {
        _service = service;
    }

    /// localiza a crianca pelo CPF, enviado no corpo para nao ficar em logs de URL. 
    [HttpPost("crianca/busca")]
    [Authorize(Roles = TiposUsuario.Profissional)]
    [EnableRateLimiting(LimiteDeBusca.Politica)]
    [ProducesResponseType(typeof(BuscaCriancaResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status404NotFound)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status429TooManyRequests)]
    public async Task<IActionResult> Buscar([FromBody] BuscaCriancaRequest request, CancellationToken cancellationToken)
    {
        var profissionalId = User.ObterUsuarioId();
        if (profissionalId is null)
        {
            return Unauthorized(RespostasDeAutenticacao.TokenInvalido);
        }

        var resultado = await _service.BuscarPorCpfAsync(request.Cpf, profissionalId, cancellationToken);

        return resultado.Status == StatusOperacaoAutorizacao.Ok
            ? Ok(resultado.Resposta)
            : Falha(resultado.Status);
    }

    /// profissional pede ao responsavel acesso aos dados da crianca. 
    [HttpPost("crianca/{criancaId}/autorizacao")]
    [Authorize(Roles = TiposUsuario.Profissional)]
    [ProducesResponseType(typeof(AutorizacaoAcessoResponse), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status404NotFound)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status409Conflict)]
    public async Task<IActionResult> Solicitar(string criancaId, CancellationToken cancellationToken)
    {
        var profissionalId = User.ObterUsuarioId();
        if (profissionalId is null)
        {
            return Unauthorized(RespostasDeAutenticacao.TokenInvalido);
        }

        var profissional = new ProfissionalSolicitante(
            profissionalId,
            User.ObterNome(),
            User.ObterCnes(),
            User.ObterEstabelecimento());

        var resultado = await _service.SolicitarAsync(criancaId, profissional, cancellationToken);
        if (resultado.Status != StatusOperacaoAutorizacao.Ok)
        {
            return Falha(resultado.Status);
        }

        var autorizacao = resultado.Resposta!;
        return CreatedAtAction(
            nameof(Consultar),
            new { criancaId = autorizacao.CriancaId, autorizacaoId = autorizacao.Id },
            autorizacao);
    }

    /// situacao da solicitacao, para o profissional solicitante ou o responsavel.
    [HttpGet("crianca/{criancaId}/autorizacao/{autorizacaoId}")]
    [ProducesResponseType(typeof(AutorizacaoAcessoResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Consultar(string criancaId, string autorizacaoId, CancellationToken cancellationToken)
    {
        var usuarioId = User.ObterUsuarioId();
        var tipoUsuario = User.ObterTipoUsuario();
        if (usuarioId is null || tipoUsuario is null)
        {
            return Unauthorized(RespostasDeAutenticacao.TokenInvalido);
        }

        var resultado = await _service.ConsultarAsync(criancaId, autorizacaoId, usuarioId, tipoUsuario, cancellationToken);

        return resultado.Status == StatusOperacaoAutorizacao.Ok
            ? Ok(resultado.Resposta)
            : Falha(resultado.Status);
    }

    /// solicitacoes feitas as criancas do responsavel autenticado.
    [HttpGet("responsavel/{responsavelId}/autorizacao")]
    [Authorize(Roles = TiposUsuario.Responsavel)]
    [ProducesResponseType(typeof(IReadOnlyList<SolicitacaoAcessoResponse>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> ListarDoResponsavel(
        string responsavelId,
        [FromQuery] string? status,
        CancellationToken cancellationToken)
    {
        var usuarioId = User.ObterUsuarioId();
        if (usuarioId is null)
        {
            return Unauthorized(RespostasDeAutenticacao.TokenInvalido);
        }

        var resultado = await _service.ListarDoResponsavelAsync(responsavelId, usuarioId, status, cancellationToken);

        return resultado.Status == StatusOperacaoAutorizacao.Ok
            ? Ok(resultado.Resposta)
            : Falha(resultado.Status);
    }

    /// situacao do acesso do profissional autenticado a cada crianca em que ele ja pediu acesso (painel web).
    [HttpGet("profissional/autorizacao")]
    [Authorize(Roles = TiposUsuario.Profissional)]
    [ProducesResponseType(typeof(IReadOnlyList<SolicitacaoDoProfissionalResponse>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status403Forbidden)]
    public async Task<IActionResult> ListarDoProfissional([FromQuery] string? status, CancellationToken cancellationToken)
    {
        var profissionalId = User.ObterUsuarioId();
        if (profissionalId is null)
        {
            return Unauthorized(RespostasDeAutenticacao.TokenInvalido);
        }

        var resultado = await _service.ListarDoProfissionalAsync(profissionalId, status, cancellationToken);

        return resultado.Status == StatusOperacaoAutorizacao.Ok
            ? Ok(resultado.Resposta)
            : Falha(resultado.Status);
    }

    /// o responsavel aprova (acesso liberado por 2 horas) ou nega a solicitacao.
    [HttpPatch("crianca/{criancaId}/autorizacao/{autorizacaoId}")]
    [Authorize(Roles = TiposUsuario.Responsavel)]
    [ProducesResponseType(typeof(AutorizacaoAcessoResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status404NotFound)]
    [ProducesResponseType(typeof(ErroResponse), StatusCodes.Status409Conflict)]
    public async Task<IActionResult> Responder(
        string criancaId,
        string autorizacaoId,
        [FromBody] ResponderAutorizacaoRequest request,
        CancellationToken cancellationToken)
    {
        var responsavelId = User.ObterUsuarioId();
        if (responsavelId is null)
        {
            return Unauthorized(RespostasDeAutenticacao.TokenInvalido);
        }

        var resultado = await _service.ResponderAsync(criancaId, autorizacaoId, responsavelId, request.Status, cancellationToken);

        return resultado.Status == StatusOperacaoAutorizacao.Ok
            ? Ok(resultado.Resposta)
            : Falha(resultado.Status);
    }

    private IActionResult Falha(StatusOperacaoAutorizacao status) => status switch
    {
        StatusOperacaoAutorizacao.CpfInvalido => BadRequest(new ErroResponse(
            "CPF_INVALIDO",
            "O CPF deve conter 11 digitos e possuir digito verificador valido.")),
        StatusOperacaoAutorizacao.StatusInvalido => BadRequest(new ErroResponse(
            "STATUS_INVALIDO",
            "Informe o status 'aprovado' ou 'negado'.")),
        StatusOperacaoAutorizacao.FiltroDeStatusInvalido => BadRequest(new ErroResponse(
            "STATUS_INVALIDO",
            "Filtre por pendente, aprovado, negado ou expirado.")),
        StatusOperacaoAutorizacao.CriancaNaoEncontrada => NotFound(new ErroResponse(
            "CRIANCA_NAO_ENCONTRADA",
            "Crianca nao encontrada.")),
        StatusOperacaoAutorizacao.SolicitacaoNaoEncontrada => NotFound(new ErroResponse(
            "SOLICITACAO_NAO_ENCONTRADA",
            "Solicitacao de acesso nao encontrada para esta crianca.")),
        StatusOperacaoAutorizacao.ResponsavelNaoEncontrado => NotFound(new ErroResponse(
            "RESPONSAVEL_NAO_ENCONTRADO",
            "Responsavel nao encontrado.")),
        StatusOperacaoAutorizacao.SolicitacaoPendente => Conflict(new ErroResponse(
            "SOLICITACAO_PENDENTE",
            "Ja existe uma solicitacao pendente para esta crianca.")),
        StatusOperacaoAutorizacao.AcessoJaConcedido => Conflict(new ErroResponse(
            "ACESSO_JA_CONCEDIDO",
            "O seu acesso a esta crianca ja foi aprovado e ainda esta valido.")),
        StatusOperacaoAutorizacao.SolicitacaoJaRespondida => Conflict(new ErroResponse(
            "SOLICITACAO_JA_RESPONDIDA",
            "Esta solicitacao ja foi respondida.")),
        StatusOperacaoAutorizacao.SolicitacaoExpirada => Conflict(new ErroResponse(
            "SOLICITACAO_EXPIRADA",
            "O prazo para responder a esta solicitacao terminou. O profissional pode solicitar novamente.")),
        _ => StatusCode(StatusCodes.Status403Forbidden, new ErroResponse(
            "ACESSO_NEGADO",
            "Voce nao possui permissao para esta operacao."))
    };
}
