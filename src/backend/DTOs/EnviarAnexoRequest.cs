using Microsoft.AspNetCore.Http;

namespace ImuniKids.Backend.DTOs.Anexos;

public sealed class EnviarAnexoRequest
{
    public IFormFile Arquivo { get; set; } = null!;

    public string? DescricaoAnexo { get; set; }
}