
using ImuniKids.Backend.DTOs.Anexos;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using MongoDB.Bson;

namespace ImuniKids.Backend.Services;

/// RF-112: anexos da crianca. 
public sealed class AnexoService
{
    private readonly ICriancaRepository _criancas;
    private readonly IAnexoArquivoService _arquivos;
    private readonly TimeProvider _relogio;

    private const long TamanhoMaximoArquivo = 10 * 1024 * 1024;

    public AnexoService(
        ICriancaRepository criancas,
        IAnexoArquivoService arquivos,
        TimeProvider relogio)
    {
        _criancas = criancas;
        _arquivos = arquivos;
        _relogio = relogio;
    }

    public async Task<ResultadoAnexo> EnviarAsync(
        string criancaId,
        EnviarAnexoRequest request,
        UsuarioAutenticado usuario,
        CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(criancaId, out _))
        {
            return ResultadoAnexo.IdInvalido();
        }

        var crianca = await _criancas.ObterPorIdAsync(
            criancaId,
            cancellationToken);

        if (crianca is null)
        {
            return ResultadoAnexo.CriancaNaoEncontrada();
        }

        var acesso = VerificarAcesso(crianca, usuario);

        if (acesso != StatusAcessoCrianca.Permitido)
        {
            return ResultadoAnexo.SemAcesso(acesso);
        }

        var arquivo = request.Arquivo;

        if (arquivo is null || arquivo.Length == 0)
        {
            return ResultadoAnexo.ArquivoVazio();
        }

        if (arquivo.Length > TamanhoMaximoArquivo)
        {
            return ResultadoAnexo.ArquivoMuitoGrande();
        }

        var extensao = Path.GetExtension(arquivo.FileName)
            .ToLowerInvariant();

        var tipoConteudoEsperado = extensao switch
        {
            ".pdf" => "application/pdf",
            ".jpg" or ".jpeg" => "image/jpeg",
            ".png" => "image/png",
            _ => null
        };

        if (tipoConteudoEsperado is null ||
            !string.Equals(
                arquivo.ContentType,
                tipoConteudoEsperado,
                StringComparison.OrdinalIgnoreCase))
        {
            return ResultadoAnexo.ArquivoInvalido();
        }

        var nomeArquivo = Path.GetFileName(arquivo.FileName);

        if (string.IsNullOrWhiteSpace(nomeArquivo))
        {
            return ResultadoAnexo.ArquivoInvalido();
        }

        await using var stream = arquivo.OpenReadStream();

        var arquivoGridFsId = await _arquivos.SalvarAsync(
            stream,
            nomeArquivo,
            cancellationToken);

        var anexo = new Anexo
        {
            NomeArquivo = nomeArquivo,
            DescricaoAnexo = request.DescricaoAnexo,
            ArquivoGridFsId = arquivoGridFsId,
            TipoConteudo = tipoConteudoEsperado,
            TamanhoBytes = arquivo.Length,
            EnviadoPor = usuario.Id
        };

        if (usuario.EhProfissional)
        {
            var origem = OrigemDaConsulta.Do(crianca, usuario.Id);
            anexo.ProfissionalNome = origem.ProfissionalNome;
            anexo.AutorizacaoId = origem.AutorizacaoId;
            anexo.Cnes = origem.Cnes;
            anexo.Estabelecimento = origem.Estabelecimento;
        }

        try
        {
            await _criancas.AdicionarAnexoAsync(
                criancaId,
                anexo,
                cancellationToken);
        }
        catch
        {
            await _arquivos.ExcluirAsync(
                arquivoGridFsId,
                CancellationToken.None);

            throw;
        }

        return ResultadoAnexo.Ok(anexo);
    }

    public async Task<ResultadoAnexo> BaixarAsync(
        string criancaId,
        string anexoId,
        UsuarioAutenticado usuario,
        CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(criancaId, out _))
        {
            return ResultadoAnexo.IdInvalido();
        }

        var crianca = await _criancas.ObterPorIdAsync(
            criancaId,
            cancellationToken);

        if (crianca is null)
        {
            return ResultadoAnexo.CriancaNaoEncontrada();
        }

        var acesso = VerificarAcesso(crianca, usuario);

        if (acesso != StatusAcessoCrianca.Permitido)
        {
            return ResultadoAnexo.SemAcesso(acesso);
        }

        var anexo = crianca.Anexos
            .FirstOrDefault(a => a.Id == anexoId);

        if (anexo is null ||
            string.IsNullOrWhiteSpace(anexo.ArquivoGridFsId))
        {
            return ResultadoAnexo.AnexoNaoEncontrado();
        }

        var conteudo = await _arquivos.ObterAsync(
            anexo.ArquivoGridFsId,
            cancellationToken);

        if (conteudo is null)
        {
            return ResultadoAnexo.AnexoNaoEncontrado();
        }

        return ResultadoAnexo.Ok(new BaixarAnexoResponse
        {
            NomeArquivo = anexo.NomeArquivo,
            TipoConteudo = anexo.TipoConteudo,
            Conteudo = conteudo
        });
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

        var crianca = await _criancas.ObterPorIdAsync(
            criancaId,
            cancellationToken);

        if (crianca is null)
        {
            return ResultadoAnexo.CriancaNaoEncontrada();
        }

        var acesso = VerificarAcesso(crianca, usuario);

        if (acesso != StatusAcessoCrianca.Permitido)
        {
            return ResultadoAnexo.SemAcesso(acesso);
        }

        return ResultadoAnexo.Ok(
            crianca.Anexos
                .OrderByDescending(a => a.DataUpload)
                .ToList());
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

        var crianca = await _criancas.ObterPorIdAsync(
            criancaId,
            cancellationToken);

        if (crianca is null)
        {
            return ResultadoAnexo.CriancaNaoEncontrada();
        }

        var acesso = VerificarAcesso(crianca, usuario);

        if (acesso != StatusAcessoCrianca.Permitido)
        {
            return ResultadoAnexo.SemAcesso(acesso);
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

        var crianca = await _criancas.ObterPorIdAsync(
            criancaId,
            cancellationToken);

        if (crianca is null)
        {
            return ResultadoAnexo.CriancaNaoEncontrada();
        }

        var acesso = VerificarAcesso(crianca, usuario);

        if (acesso != StatusAcessoCrianca.Permitido)
        {
            return ResultadoAnexo.SemAcesso(acesso);
        }

        var anexo = crianca.Anexos
            .FirstOrDefault(a => a.Id == anexoId);

        if (anexo is null)
        {
            return ResultadoAnexo.AnexoNaoEncontrado();
        }

        var removido = await _criancas.RemoverAnexoAsync(
            criancaId,
            anexoId,
            cancellationToken);

        if (!removido)
        {
            return ResultadoAnexo.AnexoNaoEncontrado();
        }

        if (!string.IsNullOrWhiteSpace(anexo.ArquivoGridFsId))
        {
            await _arquivos.ExcluirAsync(
                anexo.ArquivoGridFsId,
                cancellationToken);
        }

        return ResultadoAnexo.Ok(null);
    }

    private StatusAcessoCrianca VerificarAcesso(
        Crianca crianca,
        UsuarioAutenticado usuario) =>
        AcessoCriancaService.Avaliar(
            crianca,
            usuario.Id,
            usuario.Tipo,
            _relogio.GetUtcNow().UtcDateTime);
}
