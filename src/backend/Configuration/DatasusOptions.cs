namespace ImuniKids.Backend.Configuration;

public sealed class DatasusOptions
{
    public const string SectionName = "Datasus";

    public string CnesServicesBaseUrl { get; set; } = "https://cnes.datasus.gov.br/services/";

    public string DadosAbertosBaseUrl { get; set; } = "https://apidadosabertos.saude.gov.br/";

    public bool EnriquecerEstabelecimentos { get; set; } = true;
}
