namespace ImuniKids.Backend.Services;

public enum StatusAnexo
{
    Ok,
    IdInvalido,
    CriancaNaoEncontrada,
    AnexoNaoEncontrado,
    SemAcesso,
    ArquivoInvalido,
    ArquivoMuitoGrande,
    ArquivoVazio
}

public sealed class ResultadoAnexo
{
    public StatusAnexo Status { get; private set; }
    public object? Dados { get; private set; }

    public StatusAcessoCrianca MotivoSemAcesso { get; private set; } = StatusAcessoCrianca.SemPermissao;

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

    public static ResultadoAnexo SemAcesso(
        StatusAcessoCrianca motivo = StatusAcessoCrianca.SemPermissao) => new()
        {
            Status = StatusAnexo.SemAcesso,
            MotivoSemAcesso = motivo
        };

    public static ResultadoAnexo ArquivoInvalido() => new()
    {
        Status = StatusAnexo.ArquivoInvalido
    };

    public static ResultadoAnexo ArquivoMuitoGrande() => new()
    {
        Status = StatusAnexo.ArquivoMuitoGrande
    };

    public static ResultadoAnexo ArquivoVazio() => new()
    {
        Status = StatusAnexo.ArquivoVazio
    };
}