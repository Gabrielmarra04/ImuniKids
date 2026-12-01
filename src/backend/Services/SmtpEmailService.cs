using ImuniKids.Backend.Configuration;
using MailKit.Net.Smtp;
using MailKit.Security;
using Microsoft.Extensions.Options;
using MimeKit;

namespace ImuniKids.Backend.Services;

public sealed class SmtpEmailService : IEmailService
{
    private readonly SmtpSettings _smtp;
    private readonly ILogger<SmtpEmailService> _logger;

    public SmtpEmailService(IOptions<SmtpSettings> smtp, ILogger<SmtpEmailService> logger)
    {
        _smtp = smtp.Value;
        _logger = logger;
    }

    public async Task<bool> EnviarAsync(MensagemEmail mensagem, CancellationToken cancellationToken)
    {
        if (!_smtp.Configurado)
        {
            _logger.LogWarning("SMTP nao configurado (Smtp:Usuario/Smtp:Senha); e-mail \"{Assunto}\" nao enviado.", mensagem.Assunto);
            return false;
        }

        if (string.IsNullOrWhiteSpace(mensagem.Destinatario))
        {
            _logger.LogWarning("E-mail \"{Assunto}\" sem destinatario; envio ignorado.", mensagem.Assunto);
            return false;
        }

        var remetente = string.IsNullOrWhiteSpace(_smtp.RemetenteEmail) ? _smtp.Usuario : _smtp.RemetenteEmail;

        var email = new MimeMessage();
        email.From.Add(new MailboxAddress(mensagem.RemetenteNome ?? _smtp.RemetenteNome, remetente));
        email.To.Add(new MailboxAddress(string.Empty, mensagem.Destinatario));
        email.Subject = mensagem.Assunto;
        email.Body = new TextPart("plain") { Text = mensagem.Corpo };

        using var client = new SmtpClient();
        try
        {
            await client.ConnectAsync(_smtp.Host, _smtp.Porta, SecureSocketOptions.StartTls, cancellationToken);
            await client.AuthenticateAsync(_smtp.Usuario, _smtp.Senha, cancellationToken);
            await client.SendAsync(email, cancellationToken);
            return true;
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            _logger.LogError(ex, "Erro ao enviar o e-mail \"{Assunto}\".", mensagem.Assunto);
            return false;
        }
        finally
        {
            if (client.IsConnected)
            {
                await client.DisconnectAsync(true, CancellationToken.None);
            }
        }
    }
}
