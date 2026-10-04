using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace ImuniKids.Backend.Models;

public sealed class MarcoDesenvolvimento
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = ObjectId.GenerateNewId().ToString();

    public string FaixaEtaria { get; set; } = string.Empty;

    public DateOnly DataAvaliacao { get; set; }

    public List<MarcoAvaliado> Marcos { get; set; } = new();

    public string? Observacoes { get; set; }

    [BsonRepresentation(BsonType.ObjectId)]
    public string ProfissionalId { get; set; } = string.Empty;
}

public sealed class MarcoAvaliado
{
    public string Descricao { get; set; } = string.Empty;

    public bool Atingido { get; set; }
}
