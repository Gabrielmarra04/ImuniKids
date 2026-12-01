using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Services;

/// RF-117: o responsavel consulta e edita os dados do proprio perfil (nome, e-mail e telefone).
public sealed class PerfilResponsavelService
{
    private readonly IUsuarioService _usuarios;

    public PerfilResponsavelService(IUsuarioService usuarios)
    {
        _usuarios = usuarios;
    }

    public async Task<ResultadoPerfilResponsavel> ObterAsync(string responsavelId, CancellationToken cancellationToken)
    {
        var usuario = await _usuarios.ObterPorIdAsync(responsavelId, cancellationToken);

        return usuario is null || usuario.TipoUsuario != TiposUsuario.Responsavel
            ? ResultadoPerfilResponsavel.NaoEncontrado()
            : ResultadoPerfilResponsavel.Ok(ParaResposta(usuario));
    }

    public async Task<ResultadoPerfilResponsavel> AtualizarAsync(
        string responsavelId,
        AtualizarPerfilResponsavelRequest request,
        CancellationToken cancellationToken)
    {
        var nome = request.NomeCompleto?.Trim();
        if (string.IsNullOrEmpty(nome)
            || nome.Length < AuthResponsavelService.TamanhoMinimoNome
            || nome.Length > AuthResponsavelService.TamanhoMaximoNome)
        {
            return ResultadoPerfilResponsavel.DadosInvalidos();
        }

        var email = AuthResponsavelService.NormalizarEmail(request.Email);
        if (email is null)
        {
            return ResultadoPerfilResponsavel.DadosInvalidos();
        }

        var telefone = AuthResponsavelService.NormalizarTelefone(request.Telefone);
        if (telefone is null)
        {
            return ResultadoPerfilResponsavel.DadosInvalidos();
        }

        var usuario = await _usuarios.ObterPorIdAsync(responsavelId, cancellationToken);
        if (usuario is null || usuario.TipoUsuario != TiposUsuario.Responsavel)
        {
            return ResultadoPerfilResponsavel.NaoEncontrado();
        }

        var contaComEmail = await _usuarios.ObterPorEmailAsync(email, cancellationToken);
        if (contaComEmail is not null && contaComEmail.Id != responsavelId)
        {
            return ResultadoPerfilResponsavel.EmailJaCadastrado();
        }

        bool atualizado;
        try
        {
            atualizado = await _usuarios.AtualizarPerfilAsync(responsavelId, nome, email, telefone, cancellationToken);
        }
        catch (EmailJaCadastradoException)
        {
            // Outra requisicao gravou o mesmo e-mail entre a verificacao e a gravacao.
            return ResultadoPerfilResponsavel.EmailJaCadastrado();
        }

        if (!atualizado)
        {
            return ResultadoPerfilResponsavel.NaoEncontrado();
        }

        usuario.NomeCompleto = nome;
        usuario.Email = email;
        usuario.Telefone = telefone;

        return ResultadoPerfilResponsavel.Ok(ParaResposta(usuario));
    }

    public async Task<ResultadoPerfilResponsavel> AlterarSenhaAsync(
        string responsavelId,
        AlterarSenhaResponsavelRequest request,
        CancellationToken cancellationToken)
    {
        if (string.IsNullOrEmpty(request.SenhaAtual)
            || string.IsNullOrWhiteSpace(request.NovaSenha)
            || request.NovaSenha.Length < AuthResponsavelService.TamanhoMinimoSenha)
        {
            return ResultadoPerfilResponsavel.DadosInvalidos();
        }

        var usuario = await _usuarios.ObterPorIdAsync(responsavelId, cancellationToken);
        if (usuario is null || usuario.TipoUsuario != TiposUsuario.Responsavel)
        {
            return ResultadoPerfilResponsavel.NaoEncontrado();
        }

        if (!_usuarios.VerificarSenha(usuario, request.SenhaAtual))
        {
            return ResultadoPerfilResponsavel.SenhaAtualIncorreta();
        }

        var atualizada = await _usuarios.AtualizarSenhaAsync(responsavelId, request.NovaSenha, cancellationToken);

        return atualizada
            ? ResultadoPerfilResponsavel.SenhaAlterada()
            : ResultadoPerfilResponsavel.NaoEncontrado();
    }

    private static PerfilResponsavelResponse ParaResposta(Usuario usuario) => new()
    {
        Id = usuario.Id!,
        NomeCompleto = usuario.NomeCompleto,
        Cpf = usuario.Cpf,
        Parentesco = usuario.Parentesco,
        Email = usuario.Email,
        Telefone = usuario.Telefone,
        CriadoEm = usuario.CriadoEm
    };
}
