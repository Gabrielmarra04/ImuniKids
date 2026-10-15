namespace ImuniKids.Backend.DTOs;

public sealed class BuscaCriancaRequest
{
    /// <summary>CPF da crianca, com ou sem mascara.</summary>
    public string? Cpf { get; set; }
}
