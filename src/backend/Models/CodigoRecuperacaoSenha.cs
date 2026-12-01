using MongoDB.Bson.Serialization.Attributes;

namespace ImuniKids.Backend.Models;

/// Codigo de 6 digitos enviado por e-mail para o responsavel redefinir a senha pela tela de login.
public sealed class CodigoRecuperacaoSenha
{
    [BsonId]
    public string UsuarioId { get; set; } = string.Empty;

    public string CodigoHash { get; set; } = string.Empty;

    public DateTime CriadoEm { get; set; }

    public DateTime ExpiraEm { get; set; }

    public int Tentativas { get; set; }
}
