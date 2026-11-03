namespace ImuniKids.Backend.DTOs.Anexos;

public sealed class BaixarAnexoResponse
{
    public string NomeArquivo { get; set; } = string.Empty;

    public string TipoConteudo { get; set; } = string.Empty;

    public byte[] Conteudo { get; set; } = Array.Empty<byte>();
}