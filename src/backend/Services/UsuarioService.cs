using BCryptHasher = BCrypt.Net.BCrypt;
using ImuniKids.Backend.Data;
using ImuniKids.Backend.Models;
using MongoDB.Driver;

namespace ImuniKids.Backend.Services;

public sealed class UsuarioService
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

        await _context.Usuarios.InsertOneAsync(usuario, cancellationToken: cancellationToken);

        return usuario;
    }

    public bool VerificarSenha(Usuario usuario, string senha)
    {
        return BCryptHasher.Verify(senha, usuario.SenhaHash);
    }
}
