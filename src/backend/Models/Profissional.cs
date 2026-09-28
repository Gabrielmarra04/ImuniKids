using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace ImuniKids.Backend.Models;

public sealed class Profissional
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? Id { get; set; }

    public string Cns { get; set; } = string.Empty;

    public string SenhaHash { get; set; } = string.Empty;

    public string Nome { get; set; } = string.Empty;

    public DateTime CriadoEm { get; set; } = DateTime.UtcNow;
}
