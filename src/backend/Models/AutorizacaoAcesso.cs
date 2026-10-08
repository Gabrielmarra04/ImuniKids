using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace ImuniKids.Backend.Models;

public static class StatusAutorizacao
{
    public const string Pendente = "pendente";
    public const string Aprovado = "aprovado";
    public const string Negado = "negado";

    /// <summary>Calculado na leitura (pendente sem resposta ou aprovacao vencida); nunca e gravado no banco.</summary>
    public const string Expirado = "expirado";
}

/// <summary>Pedido de um profissional para acessar os dados de uma crianca (RF-111, secao 5.1 do contexto.md).</summary>
public sealed class AutorizacaoAcesso
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = ObjectId.GenerateNewId().ToString();

    [BsonRepresentation(BsonType.ObjectId)]
    public string ProfissionalId { get; set; } = string.Empty;

    // Copiados do token na solicitacao: o nome e a unidade vem do DATASUS no login e nao ficam na colecao profissional.
    public string? ProfissionalNome { get; set; }

    public string? Cnes { get; set; }

    public string? Estabelecimento { get; set; }

    public string Status { get; set; } = StatusAutorizacao.Pendente;

    public DateTime DataSolicitacao { get; set; } = DateTime.UtcNow;

    /// <summary>Limite para o responsavel responder; depois dele a solicitacao pendente fica expirada.</summary>
    public DateTime PrazoResposta { get; set; }

    public DateTime? DataResposta { get; set; }

    public DateTime? DataExpiracao { get; set; }

    /// <summary>Status exibido pela API: pendente e aprovado viram expirado quando o respectivo prazo passa.</summary>
    public string StatusEm(DateTime agora) => Status switch
    {
        StatusAutorizacao.Pendente when PrazoResposta <= agora => StatusAutorizacao.Expirado,
        StatusAutorizacao.Aprovado when DataExpiracao is null || DataExpiracao <= agora => StatusAutorizacao.Expirado,
        _ => Status
    };

    /// <summary>Somente uma aprovacao dentro do prazo libera os dados da crianca ao profissional.</summary>
    public bool LiberaAcessoEm(DateTime agora) => StatusEm(agora) == StatusAutorizacao.Aprovado;

    /// <summary>Pendente ou aprovada dentro do prazo: impede outra solicitacao do mesmo profissional (regra 5).</summary>
    public bool EstaEmAbertoEm(DateTime agora) =>
        StatusEm(agora) is StatusAutorizacao.Pendente or StatusAutorizacao.Aprovado;
}
