namespace ImuniKids.Backend.Configuration;

/// <summary>Regras de tempo e de uso da autorizacao de acesso do profissional (RF-111).</summary>
public sealed class AutorizacaoSettings
{
    public const string SectionName = "Autorizacao";

    /// <summary>
    /// Validade do acesso aprovado e prazo para o responsavel responder a uma solicitacao pendente.
    /// Os dois limites sao gravados na solicitacao, entao mudar este valor nao altera pedidos ja feitos.
    /// </summary>
    public int DuracaoHoras { get; set; } = 2;

    /// <summary>Buscas por CPF permitidas a cada profissional por minuto (dificulta a enumeracao de CPFs).</summary>
    public int LimiteBuscasPorMinuto { get; set; } = 30;
}
