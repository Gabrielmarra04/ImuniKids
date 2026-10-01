namespace ImuniKids.Backend.DTOs;

public sealed class CrescimentoItemResponse
{
    public string Id { get; init; } = string.Empty;

    public DateOnly DataConsulta { get; init; }

    /// <summary>Idade da crianca, em meses completos, na data da consulta.</summary>
    public int IdadeMeses { get; init; }

    /// <summary>Peso em kg.</summary>
    public double Peso { get; init; }

    /// <summary>Altura em cm.</summary>
    public double Altura { get; init; }

    /// <summary>Perimetro cefalico em cm.</summary>
    public double PerimetroCefalico { get; init; }

    /// <summary>IMC (kg/m2). Nulo quando peso ou altura nao foram informados.</summary>
    public double? Imc { get; init; }
}