namespace ImuniKids.Backend.DTOs.Anexos;

public sealed class CriarAnexoRequest
{
    public string NomeArquivo { get; set; } = string.Empty;

    public string? DescricaoAnexo { get; set; }
}