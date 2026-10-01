using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Services;

public enum StatusAcessoCrianca
{
    Permitido,
    CriancaNaoEncontrada,
    SemPermissao
}

public sealed class ResultadoAcessoCrianca
{
    private ResultadoAcessoCrianca(StatusAcessoCrianca status, Crianca? crianca)
    {
        Status = status;
        Crianca = crianca;
    }

    public StatusAcessoCrianca Status { get; }

    public Crianca? Crianca { get; }

    public static ResultadoAcessoCrianca Permitido(Crianca crianca) => new(StatusAcessoCrianca.Permitido, crianca);

    public static ResultadoAcessoCrianca CriancaNaoEncontrada() => new(StatusAcessoCrianca.CriancaNaoEncontrada, null);

    public static ResultadoAcessoCrianca SemPermissao() => new(StatusAcessoCrianca.SemPermissao, null);
}
