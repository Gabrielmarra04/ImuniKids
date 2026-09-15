using System.Text.Json.Serialization;

namespace ImuniKids.Backend.Models.Datasus;

public sealed class VinculoCnes
{
    [JsonPropertyName("cnes")]
    public string? Cnes { get; init; }

    [JsonPropertyName("noFant")]
    public string? NomeFantasia { get; init; }

    [JsonPropertyName("cbo")]
    public string? Cbo { get; init; }

    [JsonPropertyName("dsCbo")]
    public string? DescricaoCbo { get; init; }

    [JsonPropertyName("coMun")]
    public string? CodigoMunicipio { get; init; }

    [JsonPropertyName("noMun")]
    public string? Municipio { get; init; }

    [JsonPropertyName("estado")]
    public string? Uf { get; init; }

    [JsonPropertyName("cnpj")]
    public string? Cnpj { get; init; }

    [JsonPropertyName("natJur")]
    public string? NaturezaJuridica { get; init; }

    [JsonPropertyName("dsNatJur")]
    public string? DescricaoNaturezaJuridica { get; init; }

    [JsonPropertyName("tpGestao")]
    public string? TipoGestao { get; init; }

    [JsonPropertyName("tpSusNaoSus")]
    public string? Sus { get; init; }

    [JsonPropertyName("vinculacao")]
    public string? Vinculacao { get; init; }

    [JsonPropertyName("vinculo")]
    public string? Vinculo { get; init; }

    [JsonPropertyName("subVinculo")]
    public string? SubVinculo { get; init; }

    [JsonPropertyName("chOutros")]
    public int CargaHorariaOutros { get; init; }

    [JsonPropertyName("chAmb")]
    public int CargaHorariaAmbulatorial { get; init; }

    [JsonPropertyName("chHosp")]
    public int CargaHorariaHospitalar { get; init; }

    [JsonPropertyName("existe")]
    public string? Existe { get; init; }

    [JsonPropertyName("tpRes")]
    public string? Residente { get; init; }

    [JsonPropertyName("tpPre")]
    public string? Preceptor { get; init; }
}
