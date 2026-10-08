using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Tests.Suporte;

internal static class Dados
{
    public const string CriancaId = "650000000000000000000101";
    public const string ResponsavelVinculado = "650000000000000000000001";
    public const string OutroResponsavel = "650000000000000000000002";
    public const string Profissional = "650000000000000000000011";
    public const string OutroProfissional = "650000000000000000000012";
    public const string NomeDoProfissional = "Rodrigo Figueiredo";
    public const string NomeDoResponsavel = "Ana Carvalho";
    public const string Cnes = "0015245";
    public const string Estabelecimento = "UBS Centro";

    /// <summary>CPF valido, gravado normalizado (so digitos), como faz o CriancaService.</summary>
    public const string Cpf = "12345678909";

    /// <summary>Instante fixo dos testes de unidade (exemplo da secao 5.1 do contexto.md).</summary>
    public static readonly DateTime Agora = new(2026, 9, 28, 14, 0, 0, DateTimeKind.Utc);

    public static readonly TimeSpan DuasHoras = TimeSpan.FromHours(2);

    public static Crianca NovaCrianca(
        IEnumerable<Vacinacao>? vacinacoes = null,
        string id = CriancaId,
        IEnumerable<AutorizacaoAcesso>? autorizacoes = null) => new()
    {
        Id = id,
        NomeCompleto = "Helena Carvalho",
        DataNascimento = new DateOnly(2024, 5, 10),
        Sexo = "feminino",
        Cpf = Cpf,
        Responsaveis = new List<string> { ResponsavelVinculado },
        Vacinacoes = vacinacoes?.ToList() ?? new List<Vacinacao>(),
        AutorizacoesAcesso = autorizacoes?.ToList() ?? new List<AutorizacaoAcesso>()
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

    public static AutorizacaoAcesso Pendente(DateTime solicitadaEm, string profissionalId = Profissional) => new()
    {
        ProfissionalId = profissionalId,
        ProfissionalNome = NomeDoProfissional,
        Cnes = Cnes,
        Estabelecimento = Estabelecimento,
        Status = StatusAutorizacao.Pendente,
        DataSolicitacao = solicitadaEm,
        PrazoResposta = solicitadaEm + DuasHoras
    };

    public static AutorizacaoAcesso Aprovada(DateTime aprovadaEm, string profissionalId = Profissional)
    {
        var autorizacao = Pendente(aprovadaEm.AddMinutes(-5), profissionalId);
        autorizacao.Status = StatusAutorizacao.Aprovado;
        autorizacao.DataResposta = aprovadaEm;
        autorizacao.DataExpiracao = aprovadaEm + DuasHoras;
        return autorizacao;
    }

    public static AutorizacaoAcesso Negada(DateTime negadaEm, string profissionalId = Profissional)
    {
        var autorizacao = Pendente(negadaEm.AddMinutes(-5), profissionalId);
        autorizacao.Status = StatusAutorizacao.Negado;
        autorizacao.DataResposta = negadaEm;
        return autorizacao;
    }
}
