namespace ImuniKids.Backend.DTOs;

public sealed class SolicitarRecuperacaoSenhaRequest
{
    public string Email { get; set; } = string.Empty;
}

public sealed class ConfirmarRecuperacaoSenhaRequest
{
    public string Email { get; set; } = string.Empty;

    public string Codigo { get; set; } = string.Empty;

    public string NovaSenha { get; set; } = string.Empty;
}

public sealed class AlterarSenhaResponsavelRequest
{
    public string SenhaAtual { get; set; } = string.Empty;

    public string NovaSenha { get; set; } = string.Empty;
}
