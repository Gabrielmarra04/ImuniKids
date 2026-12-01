using ImuniKids.Backend.DTOs;

namespace ImuniKids.Backend.Services;

public enum StatusPerfilResponsavel
{
    Ok,
    DadosInvalidos,
    EmailJaCadastrado,
    NaoEncontrado,
    SenhaAtualIncorreta
}

public sealed class ResultadoPerfilResponsavel
{
    private ResultadoPerfilResponsavel(StatusPerfilResponsavel status, PerfilResponsavelResponse? resposta)
    {
        Status = status;
        Resposta = resposta;
    }

    public StatusPerfilResponsavel Status { get; }

    public PerfilResponsavelResponse? Resposta { get; }

    public static ResultadoPerfilResponsavel Ok(PerfilResponsavelResponse resposta) => new(StatusPerfilResponsavel.Ok, resposta);

    public static ResultadoPerfilResponsavel DadosInvalidos() => new(StatusPerfilResponsavel.DadosInvalidos, null);

    public static ResultadoPerfilResponsavel EmailJaCadastrado() => new(StatusPerfilResponsavel.EmailJaCadastrado, null);

    public static ResultadoPerfilResponsavel NaoEncontrado() => new(StatusPerfilResponsavel.NaoEncontrado, null);

    public static ResultadoPerfilResponsavel SenhaAlterada() => new(StatusPerfilResponsavel.Ok, null);

    public static ResultadoPerfilResponsavel SenhaAtualIncorreta() => new(StatusPerfilResponsavel.SenhaAtualIncorreta, null);
}
