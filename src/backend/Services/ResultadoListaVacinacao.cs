using ImuniKids.Backend.DTOs;

namespace ImuniKids.Backend.Services;

public sealed class ResultadoListaVacinacao
{
    private ResultadoListaVacinacao(StatusAcessoCrianca status, IReadOnlyList<VacinacaoResponse> vacinacoes)
    {
        Status = status;
        Vacinacoes = vacinacoes;
    }

    public StatusAcessoCrianca Status { get; }

    public IReadOnlyList<VacinacaoResponse> Vacinacoes { get; }

    public static ResultadoListaVacinacao Ok(IReadOnlyList<VacinacaoResponse> vacinacoes) =>
        new(StatusAcessoCrianca.Permitido, vacinacoes);

    public static ResultadoListaVacinacao SemAcesso(StatusAcessoCrianca status) =>
        new(status, Array.Empty<VacinacaoResponse>());
}
