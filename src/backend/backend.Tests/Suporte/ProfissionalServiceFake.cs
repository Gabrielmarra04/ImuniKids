using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;

namespace ImuniKids.Backend.Tests.Suporte;

internal sealed class ProfissionalServiceFake : IProfissionalService
{
    private readonly List<Profissional> _profissionais = new();

    internal int Total => _profissionais.Count;

    public ProfissionalServiceFake Adicionar(Profissional profissional)
    {
        _profissionais.Add(profissional);
        return this;
    }

    public Task<Profissional?> ObterPorCnsAsync(string cns, CancellationToken cancellationToken) =>
        Task.FromResult(_profissionais.FirstOrDefault(profissional => profissional.Cns == cns));

    public Task<Profissional> CriarAsync(string cns, string senha, CancellationToken cancellationToken)
    {
        var profissional = new Profissional
        {
            Id = NovoId(),
            Cns = cns,
            SenhaHash = senha, // fake: guarda a senha em texto para simplificar a verificacao nos testes
            CriadoEm = DateTime.UtcNow
        };

        _profissionais.Add(profissional);

        return Task.FromResult(profissional);
    }

    public bool VerificarSenha(Profissional profissional, string senha) => profissional.SenhaHash == senha;

    private static string NovoId() => Guid.NewGuid().ToString("N")[..24];
}
