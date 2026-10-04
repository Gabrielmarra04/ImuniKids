using System.ComponentModel.DataAnnotations;

namespace ImuniKids.Backend.DTOs;

public sealed class RegistrarVacinacaoRequest
{
    [Required(ErrorMessage = "O campo vacina é obrigatório.")]
    public string Vacina { get; set; } = string.Empty;

    [Required(ErrorMessage = "A data de aplicação é obrigatória.")]
    public DateOnly DataAplicacao { get; set; }

    [Required(ErrorMessage = "O lote é obrigatório.")]
    public string Lote { get; set; } = string.Empty;

    [Required(ErrorMessage = "A dose é obrigatória.")]
    public string Dose { get; set; } = string.Empty;
}