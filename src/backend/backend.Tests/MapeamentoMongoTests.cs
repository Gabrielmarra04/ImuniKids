using ImuniKids.Backend.Data;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using ImuniKids.Backend.Tests.Suporte;
using MongoDB.Bson;
using MongoDB.Bson.Serialization;
using MongoDB.Bson.Serialization.Serializers;
using MongoDB.Driver;
using System.Runtime.CompilerServices;

namespace ImuniKids.Backend.Tests;

public class MapeamentoMongoTests
{
    private const string AutorizacaoId = "650000000000000000000301";

    static MapeamentoMongoTests()
    {
        RuntimeHelpers.RunClassConstructor(typeof(MongoDbContext).TypeHandle);
    }

    private static RenderArgs<Crianca> ArgumentosDeRenderizacao() =>
        new(BsonSerializer.SerializerRegistry.GetSerializer<Crianca>(), BsonSerializer.SerializerRegistry);

    [Fact]
    public void Indice_de_email_do_responsavel_e_unico_e_restrito_a_responsaveis()
    {
        var indice = IndicesMongo.EmailResponsavel();
        var args = new RenderArgs<Usuario>(
            BsonSerializer.SerializerRegistry.GetSerializer<Usuario>(), BsonSerializer.SerializerRegistry);

        Assert.Equal(new BsonDocument("email", 1), indice.Keys.Render(args));
        Assert.True(indice.Options.Unique);
        Assert.Equal(IndicesMongo.EmailResponsavelUnico, indice.Options.Name);
        var opcoes = Assert.IsType<CreateIndexOptions<Usuario>>(indice.Options);
        Assert.Equal(
            new BsonDocument("tipoUsuario", TiposUsuario.Responsavel),
            opcoes.PartialFilterExpression.Render(args));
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

    [Fact]
    public void Solicitacao_pendente_e_gravada_sem_resposta_nem_expiracao()
    {
        var crianca = Dados.NovaCrianca(autorizacoes: new[] { Dados.Pendente(Dados.Agora) });

        var autorizacao = crianca.ToBsonDocument()["autorizacoesAcesso"].AsBsonArray.Single().AsBsonDocument;

        Assert.Equal(
            new[] { "_id", "profissionalId", "profissionalNome", "cnes", "estabelecimento", "status", "dataSolicitacao", "prazoResposta" },
            autorizacao.Names);
        Assert.Equal(BsonType.ObjectId, autorizacao["_id"].BsonType);
        Assert.Equal(BsonType.ObjectId, autorizacao["profissionalId"].BsonType);
        Assert.Equal("pendente", autorizacao["status"].AsString);
        Assert.Equal(Dados.Agora, autorizacao["dataSolicitacao"].ToUniversalTime());
        Assert.Equal(Dados.Agora.AddHours(2), autorizacao["prazoResposta"].ToUniversalTime());
    }

    [Fact]
    public void Status_expirado_nao_e_gravado_pois_e_calculado_na_leitura()
    {
        var vencida = Dados.Aprovada(Dados.Agora.AddHours(-3));

        var documento = vencida.ToBsonDocument();

        Assert.Equal(StatusAutorizacao.Expirado, vencida.StatusEm(Dados.Agora));
        Assert.Equal("aprovado", documento["status"].AsString);
        Assert.Equal(Dados.Agora.AddHours(-1), documento["dataExpiracao"].ToUniversalTime());
    }

    [Fact]
    public void Notificacao_e_gravada_no_formato_do_schema_documentado()
    {
        var notificacao = new Notificacao
        {
            Id = ObjectId.GenerateNewId().ToString(),
            ResponsavelId = Dados.ResponsavelVinculado,
            CriancaId = Dados.CriancaId,
            Tipo = TipoNotificacao.AutorizacaoAcesso,
            Titulo = "Pedido de acesso aos dados",
            Mensagem = "Rodrigo Figueiredo (UBS Centro) pediu acesso aos dados de Helena.",
            Data = Dados.Agora
        };

        var documento = notificacao.ToBsonDocument();

        Assert.Equal(
            new[] { "_id", "responsavelId", "criancaId", "tipo", "titulo", "mensagem", "data", "lida", "email" },
            documento.Names);
        Assert.Equal(BsonType.ObjectId, documento["_id"].BsonType);
        Assert.Equal(BsonType.ObjectId, documento["responsavelId"].BsonType);
        Assert.Equal(BsonType.ObjectId, documento["criancaId"].BsonType);
        Assert.Equal("AutorizacaoAcesso", documento["tipo"].AsString);
        Assert.False(documento["lida"].AsBoolean);
    }

    [Fact]
    public void Nova_solicitacao_so_e_gravada_sem_pendente_ou_aprovacao_no_prazo_do_mesmo_profissional()
    {
        var filtro = CriancaRepository
            .FiltroSemSolicitacaoEmAberto(Dados.CriancaId, Dados.Profissional, Dados.Agora)
            .Render(ArgumentosDeRenderizacao());

        // Regra 5 em uma unica operacao: duas solicitacoes simultaneas nao geram dois pedidos pendentes.
        Assert.Equal(BsonDocument.Parse("""
        {
          "_id": ObjectId("650000000000000000000101"),
          "autorizacoesAcesso": { "$not": { "$elemMatch": {
            "profissionalId": ObjectId("650000000000000000000011"),
            "$or": [
              { "status": "pendente", "prazoResposta": { "$gt": ISODate("2026-09-28T14:00:00Z") } },
              { "status": "aprovado", "dataExpiracao": { "$gt": ISODate("2026-09-28T14:00:00Z") } }
            ]
          } } }
        }
        """), filtro);
    }

    [Fact]
    public void Lista_do_profissional_busca_criancas_com_solicitacao_dele()
    {
        var filtro = CriancaRepository
            .FiltroComSolicitacaoDoProfissional(Dados.Profissional)
            .Render(ArgumentosDeRenderizacao());

        // O id do profissional e gravado como ObjectId: comparado como texto, o filtro nao acharia nada.
        Assert.Equal(BsonDocument.Parse("""
        {
          "autorizacoesAcesso": { "$elemMatch": { "profissionalId": ObjectId("650000000000000000000011") } }
        }
        """), filtro);
    }

    [Fact]
    public void Resposta_so_e_gravada_por_responsavel_vinculado_em_solicitacao_pendente_no_prazo()
    {
        var filtro = CriancaRepository
            .FiltroSolicitacaoAguardandoResposta(Dados.CriancaId, AutorizacaoId, Dados.ResponsavelVinculado, Dados.Agora)
            .Render(ArgumentosDeRenderizacao());

        // Regra 8 em uma unica operacao: se outro responsavel respondeu antes, nada e sobrescrito.
        Assert.Equal(BsonDocument.Parse("""
        {
          "_id": ObjectId("650000000000000000000101"),
          "responsaveis": ObjectId("650000000000000000000001"),
          "autorizacoesAcesso": { "$elemMatch": {
            "_id": ObjectId("650000000000000000000301"),
            "status": "pendente",
            "prazoResposta": { "$gt": ISODate("2026-09-28T14:00:00Z") }
          } }
        }
        """), filtro);
    }

    [Fact]
    public void Aprovacao_grava_status_resposta_e_expiracao_somente_na_solicitacao_respondida()
    {
        var atualizacao = CriancaRepository
            .AtualizacaoDaResposta(StatusAutorizacao.Aprovado, Dados.Agora, Dados.Agora.AddHours(2))
            .Render(ArgumentosDeRenderizacao());
        var filtroDoArray = ((BsonDocumentArrayFilterDefinition<BsonDocument>)CriancaRepository.FiltroDaSolicitacao(AutorizacaoId))
            .Render(BsonDocumentSerializer.Instance, BsonSerializer.SerializerRegistry);

        Assert.Equal(BsonDocument.Parse("""
        { "$set": {
          "autorizacoesAcesso.$[solicitacao].status": "aprovado",
          "autorizacoesAcesso.$[solicitacao].dataResposta": ISODate("2026-09-28T14:00:00Z"),
          "autorizacoesAcesso.$[solicitacao].dataExpiracao": ISODate("2026-09-28T16:00:00Z")
        } }
        """), atualizacao);
        Assert.Equal(BsonDocument.Parse("""{ "solicitacao._id": ObjectId("650000000000000000000301") }"""), filtroDoArray);
    }

    [Fact]
    public void Negacao_nao_grava_data_de_expiracao()
    {
        var atualizacao = CriancaRepository
            .AtualizacaoDaResposta(StatusAutorizacao.Negado, Dados.Agora, null)
            .Render(ArgumentosDeRenderizacao());

        Assert.Equal(BsonDocument.Parse("""
        { "$set": {
          "autorizacoesAcesso.$[solicitacao].status": "negado",
          "autorizacoesAcesso.$[solicitacao].dataResposta": ISODate("2026-09-28T14:00:00Z")
        } }
        """), atualizacao);
    }
}
