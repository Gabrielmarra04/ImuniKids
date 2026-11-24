namespace ImuniKids.Backend.DTOs;

/// Uma consulta do historico da crianca (RF-119)
public sealed class ConsultaHistoricoResponse
{
    public DateOnly Data { get; init; }

    public DateTime? LiberadoEm { get; init; }

    public int IdadeMeses { get; init; }

    public ProfissionalResumoDto Profissional { get; init; } = new();

    public string? Cnes { get; init; }

    public string? Estabelecimento { get; init; }

    public IReadOnlyList<VacinaDaConsultaDto> Vacinas { get; init; } = Array.Empty<VacinaDaConsultaDto>();

    public CrescimentoDaConsultaDto? Crescimento { get; init; }

    public IReadOnlyList<MarcoDaConsultaDto> Marcos { get; init; } = Array.Empty<MarcoDaConsultaDto>();

    public IReadOnlyList<AnexoDaConsultaDto> Anexos { get; init; } = Array.Empty<AnexoDaConsultaDto>();
}

public sealed class VacinaDaConsultaDto
{
    public string Id { get; init; } = string.Empty;

    public string Vacina { get; init; } = string.Empty;

    public string Dose { get; init; } = string.Empty;

    public string Lote { get; init; } = string.Empty;
}

public sealed class CrescimentoDaConsultaDto
{
    public string Id { get; init; } = string.Empty;

    public double Peso { get; init; }

    public double Altura { get; init; }

    public double PerimetroCefalico { get; init; }

    public double? Imc { get; init; }
}

public sealed class MarcoDaConsultaDto
{
    public string Id { get; init; } = string.Empty;

    public string FaixaEtaria { get; init; } = string.Empty;

    public int Atingidos { get; init; }

    public int Total { get; init; }

    public IReadOnlyList<string> NaoAtingidos { get; init; } = Array.Empty<string>();

    public string? Observacoes { get; init; }
}

public sealed class AnexoDaConsultaDto
{
    public string Id { get; init; } = string.Empty;

    public string NomeArquivo { get; init; } = string.Empty;

    public string? DescricaoAnexo { get; init; }

    public string TipoConteudo { get; init; } = string.Empty;

    public long TamanhoBytes { get; init; }
}
