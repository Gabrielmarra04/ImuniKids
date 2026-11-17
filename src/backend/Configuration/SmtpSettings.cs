namespace ImuniKids.Backend.Configuration;

/// <summary>
/// Servidor de e-mail usado nos alertas de campanha.
/// Usuário e senha nunca vão para o repositório: defina-os por variável de
/// ambiente (<c>Smtp__Usuario</c>, <c>Smtp__Senha</c>) ou user-secrets.
/// Sem credenciais, o envio de e-mail é ignorado e apenas registrado em log.
/// </summary>
public sealed class SmtpSettings
{
    public const string SectionName = "Smtp";

    public string Host { get; set; } = "smtp.gmail.com";

    public int Porta { get; set; } = 587;

    public string Usuario { get; set; } = string.Empty;

    public string Senha { get; set; } = string.Empty;

    public string RemetenteNome { get; set; } = "ImuniKids - Alerta Campanha";

    /// <summary>Endereço do remetente; quando vazio, usa <see cref="Usuario"/>.</summary>
    public string RemetenteEmail { get; set; } = string.Empty;

    public bool Configurado => !string.IsNullOrWhiteSpace(Usuario) && !string.IsNullOrWhiteSpace(Senha);
}
