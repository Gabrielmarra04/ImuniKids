using System.Text.Json.Serialization;

namespace ImuniKids.Backend.Models.Datasus;

public sealed class ProfissionalCnes
{
    [JsonPropertyName("id")]
    public string? Id { get; init; }

    [JsonPropertyName("nome")]
    public string? Nome { get; init; }

    [JsonPropertyName("cns")]
    public string? Cns { get; init; }

    [JsonPropertyName("sexo")]
    public string? Sexo { get; init; }
}
