using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;

namespace ImuniKids.Backend.Tests.Suporte;

internal sealed class UsuarioServiceFake : IUsuarioService
{
    private readonly List<Usuario> _usuarios = new();

    internal int Total => _usuarios.Count;

    internal bool SimularCorridaDeEmail { get; set; }

    /// Mesma regra do indice unico do MongoDB (IndicesMongo.EmailResponsavel).
    private void GarantirEmailUnico(string email, string? usuarioId)
    {
        var emUso = _usuarios.Any(usuario =>
            usuario.Email == email
            && usuario.TipoUsuario == TiposUsuario.Responsavel
            && usuario.Id != usuarioId);

        if (SimularCorridaDeEmail || emUso)
        {
            SimularCorridaDeEmail = false;
            throw new EmailJaCadastradoException();
        }
    }

    public UsuarioServiceFake Adicionar(Usuario usuario)
    {
        _usuarios.Add(usuario);
        return this;
    }

    public Task<Usuario?> ObterPorEmailAsync(string email, CancellationToken cancellationToken) =>
        Task.FromResult(_usuarios.FirstOrDefault(usuario =>
            usuario.Email == email && usuario.TipoUsuario == TiposUsuario.Responsavel));

    public Task<Usuario?> ObterPorCpfAsync(string cpf, CancellationToken cancellationToken) =>
        Task.FromResult(_usuarios.FirstOrDefault(usuario =>
            usuario.Cpf == cpf && usuario.TipoUsuario == TiposUsuario.Responsavel));

    public Task<Usuario> CriarAsync(
        string nomeCompleto,
        string cpf,
        string parentesco,
        string email,
        string telefone,
        string senha,
        CancellationToken cancellationToken)
    {
        GarantirEmailUnico(email, usuarioId: null);

        var usuario = new Usuario
        {
            Id = Guid.NewGuid().ToString("N")[..24],
            TipoUsuario = TiposUsuario.Responsavel,
            NomeCompleto = nomeCompleto,
            Cpf = cpf,
            Parentesco = parentesco,
            Email = email,
            Telefone = telefone,
            SenhaHash = senha, // fake: guarda a senha em texto para simplificar a verificacao nos testes
            CriadoEm = DateTime.UtcNow
        };

        _usuarios.Add(usuario);

        return Task.FromResult(usuario);
    }

    public bool VerificarSenha(Usuario usuario, string senha) => usuario.SenhaHash == senha;

    public Task<bool> AtualizarSenhaAsync(string usuarioId, string novaSenha, CancellationToken cancellationToken)
    {
        var usuario = _usuarios.FirstOrDefault(candidato =>
            candidato.Id == usuarioId && candidato.TipoUsuario == TiposUsuario.Responsavel);

        if (usuario is null)
        {
            return Task.FromResult(false);
        }

        usuario.SenhaHash = novaSenha;
        return Task.FromResult(true);
    }

    public Task<Usuario?> ObterPorIdAsync(string id, CancellationToken cancellationToken) =>
        Task.FromResult(_usuarios.FirstOrDefault(u => u.Id == id));

    public Task<bool> AtualizarPerfilAsync(
        string usuarioId,
        string nomeCompleto,
        string email,
        string telefone,
        CancellationToken cancellationToken)
    {
        var usuario = _usuarios.FirstOrDefault(candidato =>
            candidato.Id == usuarioId && candidato.TipoUsuario == TiposUsuario.Responsavel);

        if (usuario is null)
        {
            return Task.FromResult(false);
        }

        GarantirEmailUnico(email, usuarioId);

        usuario.NomeCompleto = nomeCompleto;
        usuario.Email = email;
        usuario.Telefone = telefone;
        return Task.FromResult(true);
    }
}
