using ImuniKids.Backend.Services;

namespace ImuniKids.Backend.Tests.Suporte;

internal sealed class AnexoArquivoServiceFake : IAnexoArquivoService
{
    private readonly Dictionary<string, byte[]> _arquivos = new();

    public Task<string> SalvarAsync(
        Stream arquivo,
        string nomeArquivo,
        CancellationToken cancellationToken)
    {
        var id = Guid.NewGuid().ToString("N")[..24];

        using var memoria = new MemoryStream();
        arquivo.CopyTo(memoria);

        _arquivos[id] = memoria.ToArray();

        return Task.FromResult(id);
    }

    public Task<byte[]?> ObterAsync(
        string arquivoGridFsId,
        CancellationToken cancellationToken)
    {
        _arquivos.TryGetValue(arquivoGridFsId, out var conteudo);
        return Task.FromResult(conteudo);
    }

    public Task<bool> ExcluirAsync(
        string arquivoGridFsId,
        CancellationToken cancellationToken)
    {
        return Task.FromResult(_arquivos.Remove(arquivoGridFsId));
    }
}