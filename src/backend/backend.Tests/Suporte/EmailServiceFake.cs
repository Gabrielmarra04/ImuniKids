using ImuniKids.Backend.Services;

namespace ImuniKids.Backend.Tests.Suporte;

internal sealed class EmailServiceFake : IEmailService
{
    internal List<MensagemEmail> Enviados { get; } = new();

    internal bool Falhar { get; set; }

    public Task<bool> EnviarAsync(MensagemEmail mensagem, CancellationToken cancellationToken)
    {
        if (Falhar)
        {
            return Task.FromResult(false);
        }

        Enviados.Add(mensagem);
        return Task.FromResult(true);
    }
}
