namespace ImuniKids.Backend.Services;

public sealed record MensagemEmail(string Destinatario, string Assunto, string Corpo, string? RemetenteNome = null);

public interface IEmailService
{
    Task<bool> EnviarAsync(MensagemEmail mensagem, CancellationToken cancellationToken);
}
