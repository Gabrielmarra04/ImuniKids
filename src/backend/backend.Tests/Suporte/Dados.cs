using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Tests.Suporte;

internal static class Dados
{
    public const string CriancaId = "650000000000000000000101";
    public const string ResponsavelVinculado = "650000000000000000000001";
    public const string OutroResponsavel = "650000000000000000000002";
    public const string Profissional = "650000000000000000000011";
    public const string NomeDoProfissional = "Rodrigo Figueiredo";

    public static Crianca NovaCrianca(IEnumerable<Vacinacao>? vacinacoes = null, string id = CriancaId) => new()
    {
        Id = id,
        NomeCompleto = "Crianca de Teste",
        DataNascimento = new DateOnly(2024, 5, 10),
        Sexo = "feminino",
        Cpf = "123.456.789-09",
        Responsaveis = new List<string> { ResponsavelVinculado },
        Vacinacoes = vacinacoes?.ToList() ?? new List<Vacinacao>()
    };

    public static Vacinacao Vacina(
        string nome,
        DateOnly data,
        string dose = "1a dose",
        string lote = "L-001",
        string profissionalId = Profissional,
        string? profissionalNome = NomeDoProfissional) => new()
    {
        Vacina = nome,
        DataAplicacao = data,
        Dose = dose,
        Lote = lote,
        ProfissionalId = profissionalId,
        ProfissionalNome = profissionalNome
    };
}
