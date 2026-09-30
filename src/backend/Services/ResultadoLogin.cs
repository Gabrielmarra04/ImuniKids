using ImuniKids.Backend.DTOs;

namespace ImuniKids.Backend.Services;

public enum StatusLogin
{
    Ok,
    CnsInvalido,
    DadosInvalidos,
    CredenciaisInvalidas,
    ProfissionalNaoEncontrado,
    CnesNaoVinculado,
    DatasusIndisponivel
}

public sealed class ResultadoLogin
{
    private ResultadoLogin(StatusLogin status, LoginResponse? resposta)
    {
        Status = status;
        Resposta = resposta;
    }

    public StatusLogin Status { get; }

    public LoginResponse? Resposta { get; }

    public static ResultadoLogin Ok(LoginResponse resposta) => new(StatusLogin.Ok, resposta);

    public static ResultadoLogin CnsInvalido() => new(StatusLogin.CnsInvalido, null);

    public static ResultadoLogin DadosInvalidos() => new(StatusLogin.DadosInvalidos, null);

    public static ResultadoLogin CredenciaisInvalidas() => new(StatusLogin.CredenciaisInvalidas, null);

    public static ResultadoLogin ProfissionalNaoEncontrado() => new(StatusLogin.ProfissionalNaoEncontrado, null);

    public static ResultadoLogin CnesNaoVinculado() => new(StatusLogin.CnesNaoVinculado, null);

    public static ResultadoLogin DatasusIndisponivel() => new(StatusLogin.DatasusIndisponivel, null);
}
