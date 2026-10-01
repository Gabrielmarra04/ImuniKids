using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace ImuniKids.Backend.Models;

public static class TiposUsuario
{
    public const string Responsavel = "responsavel";

    public const string Profissional = "profissional";
}

public sealed class Usuario
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? Id { get; set; }

    public string TipoUsuario { get; set; } = TiposUsuario.Responsavel;

    public string NomeCompleto { get; set; } = string.Empty;

    public string Cpf { get; set; } = string.Empty;

    public string Parentesco { get; set; } = string.Empty;

    public string Email { get; set; } = string.Empty;

    public string Telefone { get; set; } = string.Empty;

    public string SenhaHash { get; set; } = string.Empty;

    public DateTime CriadoEm { get; set; } = DateTime.UtcNow;
}
