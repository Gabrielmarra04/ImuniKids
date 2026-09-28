using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace ImuniKids.Backend.Models;

public sealed class Crianca
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? Id { get; set; }

    public string NomeCompleto { get; set; } = string.Empty;

    public DateOnly DataNascimento { get; set; }

    public string Sexo { get; set; } = string.Empty;

    public string Cpf { get; set; } = string.Empty;

    public string? Alergia { get; set; }

    [BsonRepresentation(BsonType.ObjectId)]
    public List<string> Responsaveis { get; set; } = new();

    public List<Vacinacao> Vacinacoes { get; set; } = new();

    public List<RegistroCrescimento> Crescimento { get; set; } = new();

    public List<MarcoDesenvolvimento> MarcosDesenvolvimento { get; set; } = new();

    public List<Anexo> Anexos { get; set; } = new();

    public List<AutorizacaoAcesso> AutorizacoesAcesso { get; set; } = new();
}
