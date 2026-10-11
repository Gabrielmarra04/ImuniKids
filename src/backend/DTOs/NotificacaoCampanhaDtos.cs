using System.ComponentModel.DataAnnotations;
using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.DTOs;

public class HomeResponsavelDto
{
    public ResponsavelResumoDto Responsavel { get; set; } = new();
    public List<CriancaResumoHomeDto> Criancas { get; set; } = new();
    public int NotificacoesNaoLidas { get; set; }
}

public class ResponsavelResumoDto
{
    public string Id { get; set; } = string.Empty;
    public string Nome { get; set; } = string.Empty;
}

public class CriancaResumoHomeDto
{
    public string Id { get; set; } = string.Empty;
    public string NomeCompleto { get; set; } = string.Empty;
    public string DataNascimento { get; set; } = string.Empty;
    
    public string StatusVacinal { get; set; } = "Em dia";
}


public class NotificacaoResponseDto
{
    public string Id { get; set; } = string.Empty;
    public string CriancaId { get; set; } = string.Empty;
    public string NomeCrianca { get; set; } = string.Empty;
    public TipoNotificacao Tipo { get; set; } 
    public string Titulo { get; set; } = string.Empty;
    public string Mensagem { get; set; } = string.Empty;
    public DateTime Data { get; set; }
    public bool Lida { get; set; }
}

public class CriarAlertaCampanhaRequestDto
{
    [Required(ErrorMessage = "O nome da campanha e obrigatorio.")]
    [StringLength(200, MinimumLength = 3, ErrorMessage = "CampanhaVacina deve ter entre 3 e 200 caracteres.")]
    public string CampanhaVacina { get; set; } = string.Empty;

    [StringLength(100, ErrorMessage = "FaixaEtariaAlvo deve ter no maximo 100 caracteres.")]
    public string FaixaEtariaAlvo { get; set; } = string.Empty;

    [Required(ErrorMessage = "A data de envio e obrigatoria.")]
    public DateTime DataEnvio { get; set; }

    [Required(ErrorMessage = "O canal e obrigatorio.")]
    public TipoCanal Canal { get; set; }

    [Required(ErrorMessage = "A mensagem e obrigatoria.")]
    [StringLength(1000, MinimumLength = 10, ErrorMessage = "Mensagem deve ter entre 10 e 1000 caracteres.")]
    public string Mensagem { get; set; } = string.Empty;
}

public class AlertaCampanhaResponseDto
{
    public string Id { get; set; } = string.Empty;

    public string CampanhaVacina { get; set; } = string.Empty;

    public string FaixaEtariaAlvo { get; set; } = string.Empty;

    public DateTime DataEnvio { get; set; }

    public TipoCanal Canal { get; set; }

    public string Mensagem { get; set; } = string.Empty;

    public TipoStatusAlerta Status { get; set; }

    public string UnidadeSaudeNome { get; set; } = string.Empty;

    public int ResponsaveisNotificadosCount { get; set; }
}

public enum TipoCanal
{
    Todos,
    Email,
    PushNotification    
}
