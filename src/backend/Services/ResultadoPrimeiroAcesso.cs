using ImuniKids.Backend.DTOs;

namespace ImuniKids.Backend.Services;

public enum StatusPrimeiroAcesso
{
    Ok,
    CnsInvalido,
    DadosInvalidos,
    ProfissionalNaoEncontrado,
    CnesNaoVinculado,
    ContaJaExiste,
    DatasusIndisponivel
}

public sealed class ResultadoPrimeiroAcesso
{
    private ResultadoPrimeiroAcesso(StatusPrimeiroAcesso status, PrimeiroAcessoProfissionalResponse? resposta)
    {
        Status = status;
        Resposta = resposta;
    }

    public StatusPrimeiroAcesso Status { get; }

    public PrimeiroAcessoProfissionalResponse? Resposta { get; }

    public static ResultadoPrimeiroAcesso Ok(PrimeiroAcessoProfissionalResponse resposta) => new(StatusPrimeiroAcesso.Ok, resposta);

    public static ResultadoPrimeiroAcesso CnsInvalido() => new(StatusPrimeiroAcesso.CnsInvalido, null);

    public static ResultadoPrimeiroAcesso DadosInvalidos() => new(StatusPrimeiroAcesso.DadosInvalidos, null);

    public static ResultadoPrimeiroAcesso ProfissionalNaoEncontrado() => new(StatusPrimeiroAcesso.ProfissionalNaoEncontrado, null);

    public static ResultadoPrimeiroAcesso CnesNaoVinculado() => new(StatusPrimeiroAcesso.CnesNaoVinculado, null);

    public static ResultadoPrimeiroAcesso ContaJaExiste() => new(StatusPrimeiroAcesso.ContaJaExiste, null);

    public static ResultadoPrimeiroAcesso DatasusIndisponivel() => new(StatusPrimeiroAcesso.DatasusIndisponivel, null);
}
