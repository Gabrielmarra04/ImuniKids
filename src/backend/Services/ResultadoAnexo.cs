namespace ImuniKids.Backend.Services;

public enum StatusAnexo
{
    Ok,
    IdInvalido,
    CriancaNaoEncontrada,
    AnexoNaoEncontrado,
    SemAcesso
}

public sealed class ResultadoAnexo
{
    public StatusAnexo Status { get; private set; }
    public object? Dados { get; private set; }

    public static ResultadoAnexo Ok(object? dados) => new()
    {
        Status = StatusAnexo.Ok,
        Dados = dados
    };

    public static ResultadoAnexo IdInvalido() => new()
    {
        Status = StatusAnexo.IdInvalido
    };

    public static ResultadoAnexo CriancaNaoEncontrada() => new()
    {
        Status = StatusAnexo.CriancaNaoEncontrada
    };

    public static ResultadoAnexo AnexoNaoEncontrado() => new()
    {
        Status = StatusAnexo.AnexoNaoEncontrado
    };

    public static ResultadoAnexo SemAcesso() => new()
    {
        Status = StatusAnexo.SemAcesso
    };
}