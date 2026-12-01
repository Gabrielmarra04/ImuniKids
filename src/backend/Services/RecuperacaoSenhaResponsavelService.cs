using System.Globalization;
using System.Security.Cryptography;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using BCryptHasher = BCrypt.Net.BCrypt;

namespace ImuniKids.Backend.Services;

/// Recuperacao de senha do responsavel pela tela de login, responsavel informa o e-mail e recebe um codigo de 6 digitos por e-mail, que deve ser informado junto com a nova senha.
public sealed class RecuperacaoSenhaResponsavelService
{
    public const int TamanhoCodigo = 6;
    public const int MaximoTentativas = 5;
    public static readonly TimeSpan Validade = TimeSpan.FromMinutes(15);

    public static readonly TimeSpan IntervaloEntreEnvios = TimeSpan.FromSeconds(60);

    private const int CustoHashCodigo = 10;

    private readonly IUsuarioService _usuarios;
    private readonly ICodigoRecuperacaoSenhaRepository _codigos;
    private readonly IEmailService _email;
    private readonly TimeProvider _relogio;
    private readonly IHostEnvironment _ambiente;
    private readonly ILogger<RecuperacaoSenhaResponsavelService> _logger;

    public RecuperacaoSenhaResponsavelService(
        IUsuarioService usuarios,
        ICodigoRecuperacaoSenhaRepository codigos,
        IEmailService email,
        TimeProvider relogio,
        IHostEnvironment ambiente,
        ILogger<RecuperacaoSenhaResponsavelService> logger)
    {
        _usuarios = usuarios;
        _codigos = codigos;
        _email = email;
        _relogio = relogio;
        _ambiente = ambiente;
        _logger = logger;
    }

    public async Task<ResultadoRecuperacaoSenhaResponsavel> SolicitarAsync(
        SolicitarRecuperacaoSenhaRequest request,
        CancellationToken cancellationToken)
    {
        var email = AuthResponsavelService.NormalizarEmail(request.Email);
        if (email is null)
        {
            return ResultadoRecuperacaoSenhaResponsavel.DadosInvalidos();
        }

        var usuario = await _usuarios.ObterPorEmailAsync(email, cancellationToken);
        if (usuario is null)
        {
            return ResultadoRecuperacaoSenhaResponsavel.Ok();
        }

        var agora = _relogio.GetUtcNow().UtcDateTime;

        var anterior = await _codigos.ObterAsync(usuario.Id!, cancellationToken);
        if (anterior is not null && anterior.ExpiraEm > agora && agora - anterior.CriadoEm < IntervaloEntreEnvios)
        {
            return ResultadoRecuperacaoSenhaResponsavel.Ok();
        }

        var codigo = GerarCodigo();

        await _codigos.SalvarAsync(new CodigoRecuperacaoSenha
        {
            UsuarioId = usuario.Id!,
            CodigoHash = BCryptHasher.HashPassword(codigo, CustoHashCodigo),
            CriadoEm = agora,
            ExpiraEm = agora + Validade,
            Tentativas = 0
        }, cancellationToken);

        var enviado = await _email.EnviarAsync(MontarEmail(usuario, codigo), cancellationToken);

        if (!enviado && _ambiente.IsDevelopment())
        {
            _logger.LogWarning(
                "[DEV] E-mail nao enviado. Codigo de recuperacao de senha de {Email}: {Codigo}",
                email,
                codigo);
        }

        return ResultadoRecuperacaoSenhaResponsavel.Ok();
    }

    public async Task<ResultadoRecuperacaoSenhaResponsavel> ConfirmarAsync(
        ConfirmarRecuperacaoSenhaRequest request,
        CancellationToken cancellationToken)
    {
        var email = AuthResponsavelService.NormalizarEmail(request.Email);
        var codigo = request.Codigo?.Trim();

        if (email is null
            || codigo is null
            || codigo.Length != TamanhoCodigo
            || !codigo.All(char.IsAsciiDigit)
            || string.IsNullOrWhiteSpace(request.NovaSenha)
            || request.NovaSenha.Length < AuthResponsavelService.TamanhoMinimoSenha)
        {
            return ResultadoRecuperacaoSenhaResponsavel.DadosInvalidos();
        }

        var usuario = await _usuarios.ObterPorEmailAsync(email, cancellationToken);
        if (usuario is null)
        {
            return ResultadoRecuperacaoSenhaResponsavel.CodigoInvalido();
        }

        var agora = _relogio.GetUtcNow().UtcDateTime;

        var registro = await _codigos.RegistrarTentativaAsync(usuario.Id!, agora, MaximoTentativas, cancellationToken);
        if (registro is null || !BCryptHasher.Verify(codigo, registro.CodigoHash))
        {
            return ResultadoRecuperacaoSenhaResponsavel.CodigoInvalido();
        }

        var atualizada = await _usuarios.AtualizarSenhaAsync(usuario.Id!, request.NovaSenha, cancellationToken);

        // Codigo de uso unico.
        await _codigos.RemoverAsync(usuario.Id!, cancellationToken);

        return atualizada
            ? ResultadoRecuperacaoSenhaResponsavel.Ok()
            : ResultadoRecuperacaoSenhaResponsavel.CodigoInvalido();
    }

    private static string GerarCodigo() =>
        RandomNumberGenerator.GetInt32(0, 1_000_000).ToString("D6", CultureInfo.InvariantCulture);

    private static MensagemEmail MontarEmail(Usuario usuario, string codigo) => new(
        usuario.Email,
        "ImuniKids - Código para redefinir sua senha",
        $"""
        Olá, {usuario.NomeCompleto}!

        Recebemos um pedido para redefinir a senha da sua conta no ImuniKids.

        Seu código de verificação é: {codigo}

        Digite este código no aplicativo para escolher uma nova senha. Ele vale por {Validade.TotalMinutes:0} minutos e só pode ser usado uma vez.

        Se você não pediu a troca de senha, ignore este e-mail: sua senha atual continua valendo.

        Equipe ImuniKids
        """,
        "ImuniKids");
}
