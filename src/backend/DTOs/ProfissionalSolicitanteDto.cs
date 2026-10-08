namespace ImuniKids.Backend.DTOs;

/// <summary>Quem pede o acesso: o responsavel ve o nome e a unidade de saude antes de aprovar.</summary>
public sealed class ProfissionalSolicitanteDto
{
    public string Id { get; init; } = string.Empty;

    public string? Nome { get; init; }

    public string? Estabelecimento { get; init; }
}
