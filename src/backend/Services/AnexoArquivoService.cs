using ImuniKids.Backend.Data;
using MongoDB.Bson;
using MongoDB.Driver.GridFS;

namespace ImuniKids.Backend.Services;

public sealed class AnexoArquivoService : IAnexoArquivoService
{
    private readonly MongoDbContext _context;

    public AnexoArquivoService(MongoDbContext context)
    {
        _context = context;
    }

    public async Task<string> SalvarAsync(
        Stream arquivo,
        string nomeArquivo,
        CancellationToken cancellationToken)
    {
        var arquivoId = await _context.Arquivos.UploadFromStreamAsync(
            nomeArquivo,
            arquivo,
            cancellationToken: cancellationToken);

        return arquivoId.ToString();
    }

    public async Task<byte[]?> ObterAsync(
        string arquivoGridFsId,
        CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(arquivoGridFsId, out var objectId))
        {
            return null;
        }

        try
        {
            return await _context.Arquivos.DownloadAsBytesAsync(
                objectId,
                cancellationToken: cancellationToken);
        }
        catch (GridFSFileNotFoundException)
        {
            return null;
        }
    }

    public async Task<bool> ExcluirAsync(
        string arquivoGridFsId,
        CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(arquivoGridFsId, out var objectId))
        {
            return false;
        }

        try
        {
            await _context.Arquivos.DeleteAsync(
                objectId,
                cancellationToken);

            return true;
        }
        catch (GridFSFileNotFoundException)
        {
            return false;
        }
    }
}