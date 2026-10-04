using ImuniKids.Backend.Data;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Tests.Suporte;
using MongoDB.Bson;
using MongoDB.Bson.Serialization;
using System.Runtime.CompilerServices;

namespace ImuniKids.Backend.Tests;

public class MapeamentoMongoTests
{
    static MapeamentoMongoTests()
    {
        RuntimeHelpers.RunClassConstructor(typeof(MongoDbContext).TypeHandle);
    }

    [Fact]
    public void Vacinacao_e_gravada_no_formato_do_schema_documentado()
    {
        var crianca = Dados.NovaCrianca(new[] { Dados.Vacina("BCG", new DateOnly(2026, 9, 2)) });

        var documento = crianca.ToBsonDocument();

        Assert.Equal(BsonType.ObjectId, documento["_id"].BsonType);
        Assert.All(documento["responsaveis"].AsBsonArray, id => Assert.Equal(BsonType.ObjectId, id.BsonType));

        var vacinacao = documento["vacinacoes"].AsBsonArray.Single().AsBsonDocument;
        Assert.Equal(new[] { "_id", "vacina", "dataAplicacao", "lote", "dose", "profissionalId", "profissionalNome" },
            vacinacao.Names);
        Assert.Equal(BsonType.ObjectId, vacinacao["_id"].BsonType);
        Assert.Equal(BsonType.ObjectId, vacinacao["profissionalId"].BsonType);
        Assert.Equal(BsonType.DateTime, vacinacao["dataAplicacao"].BsonType);
        Assert.Equal(new DateTime(2026, 9, 2, 0, 0, 0, DateTimeKind.Utc), vacinacao["dataAplicacao"].ToUniversalTime());
        Assert.Equal(Dados.NomeDoProfissional, vacinacao["profissionalNome"].AsString);
    }

    [Fact]
    public void Nome_do_profissional_nulo_nao_e_gravado()
    {
        var crianca = Dados.NovaCrianca(new[] { Dados.Vacina("BCG", new DateOnly(2026, 9, 2), profissionalNome: null) });

        var vacinacao = crianca.ToBsonDocument()["vacinacoes"].AsBsonArray.Single().AsBsonDocument;

        Assert.False(vacinacao.Contains("profissionalNome"));
    }

    [Fact]
    public void Documento_do_banco_e_lido_como_crianca()
    {
        var documento = BsonDocument.Parse("""
        {
          "_id": ObjectId("650000000000000000000101"),
          "nomeCompleto": "Helena Souza",
          "dataNascimento": ISODate("2024-05-10T00:00:00Z"),
          "sexo": "feminino",
          "cpf": "123.456.789-09",
          "responsaveis": [ObjectId("650000000000000000000001")],
          "vacinacoes": [
            {
              "_id": ObjectId("650000000000000000000201"),
              "vacina": "BCG",
              "dataAplicacao": ISODate("2024-05-11T00:00:00Z"),
              "lote": "ABC123",
              "dose": "Unica",
              "profissionalId": ObjectId("650000000000000000000011"),
              "profissionalNome": "Rodrigo Figueiredo"
            },
            {
              "_id": ObjectId("650000000000000000000202"),
              "vacina": "Hepatite B",
              "dataAplicacao": ISODate("2024-05-11T00:00:00Z"),
              "lote": "XYZ456",
              "dose": "1a dose",
              "profissionalId": ObjectId("650000000000000000000011")
            }
          ]
        }
        """);

        var crianca = BsonSerializer.Deserialize<Crianca>(documento);

        Assert.Equal("650000000000000000000101", crianca.Id);
        Assert.Equal(new DateOnly(2024, 5, 10), crianca.DataNascimento);
        Assert.Equal(new[] { Dados.ResponsavelVinculado }, crianca.Responsaveis);

        Assert.Equal(2, crianca.Vacinacoes.Count);
        var bcg = crianca.Vacinacoes[0];
        Assert.Equal("650000000000000000000201", bcg.Id);
        Assert.Equal(new DateOnly(2024, 5, 11), bcg.DataAplicacao);
        Assert.Equal(Dados.Profissional, bcg.ProfissionalId);
        Assert.Equal("Rodrigo Figueiredo", bcg.ProfissionalNome);
        Assert.Null(crianca.Vacinacoes[1].ProfissionalNome);
        Assert.Empty(crianca.Crescimento);
    }
}
