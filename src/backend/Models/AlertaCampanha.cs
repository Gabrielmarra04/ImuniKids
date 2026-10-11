using ImuniKids.Backend.DTOs;
using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace ImuniKids.Backend.Models;

public class AlertaCampanha
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    [BsonRepresentation(BsonType.ObjectId)]
    public string CriadoPor { get; set; } = string.Empty;

    public string UnidadeSaudeId { get; set; } = string.Empty;

    public string UnidadeSaudeNome { get; set; } = string.Empty;

    public string CampanhaVacina { get; set; } = string.Empty;

    public string FaixaEtariaAlvo { get; set; } = string.Empty;

    public TipoCanal Canal { get; set; }

    public string Mensagem { get; set; } = string.Empty;

    public DateTime DataEnvio { get; set; } = DateTime.UtcNow;

    public TipoStatusAlerta Status { get; set; } = TipoStatusAlerta.Rascunho;
}

public enum TipoStatusAlerta
{
    Rascunho,
    Enviado
}