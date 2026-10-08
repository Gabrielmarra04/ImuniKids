using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace ImuniKids.Backend.Models;

public static class TiposNotificacao
{
    public const string AutorizacaoAcesso = "AutorizacaoAcesso";
}

public sealed class Notificacao
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? Id { get; set; }

    [BsonRepresentation(BsonType.ObjectId)]
    public string ResponsavelId { get; set; } = string.Empty;

    [BsonRepresentation(BsonType.ObjectId)]
    public string CriancaId { get; set; } = string.Empty;

    public string Tipo { get; set; } = string.Empty;

    public string Mensagem { get; set; } = string.Empty;

    public DateTime Data { get; set; } = DateTime.UtcNow;

    public bool Lida { get; set; }
}
