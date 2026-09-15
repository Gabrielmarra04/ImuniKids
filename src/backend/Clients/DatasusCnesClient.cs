using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;
using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.Models.Datasus;
using Microsoft.Extensions.Options;

namespace ImuniKids.Backend.Clients;

public sealed class DatasusCnesClient : IDatasusCnesClient
{
    private static readonly Uri PortalReferer = new("https://cnes.datasus.gov.br/pages/profissionais/consulta.jsp");

    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true,
        NumberHandling = JsonNumberHandling.AllowReadingFromString
    };

    private readonly HttpClient _httpClient;
    private readonly DatasusOptions _options;

    public DatasusCnesClient(HttpClient httpClient, IOptions<DatasusOptions> options)
    {
        _httpClient = httpClient;
        _options = options.Value;
    }

    public async Task<IReadOnlyList<ProfissionalCnes>> BuscarProfissionaisPorCnsAsync(string cns, CancellationToken cancellationToken)
    {
        var url = new Uri(new Uri(_options.CnesServicesBaseUrl, UriKind.Absolute), $"profissionais?cns={Uri.EscapeDataString(cns)}");
        using var request = new HttpRequestMessage(HttpMethod.Get, url);
        request.Headers.Referrer = PortalReferer;

        using var response = await _httpClient.SendAsync(request, cancellationToken);
        response.EnsureSuccessStatusCode();

        var profissionais = await response.Content.ReadFromJsonAsync<List<ProfissionalCnes>>(JsonOptions, cancellationToken);
        return profissionais ?? new List<ProfissionalCnes>();
    }

    public async Task<ProfissionalCnesDetalhe?> BuscarDetalheProfissionalAsync(string id, CancellationToken cancellationToken)
    {
        var url = new Uri(new Uri(_options.CnesServicesBaseUrl, UriKind.Absolute), $"profissionais/{Uri.EscapeDataString(id)}");
        using var request = new HttpRequestMessage(HttpMethod.Get, url);
        request.Headers.Referrer = PortalReferer;

        using var response = await _httpClient.SendAsync(request, cancellationToken);
        response.EnsureSuccessStatusCode();

        return await response.Content.ReadFromJsonAsync<ProfissionalCnesDetalhe>(JsonOptions, cancellationToken);
    }

    public async Task<EstabelecimentoCnes?> BuscarEstabelecimentoAsync(string cnes, CancellationToken cancellationToken)
    {
        if (!int.TryParse(cnes, out var codigo))
        {
            return null;
        }

        var url = new Uri(new Uri(_options.DadosAbertosBaseUrl, UriKind.Absolute), $"cnes/estabelecimentos/{codigo}");
        using var response = await _httpClient.GetAsync(url, cancellationToken);

        if (response.StatusCode == HttpStatusCode.NotFound)
        {
            return null;
        }

        response.EnsureSuccessStatusCode();

        return await response.Content.ReadFromJsonAsync<EstabelecimentoCnes>(JsonOptions, cancellationToken);
    }
}
