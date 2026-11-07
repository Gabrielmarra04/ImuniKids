using System.ComponentModel.DataAnnotations;

namespace ImuniKids.Backend.DTOs;

/// Corpo do POST de crescimento (RF-107)
public sealed class RegistrarCrescimentoRequest
{
    [Required(ErrorMessage = "A data da consulta e obrigatoria.")]
    public DateOnly? DataConsulta { get; set; }

    /// Peso em kg
    [Required(ErrorMessage = "O peso e obrigatorio.")]
    [Range(0.3, 200, ErrorMessage = "O peso deve estar entre 0,3 e 200 kg.")]
    public double? Peso { get; set; }

    /// Altura em cm
    [Required(ErrorMessage = "A altura e obrigatoria.")]
    [Range(20, 220, ErrorMessage = "A altura deve estar entre 20 e 220 cm.")]
    public double? Altura { get; set; }

    /// Perimetro cefalico em cm
    [Required(ErrorMessage = "O perimetro cefalico e obrigatorio.")]
    [Range(15, 70, ErrorMessage = "O perimetro cefalico deve estar entre 15 e 70 cm.")]
    public double? PerimetroCefalico { get; set; }
}