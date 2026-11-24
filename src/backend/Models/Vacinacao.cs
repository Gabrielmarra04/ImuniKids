using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace ImuniKids.Backend.Models;

public sealed class Vacinacao
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = ObjectId.GenerateNewId().ToString();

    public string Vacina { get; set; } = string.Empty;

    public DateOnly DataAplicacao { get; set; }

    public string Lote { get; set; } = string.Empty;

    public string Dose { get; set; } = string.Empty;

    [BsonRepresentation(BsonType.ObjectId)]
    public string ProfissionalId { get; set; } = string.Empty;

    public string? ProfissionalNome { get; set; }

    [BsonRepresentation(BsonType.ObjectId)]
    public string? AutorizacaoId { get; set; }

    public string? Cnes { get; set; }

    public string? Estabelecimento { get; set; }
}
