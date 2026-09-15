using System.Text.Json.Serialization;

namespace ImuniKids.Backend.Models.Datasus;

public sealed class EstabelecimentoCnes
{
    [JsonPropertyName("codigo_cnes")]
    public int? CodigoCnes { get; init; }

    [JsonPropertyName("nome_fantasia")]
    public string? NomeFantasia { get; init; }

    [JsonPropertyName("nome_razao_social")]
    public string? RazaoSocial { get; init; }

    [JsonPropertyName("codigo_municipio")]
    public int? CodigoMunicipio { get; init; }

    [JsonPropertyName("codigo_uf")]
    public int? CodigoUf { get; init; }

    [JsonPropertyName("codigo_motivo_desabilitacao_estabelecimento")]
    public string? MotivoDesabilitacao { get; init; }

    [JsonPropertyName("data_atualizacao")]
    public string? DataAtualizacao { get; init; }
}
