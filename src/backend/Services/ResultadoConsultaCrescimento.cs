using ImuniKids.Backend.DTOs;

namespace ImuniKids.Backend.Services;

public enum StatusConsultaCrescimento
{
    Ok,
    IdInvalido,
    CriancaNaoEncontrada,
    ResponsavelNaoVinculado,
    AutorizacaoNaoConcedida,
    AutorizacaoExpirada
}

public sealed class ResultadoConsultaCrescimento
{
    private ResultadoConsultaCrescimento(StatusConsultaCrescimento status, IReadOnlyList<CrescimentoItemResponse>? registros)
    {
        Status = status;
        Registros = registros;
    }

    public StatusConsultaCrescimento Status { get; }

    public IReadOnlyList<CrescimentoItemResponse>? Registros { get; }

    public static ResultadoConsultaCrescimento Ok(IReadOnlyList<CrescimentoItemResponse> registros) => new(StatusConsultaCrescimento.Ok, registros);

    public static ResultadoConsultaCrescimento De(StatusConsultaCrescimento status) => new(status, null);
}