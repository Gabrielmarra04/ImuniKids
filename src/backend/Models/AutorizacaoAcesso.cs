using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace ImuniKids.Backend.Models;

public static class StatusAutorizacao
{
    public const string Pendente = "pendente";
    public const string Aprovado = "aprovado";
    public const string Negado = "negado";
}

public sealed class AutorizacaoAcesso
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = ObjectId.GenerateNewId().ToString();

    [BsonRepresentation(BsonType.ObjectId)]
    public string ProfissionalId { get; set; } = string.Empty;

    public string Status { get; set; } = StatusAutorizacao.Pendente;

    public DateTime DataSolicitacao { get; set; } = DateTime.UtcNow;

    public DateTime? DataResposta { get; set; }

    public DateTime? DataExpiracao { get; set; }
}
