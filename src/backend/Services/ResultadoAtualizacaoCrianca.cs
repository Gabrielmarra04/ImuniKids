using ImuniKids.Backend.DTOs;

namespace ImuniKids.Backend.Services;

public enum StatusAtualizacaoCrianca
{
    Ok,
    DadosInvalidos,
    CpfInvalido,
    CpfJaCadastrado,
    CriancaNaoEncontrada,
    SemPermissao
}

public sealed class ResultadoAtualizacaoCrianca
{
    private ResultadoAtualizacaoCrianca(StatusAtualizacaoCrianca status, CriancaResponse? resposta)
    {
        Status = status;
        Resposta = resposta;
    }

    public StatusAtualizacaoCrianca Status { get; }

    public CriancaResponse? Resposta { get; }

    public static ResultadoAtualizacaoCrianca Ok(CriancaResponse resposta) =>
        new(StatusAtualizacaoCrianca.Ok, resposta);

    public static ResultadoAtualizacaoCrianca DadosInvalidos() =>
        new(StatusAtualizacaoCrianca.DadosInvalidos, null);

    public static ResultadoAtualizacaoCrianca CpfInvalido() =>
        new(StatusAtualizacaoCrianca.CpfInvalido, null);

    public static ResultadoAtualizacaoCrianca CpfJaCadastrado() =>
        new(StatusAtualizacaoCrianca.CpfJaCadastrado, null);

    public static ResultadoAtualizacaoCrianca CriancaNaoEncontrada() =>
        new(StatusAtualizacaoCrianca.CriancaNaoEncontrada, null);

    public static ResultadoAtualizacaoCrianca SemPermissao() =>
        new(StatusAtualizacaoCrianca.SemPermissao, null);
}
