namespace ImuniKids.Backend.Tests.Suporte;

/// <summary>Relogio controlado pelo teste: simula a passagem das 2 horas sem esperar.</summary>
internal sealed class RelogioFake : TimeProvider
{
    public RelogioFake(DateTimeOffset agora)
    {
        Agora = agora;
    }

    public DateTimeOffset Agora { get; set; }

    public override DateTimeOffset GetUtcNow() => Agora;

    public void Avancar(TimeSpan intervalo) => Agora += intervalo;
}
