using ImuniKids.Backend.Services;

namespace ImuniKids.Backend.DTOs;

public sealed class ResultadoRegistroVacinacao
{
    public StatusAcessoCrianca Status { get; private set; }
    public VacinacaoResponse? Vacinacao { get; private set; }

    public static ResultadoRegistroVacinacao Ok(VacinacaoResponse vacinacao) => new()
    {
        Status = StatusAcessoCrianca.Permitido,
        Vacinacao = vacinacao
    };

    public static ResultadoRegistroVacinacao SemAcesso(StatusAcessoCrianca status) => new()
    {
        Status = status,
        Vacinacao = null
    };
}