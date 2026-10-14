namespace ImuniKids.Backend.Services;

public enum StatusOperacaoAutorizacao
{
    Ok,
    CpfInvalido,
    StatusInvalido,
    FiltroDeStatusInvalido,
    CriancaNaoEncontrada,
    SolicitacaoNaoEncontrada,
    ResponsavelNaoEncontrado,
    SemPermissao,
    SolicitacaoPendente,
    AcessoJaConcedido,
    SolicitacaoJaRespondida,
    SolicitacaoExpirada
}

public sealed class ResultadoAutorizacao<T> where T : class
{
    private ResultadoAutorizacao(StatusOperacaoAutorizacao status, T? resposta)
    {
        Status = status;
        Resposta = resposta;
    }

    public StatusOperacaoAutorizacao Status { get; }

    public T? Resposta { get; }

    public static ResultadoAutorizacao<T> Ok(T resposta) => new(StatusOperacaoAutorizacao.Ok, resposta);

    public static ResultadoAutorizacao<T> De(StatusOperacaoAutorizacao status) => new(status, null);

    public static implicit operator ResultadoAutorizacao<T>(StatusOperacaoAutorizacao status) => De(status);
}
