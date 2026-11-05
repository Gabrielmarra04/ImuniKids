namespace ImuniKids.Backend.Services;

public interface IAnexoArquivoService
{
    Task<string> SalvarAsync(
        Stream arquivo,
        string nomeArquivo,
        CancellationToken cancellationToken);

    Task<byte[]?> ObterAsync(
        string arquivoGridFsId,
        CancellationToken cancellationToken);

    Task<bool> ExcluirAsync(
        string arquivoGridFsId,
        CancellationToken cancellationToken);
}