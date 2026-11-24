using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Services;

/// Gravado em vacinas, crescimento, marcos e anexos para montar o historico de consultas (RF-119).
public sealed record OrigemDaConsulta(
    string? AutorizacaoId,
    string? ProfissionalNome,
    string? Cnes,
    string? Estabelecimento)
{
    public static readonly OrigemDaConsulta Vazia = new(null, null, null, null);

    public static OrigemDaConsulta Do(Crianca crianca, string profissionalId)
    {
        var autorizacao = crianca.AutorizacoesAcesso
            .Where(a => a.Status == StatusAutorizacao.Aprovado
                        && a.DataResposta is not null
                        && string.Equals(a.ProfissionalId, profissionalId, StringComparison.OrdinalIgnoreCase))
            .MaxBy(a => a.DataResposta);

        return autorizacao is null
            ? Vazia
            : new OrigemDaConsulta(autorizacao.Id, autorizacao.ProfissionalNome, autorizacao.Cnes, autorizacao.Estabelecimento);
    }
}
