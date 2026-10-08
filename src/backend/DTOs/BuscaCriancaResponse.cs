namespace ImuniKids.Backend.DTOs;

/// <summary>Endpoint 10: somente dados de identificacao da crianca, nunca dados de saude, CPF, sexo ou alergia.</summary>
public sealed class BuscaCriancaResponse
{
    public string Id { get; init; } = string.Empty;

    public string NomeCompleto { get; init; } = string.Empty;

    public DateOnly DataNascimento { get; init; }

    public IReadOnlyList<ResponsavelResumoDto> Responsaveis { get; init; } = Array.Empty<ResponsavelResumoDto>();

    /// <summary>Solicitacao mais recente do profissional autenticado para esta crianca; nula se ele nunca solicitou.</summary>
    public AutorizacaoResumoDto? Autorizacao { get; init; }
}
