using ImuniKids.Backend.DTOs;

namespace ImuniKids.Backend.Services;

public enum StatusCadastroResponsavel
{
    Ok,
    DadosInvalidos,
    CpfInvalido,
    EmailJaCadastrado,
    CpfJaCadastrado
}

public sealed class ResultadoCadastroResponsavel
{
    private ResultadoCadastroResponsavel(StatusCadastroResponsavel status, CadastroResponsavelResponse? resposta)
    {
        Status = status;
        Resposta = resposta;
    }

    public StatusCadastroResponsavel Status { get; }

    public CadastroResponsavelResponse? Resposta { get; }

    public static ResultadoCadastroResponsavel Ok(CadastroResponsavelResponse resposta) => new(StatusCadastroResponsavel.Ok, resposta);

    public static ResultadoCadastroResponsavel DadosInvalidos() => new(StatusCadastroResponsavel.DadosInvalidos, null);

    public static ResultadoCadastroResponsavel CpfInvalido() => new(StatusCadastroResponsavel.CpfInvalido, null);

    public static ResultadoCadastroResponsavel EmailJaCadastrado() => new(StatusCadastroResponsavel.EmailJaCadastrado, null);

    public static ResultadoCadastroResponsavel CpfJaCadastrado() => new(StatusCadastroResponsavel.CpfJaCadastrado, null);
}
