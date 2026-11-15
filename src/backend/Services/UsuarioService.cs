using BCryptHasher = BCrypt.Net.BCrypt;
using ImuniKids.Backend.Data;
using ImuniKids.Backend.Models;
using MongoDB.Driver;

namespace ImuniKids.Backend.Services;

public sealed class UsuarioService : IUsuarioService
{
    private readonly MongoDbContext _context;

    public UsuarioService(MongoDbContext context)
    {
        _context = context;
    }

    public async Task<Usuario?> ObterPorEmailAsync(string email, CancellationToken cancellationToken)
    {
        return await _context.Usuarios
            .Find(usuario => usuario.Email == email && usuario.TipoUsuario == TiposUsuario.Responsavel)
            .FirstOrDefaultAsync(cancellationToken);
    }

    public async Task<Usuario?> ObterPorCpfAsync(string cpf, CancellationToken cancellationToken)
    {
        return await _context.Usuarios
            .Find(usuario => usuario.Cpf == cpf && usuario.TipoUsuario == TiposUsuario.Responsavel)
            .FirstOrDefaultAsync(cancellationToken);
    }

    public async Task<Usuario?> ObterPorIdAsync(string id, CancellationToken cancellationToken)
    {
        return await _context.Usuarios
            .Find(usuario => usuario.Id == id && usuario.TipoUsuario == TiposUsuario.Responsavel)
            .FirstOrDefaultAsync(cancellationToken);
    }

    public async Task<Usuario> CriarAsync(
        string nomeCompleto,
        string cpf,
        string parentesco,
        string email,
        string telefone,
        string senha,
        CancellationToken cancellationToken)
    {
        var usuario = new Usuario
        {
            TipoUsuario = TiposUsuario.Responsavel,
            NomeCompleto = nomeCompleto,
            Cpf = cpf,
            Parentesco = parentesco,
            Email = email,
            Telefone = telefone,
            SenhaHash = BCryptHasher.HashPassword(senha),
            CriadoEm = DateTime.UtcNow
        };

        try
        {
            await _context.Usuarios.InsertOneAsync(usuario, cancellationToken: cancellationToken);
        }
        catch (MongoWriteException ex) when (IndicesMongo.ViolouEmailUnico(ex))
        {
            throw new EmailJaCadastradoException(ex);
        }

        return usuario;
    }

    public bool VerificarSenha(Usuario usuario, string senha)
    {
        return BCryptHasher.Verify(senha, usuario.SenhaHash);
    }

    public async Task<bool> AtualizarSenhaAsync(
    string usuarioId,
    string novaSenha,
    CancellationToken cancellationToken)
    {
        var senhaHash = BCryptHasher.HashPassword(novaSenha);

        var resultado = await _context.Usuarios.UpdateOneAsync(
            usuario => usuario.Id == usuarioId
                && usuario.TipoUsuario == TiposUsuario.Responsavel,
            Builders<Usuario>.Update.Set(usuario => usuario.SenhaHash, senhaHash),
            cancellationToken: cancellationToken);

        return resultado.ModifiedCount > 0;
    }

    public async Task<bool> AtualizarPerfilAsync(
        string usuarioId,
        string nomeCompleto,
        string email,
        string telefone,
        CancellationToken cancellationToken)
    {
        try
        {
            var resultado = await _context.Usuarios.UpdateOneAsync(
                usuario => usuario.Id == usuarioId
                    && usuario.TipoUsuario == TiposUsuario.Responsavel,
                Builders<Usuario>.Update
                    .Set(usuario => usuario.NomeCompleto, nomeCompleto)
                    .Set(usuario => usuario.Email, email)
                    .Set(usuario => usuario.Telefone, telefone),
                cancellationToken: cancellationToken);

            return resultado.MatchedCount > 0;
        }
        catch (MongoWriteException ex) when (IndicesMongo.ViolouEmailUnico(ex))
        {
            throw new EmailJaCadastradoException(ex);
        }
    }
}
