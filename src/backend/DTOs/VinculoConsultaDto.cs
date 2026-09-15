namespace ImuniKids.Backend.DTOs;

public sealed class VinculoConsultaDto
{
    public string? Cnes { get; init; }

    public string? Estabelecimento { get; init; }

    public string? Municipio { get; init; }

    public string? Uf { get; init; }

    public string? Cbo { get; init; }

    public string? DescricaoCbo { get; init; }

    public string Papel { get; init; } = "nao_identificado";

    public bool Ativo { get; init; }

    public bool? UnidadeAtiva { get; init; }

    public bool Sus { get; init; }

    public string? TipoVinculo { get; init; }

    public string? SubtipoVinculo { get; init; }

    public string? DetalhamentoVinculo { get; init; }

    public int CargaHorariaAmbulatorial { get; init; }

    public int CargaHorariaHospitalar { get; init; }

    public int CargaHorariaOutros { get; init; }
}
