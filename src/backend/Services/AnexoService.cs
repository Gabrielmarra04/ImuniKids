using ImuniKids.Backend.DTOs.Anexos;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using MongoDB.Bson;

namespace ImuniKids.Backend.Services;

public sealed class AnexoService
{
    private readonly ICriancaRepository _criancas;

    public AnexoService(ICriancaRepository criancas)
    {
        _criancas = criancas;
    }

    public async Task<ResultadoAnexo> ListarAsync(
        string criancaId,
        UsuarioAutenticado usuario,
        CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(criancaId, out _))
        {
            return ResultadoAnexo.IdInvalido();
        }

        var crianca = await _criancas.ObterPorIdAsync(criancaId, cancellationToken);

        if (crianca is null)
        {
            return ResultadoAnexo.CriancaNaoEncontrada();
        }

        if (!TemAcesso(crianca, usuario))
        {
            return ResultadoAnexo.SemAcesso();
        }

        return ResultadoAnexo.Ok(
            crianca.Anexos
                .OrderByDescending(a => a.DataUpload)
                .ToList());
    }

    public async Task<ResultadoAnexo> AdicionarAsync(
        string criancaId,
        CriarAnexoRequest request,
        UsuarioAutenticado usuario,
        CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(criancaId, out _))
        {
            return ResultadoAnexo.IdInvalido();
        }

        var crianca = await _criancas.ObterPorIdAsync(criancaId, cancellationToken);

        if (crianca is null)
        {
            return ResultadoAnexo.CriancaNaoEncontrada();
        }

        if (!TemAcesso(crianca, usuario))
        {
            return ResultadoAnexo.SemAcesso();
        }

        var anexo = new Anexo
        {
            NomeArquivo = request.NomeArquivo,
            DescricaoAnexo = request.DescricaoAnexo,
            EnviadoPor = usuario.Id
        };

        await _criancas.AdicionarAnexoAsync(
            criancaId,
            anexo,
            cancellationToken);

        return ResultadoAnexo.Ok(anexo);
    }

    public async Task<ResultadoAnexo> AtualizarAsync(
        string criancaId,
        string anexoId,
        CriarAnexoRequest request,
        UsuarioAutenticado usuario,
        CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(criancaId, out _))
        {
            return ResultadoAnexo.IdInvalido();
        }

        var crianca = await _criancas.ObterPorIdAsync(criancaId, cancellationToken);

        if (crianca is null)
        {
            return ResultadoAnexo.CriancaNaoEncontrada();
        }

        if (!TemAcesso(crianca, usuario))
        {
            return ResultadoAnexo.SemAcesso();
        }

        var anexo = crianca.Anexos
            .FirstOrDefault(a => a.Id == anexoId);

        if (anexo is null)
        {
            return ResultadoAnexo.AnexoNaoEncontrado();
        }

        anexo.NomeArquivo = request.NomeArquivo;
        anexo.DescricaoAnexo = request.DescricaoAnexo;

        var atualizado = await _criancas.AtualizarAnexoAsync(
            criancaId,
            anexoId,
            anexo,
            cancellationToken);

        return atualizado
            ? ResultadoAnexo.Ok(anexo)
            : ResultadoAnexo.AnexoNaoEncontrado();
    }

    public async Task<ResultadoAnexo> RemoverAsync(
        string criancaId,
        string anexoId,
        UsuarioAutenticado usuario,
        CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(criancaId, out _))
        {
            return ResultadoAnexo.IdInvalido();
        }

        var crianca = await _criancas.ObterPorIdAsync(criancaId, cancellationToken);

        if (crianca is null)
        {
            return ResultadoAnexo.CriancaNaoEncontrada();
        }

        if (!TemAcesso(crianca, usuario))
        {
            return ResultadoAnexo.SemAcesso();
        }

        var removido = await _criancas.RemoverAnexoAsync(
            criancaId,
            anexoId,
            cancellationToken);

        return removido
            ? ResultadoAnexo.Ok(null)
            : ResultadoAnexo.AnexoNaoEncontrado();
    }

    private static bool TemAcesso(
        Crianca crianca,
        UsuarioAutenticado usuario)
    {
        if (usuario.EhResponsavel)
        {
            return crianca.Responsaveis.Contains(usuario.Id);
        }

        if (!usuario.EhProfissional)
        {
            return false;
        }

        var autorizacao = crianca.AutorizacoesAcesso
            .Where(a => a.ProfissionalId == usuario.Id)
            .OrderByDescending(a => a.DataSolicitacao)
            .FirstOrDefault();

        return autorizacao is not null &&
               autorizacao.Status == StatusAutorizacao.Aprovado &&
               autorizacao.DataExpiracao.HasValue &&
               autorizacao.DataExpiracao.Value > DateTime.UtcNow;
    }
}