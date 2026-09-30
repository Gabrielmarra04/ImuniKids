using System.Text.Json;
using ImuniKids.Backend.Clients;
using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models.Datasus;
using Microsoft.Extensions.Options;
using Polly.Timeout;

namespace ImuniKids.Backend.Services;

public sealed class ConsultaProfissionalService
{
    private readonly IDatasusCnesClient _datasusClient;
    private readonly CnsValidator _cnsValidator;
    private readonly CboMapper _cboMapper;
    private readonly DatasusOptions _options;
    private readonly ILogger<ConsultaProfissionalService> _logger;

    public ConsultaProfissionalService(
        IDatasusCnesClient datasusClient,
        CnsValidator cnsValidator,
        CboMapper cboMapper,
        IOptions<DatasusOptions> options,
        ILogger<ConsultaProfissionalService> logger)
    {
        _datasusClient = datasusClient;
        _cnsValidator = cnsValidator;
        _cboMapper = cboMapper;
        _options = options.Value;
        _logger = logger;
    }

    public async Task<ResultadoConsultaCns> ConsultarAsync(
        string? cns,
        CancellationToken cancellationToken,
        bool incluirSituacaoUnidades = true)
    {
        var numero = CnsValidator.Normalizar(cns);
        if (!_cnsValidator.EhValido(numero))
        {
            return ResultadoConsultaCns.CnsInvalido();
        }

        try
        {
            var profissionais = await _datasusClient.BuscarProfissionaisPorCnsAsync(numero!, cancellationToken);
            var profissional = profissionais.FirstOrDefault();
            if (profissional?.Id is null)
            {
                return ResultadoConsultaCns.NaoEncontrado();
            }

            var detalhe = await _datasusClient.BuscarDetalheProfissionalAsync(profissional.Id, cancellationToken);
            var vinculos = detalhe?.Vinculos ?? new List<VinculoCnes>();
            if (vinculos.Count == 0)
            {
                return ResultadoConsultaCns.SemVinculos();
            }

            var situacaoUnidades = await ObterSituacaoUnidadesAsync(vinculos, incluirSituacaoUnidades, cancellationToken);

            var resposta = new ConsultaCnsResponse
            {
                Nome = detalhe?.Nome ?? profissional.Nome,
                Cns = detalhe?.Cns ?? profissional.Cns ?? numero,
                ConsultadoEm = DateTimeOffset.UtcNow,
                Vinculos = vinculos.Select(vinculo => MapearVinculo(vinculo, situacaoUnidades)).ToList()
            };

            return ResultadoConsultaCns.Ok(resposta);
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException or TimeoutRejectedException or JsonException)
        {
            _logger.LogWarning(ex, "Falha ao consultar os servicos do DATASUS");
            return ResultadoConsultaCns.DatasusIndisponivel();
        }
    }

    private VinculoConsultaDto MapearVinculo(VinculoCnes vinculo, IReadOnlyDictionary<string, bool?> situacaoUnidades)
    {
        bool? unidadeAtiva = null;
        if (vinculo.Cnes is not null && situacaoUnidades.TryGetValue(vinculo.Cnes, out var ativa))
        {
            unidadeAtiva = ativa;
        }

        return new VinculoConsultaDto
        {
            Cnes = vinculo.Cnes,
            Estabelecimento = vinculo.NomeFantasia,
            Municipio = vinculo.Municipio,
            Uf = vinculo.Uf,
            Cbo = vinculo.Cbo,
            DescricaoCbo = vinculo.DescricaoCbo,
            Papel = _cboMapper.ObterPapel(vinculo.Cbo),
            Ativo = !string.Equals(vinculo.Existe, "1", StringComparison.Ordinal),
            UnidadeAtiva = unidadeAtiva,
            Sus = string.Equals(vinculo.Sus, "S", StringComparison.OrdinalIgnoreCase),
            TipoVinculo = vinculo.Vinculacao,
            SubtipoVinculo = vinculo.Vinculo,
            DetalhamentoVinculo = vinculo.SubVinculo,
            CargaHorariaAmbulatorial = vinculo.CargaHorariaAmbulatorial,
            CargaHorariaHospitalar = vinculo.CargaHorariaHospitalar,
            CargaHorariaOutros = vinculo.CargaHorariaOutros
        };
    }

    private async Task<IReadOnlyDictionary<string, bool?>> ObterSituacaoUnidadesAsync(
        IEnumerable<VinculoCnes> vinculos,
        bool incluirSituacaoUnidades,
        CancellationToken cancellationToken)
    {
        var situacoes = new Dictionary<string, bool?>(StringComparer.Ordinal);
        if (!incluirSituacaoUnidades || !_options.EnriquecerEstabelecimentos)
        {
            return situacoes;
        }

        var codigos = vinculos
            .Select(vinculo => vinculo.Cnes)
            .Where(cnes => !string.IsNullOrWhiteSpace(cnes))
            .Select(cnes => cnes!)
            .Distinct(StringComparer.Ordinal);

        var consultas = codigos.Select(async cnes =>
        {
            try
            {
                var estabelecimento = await _datasusClient.BuscarEstabelecimentoAsync(cnes, cancellationToken);
                var ativa = estabelecimento is null ? (bool?)null : string.IsNullOrEmpty(estabelecimento.MotivoDesabilitacao);
                return (Cnes: cnes, Ativa: ativa);
            }
            catch (Exception ex) when (!cancellationToken.IsCancellationRequested
                                       && ex is HttpRequestException or TaskCanceledException or TimeoutRejectedException or JsonException)
            {
                return (Cnes: cnes, Ativa: (bool?)null);
            }
        });

        foreach (var consulta in await Task.WhenAll(consultas))
        {
            situacoes[consulta.Cnes] = consulta.Ativa;
        }

        return situacoes;
    }
}
