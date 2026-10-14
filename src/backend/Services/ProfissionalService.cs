using BCryptHasher = BCrypt.Net.BCrypt;
using ImuniKids.Backend.Data;
using ImuniKids.Backend.Models;
using MongoDB.Driver;

namespace ImuniKids.Backend.Services;

public sealed class ProfissionalService : IProfissionalService
{
    private readonly MongoDbContext _context;

    public ProfissionalService(MongoDbContext context)
    {
        _context = context;
    }

    public async Task<Profissional?> ObterPorCnsAsync(string cns, CancellationToken cancellationToken)
    {
        return await _context.Profissionais
            .Find(profissional => profissional.Cns == cns)
            .FirstOrDefaultAsync(cancellationToken);
    }

    public async Task<Profissional> CriarAsync(string cns, string senha, CancellationToken cancellationToken)
    {
        var profissional = new Profissional
        {
            Cns = cns,
            SenhaHash = BCryptHasher.HashPassword(senha),
            CriadoEm = DateTime.UtcNow
        };

        await _context.Profissionais.InsertOneAsync(profissional, cancellationToken: cancellationToken);

        return profissional;
    }

    public bool VerificarSenha(Profissional profissional, string senha)
    {
        return BCryptHasher.Verify(senha, profissional.SenhaHash);
    }
}
