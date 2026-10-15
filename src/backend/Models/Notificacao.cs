using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace ImuniKids.Backend.Models;

public class Notificacao
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    [BsonRepresentation(BsonType.ObjectId)]
    public string ResponsavelId { get; set; } = string.Empty;

    [BsonRepresentation(BsonType.ObjectId)]
    public string CriancaId { get; set; } = string.Empty;

    [BsonRepresentation(BsonType.String)]
    public TipoNotificacao Tipo { get; set; }

    public string Titulo { get; set; } = string.Empty;

    public string Mensagem { get; set; } = string.Empty;

    public DateTime Data { get; set; } = DateTime.UtcNow;

    public bool Lida { get; set; } = false;

    public string Email { get; set; } = string.Empty;
}

public enum TipoNotificacao
{
    VacinaAtrasada,
    Campanha,
    AutorizacaoAcesso
}