using ImuniKids.Backend.DTOs;

namespace ImuniKids.Backend.Services;

public enum StatusCadastroCrianca
{
    Ok,
    DadosInvalidos,
    CpfInvalido,
    CpfJaCadastrado
}

public sealed class ResultadoCadastroCrianca
{
    private ResultadoCadastroCrianca(StatusCadastroCrianca status, CriancaResponse? resposta)
    {
        Status = status;
        Resposta = resposta;
    }

    public StatusCadastroCrianca Status { get; }

    public CriancaResponse? Resposta { get; }

    public static ResultadoCadastroCrianca Ok(CriancaResponse resposta) => new(StatusCadastroCrianca.Ok, resposta);

    public static ResultadoCadastroCrianca DadosInvalidos() => new(StatusCadastroCrianca.DadosInvalidos, null);

    public static ResultadoCadastroCrianca CpfInvalido() => new(StatusCadastroCrianca.CpfInvalido, null);

    public static ResultadoCadastroCrianca CpfJaCadastrado() => new(StatusCadastroCrianca.CpfJaCadastrado, null);
}
