using System.Net.Mail;
using System.Security.Claims;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Services;

public sealed class AuthResponsavelService
{
    private const int TamanhoMinimoSenha = 6;
    internal const int TamanhoMinimoNome = 3;
    internal const int TamanhoMaximoNome = 120;
    private const int TamanhoMinimoParentesco = 3;
    private const int TamanhoMaximoParentesco = 40;

    private readonly IUsuarioService _usuarios;
    private readonly TokenService _tokenService;
    private readonly CpfValidator _cpfValidator;

    public AuthResponsavelService(IUsuarioService usuarios, TokenService tokenService, CpfValidator cpfValidator)
    {
        _usuarios = usuarios;
        _tokenService = tokenService;
        _cpfValidator = cpfValidator;
    }

    public async Task<ResultadoCadastroResponsavel> CadastrarAsync(
        CadastroResponsavelRequest request,
        CancellationToken cancellationToken)
    {
        var nome = request.NomeCompleto?.Trim();
        if (string.IsNullOrEmpty(nome) || nome.Length < TamanhoMinimoNome || nome.Length > TamanhoMaximoNome)
        {
            return ResultadoCadastroResponsavel.DadosInvalidos();
        }

        var parentesco = request.Parentesco?.Trim();
        if (string.IsNullOrEmpty(parentesco)
            || parentesco.Length < TamanhoMinimoParentesco
            || parentesco.Length > TamanhoMaximoParentesco)
        {
            return ResultadoCadastroResponsavel.DadosInvalidos();
        }

        var cpf = CpfValidator.Normalizar(request.Cpf);
        if (!_cpfValidator.EhValido(cpf))
        {
            return ResultadoCadastroResponsavel.CpfInvalido();
        }

        var telefone = NormalizarTelefone(request.Telefone);
        if (telefone is null)
        {
            return ResultadoCadastroResponsavel.DadosInvalidos();
        }

        var email = NormalizarEmail(request.Email);
        if (email is null || string.IsNullOrWhiteSpace(request.Senha) || request.Senha.Length < TamanhoMinimoSenha)
        {
            return ResultadoCadastroResponsavel.DadosInvalidos();
        }

        var contaComEmail = await _usuarios.ObterPorEmailAsync(email, cancellationToken);
        if (contaComEmail is not null)
        {
            return ResultadoCadastroResponsavel.EmailJaCadastrado();
        }

        var contaComCpf = await _usuarios.ObterPorCpfAsync(cpf!, cancellationToken);
        if (contaComCpf is not null)
        {
            return ResultadoCadastroResponsavel.CpfJaCadastrado();
        }

        Usuario usuario;
        try
        {
            usuario = await _usuarios.CriarAsync(nome, cpf!, parentesco, email, telefone, request.Senha, cancellationToken);
        }
        catch (EmailJaCadastradoException)
        {
            // Outra requisicao cadastrou o mesmo e-mail entre a verificacao e a gravacao.
            return ResultadoCadastroResponsavel.EmailJaCadastrado();
        }

        return ResultadoCadastroResponsavel.Ok(new CadastroResponsavelResponse
        {
            Id = usuario.Id!,
            NomeCompleto = usuario.NomeCompleto,
            Cpf = usuario.Cpf,
            Parentesco = usuario.Parentesco,
            Email = usuario.Email,
            Telefone = usuario.Telefone,
            CriadoEm = usuario.CriadoEm
        });
    }

    public async Task<ResultadoLoginResponsavel> LoginAsync(
        LoginResponsavelRequest request,
        CancellationToken cancellationToken)
    {
        var email = NormalizarEmail(request.Email);
        if (email is null || string.IsNullOrWhiteSpace(request.Senha))
        {
            return ResultadoLoginResponsavel.DadosInvalidos();
        }

        var usuario = await _usuarios.ObterPorEmailAsync(email, cancellationToken);
        if (usuario is null || !_usuarios.VerificarSenha(usuario, request.Senha))
        {
            return ResultadoLoginResponsavel.CredenciaisInvalidas();
        }

        var token = _tokenService.GerarToken(usuario.Id!, TiposUsuario.Responsavel, new[]
        {
            new Claim("nome", usuario.NomeCompleto)
        });

        return ResultadoLoginResponsavel.Ok(new LoginResponse
        {
            Token = token.Token,
            TipoUsuario = TiposUsuario.Responsavel,
            ExpiraEm = token.ExpiraEm.UtcDateTime
        });
    }

    public async Task<ResultadoRecuperacaoSenhaResponsavel> RecuperarSenhaAsync(
        RecuperarSenhaResponsavelRequest request,
        CancellationToken cancellationToken)
    {
        var email = NormalizarEmail(request.Email);

        if (email is null
            || string.IsNullOrWhiteSpace(request.NovaSenha)
            || request.NovaSenha.Length < TamanhoMinimoSenha)
        {
            return ResultadoRecuperacaoSenhaResponsavel.DadosInvalidos();
        }

        var usuario = await _usuarios.ObterPorEmailAsync(email, cancellationToken);

        if (usuario is null)
        {
            return ResultadoRecuperacaoSenhaResponsavel.ResponsavelNaoEncontrado();
        }

        var atualizada = await _usuarios.AtualizarSenhaAsync(
            usuario.Id!,
            request.NovaSenha,
            cancellationToken);

        if (!atualizada)
        {
            return ResultadoRecuperacaoSenhaResponsavel.ResponsavelNaoEncontrado();
        }

        return ResultadoRecuperacaoSenhaResponsavel.Ok();
    }

    internal static string? NormalizarTelefone(string? telefone)
    {
        if (string.IsNullOrWhiteSpace(telefone))
        {
            return null;
        }

        var digitos = new string(telefone.Where(char.IsDigit).ToArray());

        return digitos.Length is 10 or 11 ? digitos : null;
    }

    internal static string? NormalizarEmail(string? email)
    {
        if (string.IsNullOrWhiteSpace(email))
        {
            return null;
        }

        var normalizado = email.Trim().ToLowerInvariant();
        if (!MailAddress.TryCreate(normalizado, out var endereco) || endereco.Address != normalizado)
        {
            return null;
        }

        var posicaoArroba = normalizado.IndexOf('@');
        var dominio = normalizado[(posicaoArroba + 1)..];

        return dominio.Contains('.') ? normalizado : null;
    }
}
