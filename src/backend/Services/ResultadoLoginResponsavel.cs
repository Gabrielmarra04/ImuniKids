using ImuniKids.Backend.DTOs;

namespace ImuniKids.Backend.Services;

public enum StatusLoginResponsavel
{
    Ok,
    DadosInvalidos,
    CredenciaisInvalidas
}

public sealed class ResultadoLoginResponsavel
{
    private ResultadoLoginResponsavel(StatusLoginResponsavel status, LoginResponse? resposta)
    {
        Status = status;
        Resposta = resposta;
    }

    public StatusLoginResponsavel Status { get; }

    public LoginResponse? Resposta { get; }

    public static ResultadoLoginResponsavel Ok(LoginResponse resposta) => new(StatusLoginResponsavel.Ok, resposta);

    public static ResultadoLoginResponsavel DadosInvalidos() => new(StatusLoginResponsavel.DadosInvalidos, null);

    public static ResultadoLoginResponsavel CredenciaisInvalidas() => new(StatusLoginResponsavel.CredenciaisInvalidas, null);
}
