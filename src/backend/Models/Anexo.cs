using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace ImuniKids.Backend.Models;

public sealed class Anexo
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = ObjectId.GenerateNewId().ToString();

    public string NomeArquivo { get; set; } = string.Empty;

    public string? DescricaoAnexo { get; set; }

    [BsonRepresentation(BsonType.ObjectId)]
    public string ArquivoGridFsId { get; set; } = string.Empty;

    public string TipoConteudo { get; set; } = string.Empty;

    public long TamanhoBytes { get; set; }

    [BsonRepresentation(BsonType.ObjectId)]
    public string EnviadoPor { get; set; } = string.Empty;

    public DateTime DataUpload { get; set; } = DateTime.UtcNow;

    public string? ProfissionalNome { get; set; }

    [BsonRepresentation(BsonType.ObjectId)]
    public string? AutorizacaoId { get; set; }

    public string? Cnes { get; set; }

    public string? Estabelecimento { get; set; }
}
