using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace ImuniKids.Backend.Models;

public static class StatusAutorizacao
{
    public const string Pendente = "pendente";
    public const string Aprovado = "aprovado";
    public const string Negado = "negado";

    public const string Expirado = "expirado";
}

public sealed class AutorizacaoAcesso
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = ObjectId.GenerateNewId().ToString();

    [BsonRepresentation(BsonType.ObjectId)]
    public string ProfissionalId { get; set; } = string.Empty;

    public string? ProfissionalNome { get; set; }

    public string? Cnes { get; set; }

    public string? Estabelecimento { get; set; }

    public string Status { get; set; } = StatusAutorizacao.Pendente;

    public DateTime DataSolicitacao { get; set; } = DateTime.UtcNow;

    public DateTime PrazoResposta { get; set; }

    public DateTime? DataResposta { get; set; }

    public DateTime? DataExpiracao { get; set; }

    public string StatusEm(DateTime agora) => Status switch
    {
        StatusAutorizacao.Pendente when PrazoResposta <= agora => StatusAutorizacao.Expirado,
        StatusAutorizacao.Aprovado when DataExpiracao is null || DataExpiracao <= agora => StatusAutorizacao.Expirado,
        _ => Status
    };

    public bool LiberaAcessoEm(DateTime agora) => StatusEm(agora) == StatusAutorizacao.Aprovado;

    public bool EstaEmAbertoEm(DateTime agora) =>
        StatusEm(agora) is StatusAutorizacao.Pendente or StatusAutorizacao.Aprovado;
}
