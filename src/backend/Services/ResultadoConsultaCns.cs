using ImuniKids.Backend.DTOs;

namespace ImuniKids.Backend.Services;

public enum StatusConsultaCns
{
    Ok,
    CnsInvalido,
    NaoEncontrado,
    SemVinculos,
    DatasusIndisponivel
}

public sealed class ResultadoConsultaCns
{
    private ResultadoConsultaCns(StatusConsultaCns status, ConsultaCnsResponse? resposta)
    {
        Status = status;
        Resposta = resposta;
    }

    public StatusConsultaCns Status { get; }

    public ConsultaCnsResponse? Resposta { get; }

    public static ResultadoConsultaCns Ok(ConsultaCnsResponse resposta) => new(StatusConsultaCns.Ok, resposta);

    public static ResultadoConsultaCns CnsInvalido() => new(StatusConsultaCns.CnsInvalido, null);

    public static ResultadoConsultaCns NaoEncontrado() => new(StatusConsultaCns.NaoEncontrado, null);

    public static ResultadoConsultaCns SemVinculos() => new(StatusConsultaCns.SemVinculos, null);

    public static ResultadoConsultaCns DatasusIndisponivel() => new(StatusConsultaCns.DatasusIndisponivel, null);
}
