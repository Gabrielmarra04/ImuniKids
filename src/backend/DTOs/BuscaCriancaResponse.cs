namespace ImuniKids.Backend.DTOs;

public sealed class BuscaCriancaResponse
{
    public string Id { get; init; } = string.Empty;

    public string NomeCompleto { get; init; } = string.Empty;

    public DateOnly DataNascimento { get; init; }

    public IReadOnlyList<ResponsavelNomeDto> Responsaveis { get; init; } = Array.Empty<ResponsavelNomeDto>();

    public AutorizacaoResumoDto? Autorizacao { get; init; }
}
