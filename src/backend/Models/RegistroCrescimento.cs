using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace ImuniKids.Backend.Models;

public sealed class RegistroCrescimento
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = ObjectId.GenerateNewId().ToString();

    public DateOnly DataConsulta { get; set; }

    public double Peso { get; set; }

    public double Altura { get; set; }

    public double PerimetroCefalico { get; set; }

    [BsonRepresentation(BsonType.ObjectId)]
    public string ProfissionalId { get; set; } = string.Empty;

    public string? ProfissionalNome { get; set; }

    [BsonRepresentation(BsonType.ObjectId)]
    public string? AutorizacaoId { get; set; }

    public string? Cnes { get; set; }

    public string? Estabelecimento { get; set; }
}
