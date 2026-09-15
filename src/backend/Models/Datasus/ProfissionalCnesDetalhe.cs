using System.Text.Json.Serialization;

namespace ImuniKids.Backend.Models.Datasus;

public sealed class ProfissionalCnesDetalhe
{
    [JsonPropertyName("nome")]
    public string? Nome { get; init; }

    [JsonPropertyName("cns")]
    public string? Cns { get; init; }

    [JsonPropertyName("sexo")]
    public string? Sexo { get; init; }

    [JsonPropertyName("cmptAtual")]
    public string? CompetenciaAtual { get; init; }

    [JsonPropertyName("vinculos")]
    public List<VinculoCnes> Vinculos { get; init; } = new();
}
