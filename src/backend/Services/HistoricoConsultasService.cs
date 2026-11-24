using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;

namespace ImuniKids.Backend.Services;

/// RF-119: historico de consultas da crianca
public sealed class HistoricoConsultasService
{
    private static readonly TimeZoneInfo FusoDeBrasilia = ObterFusoDeBrasilia();

    private readonly AcessoCriancaService _acessoCrianca;

    public HistoricoConsultasService(AcessoCriancaService acessoCrianca)
    {
        _acessoCrianca = acessoCrianca;
    }

    public async Task<ResultadoHistoricoConsultas> ListarAsync(
        string criancaId,
        string usuarioId,
        string tipoUsuario,
        CancellationToken cancellationToken)
    {
        var acesso = await _acessoCrianca.VerificarAsync(criancaId, usuarioId, tipoUsuario, cancellationToken);
        if (acesso.Status != StatusAcessoCrianca.Permitido)
        {
            return ResultadoHistoricoConsultas.SemAcesso(acesso.Status);
        }

        return ResultadoHistoricoConsultas.Ok(Montar(acesso.Crianca!));
    }

    public static IReadOnlyList<ConsultaHistoricoResponse> Montar(Crianca crianca)
    {
        var aprovacoes = crianca.AutorizacoesAcesso
            .Where(a => a.Status == StatusAutorizacao.Aprovado && a.DataResposta is not null)
            .ToList();

        return ColetarRegistros(crianca)
            .Select(registro => Completar(registro, aprovacoes))
            .GroupBy(registro => (
                registro.Data,
                Profissional: registro.ProfissionalId.ToLowerInvariant(),
                Cnes: registro.Cnes ?? string.Empty))
            .Select(grupo => ParaConsulta(crianca, grupo.ToList(), aprovacoes))
            .OrderByDescending(consulta => consulta.Data)
            .ThenByDescending(consulta => consulta.LiberadoEm)
            .ThenBy(consulta => consulta.Profissional.Nome, StringComparer.OrdinalIgnoreCase)
            .ToList();
    }

    private static IEnumerable<Registro> ColetarRegistros(Crianca crianca)
    {
        foreach (var vacina in crianca.Vacinacoes.Where(v => !string.IsNullOrEmpty(v.ProfissionalId)))
        {
            yield return new Registro(vacina.DataAplicacao, vacina.ProfissionalId, vacina.ProfissionalNome,
                vacina.AutorizacaoId, vacina.Cnes, vacina.Estabelecimento)
            { Vacina = vacina };
        }

        foreach (var medida in crianca.Crescimento.Where(c => !string.IsNullOrEmpty(c.ProfissionalId)))
        {
            yield return new Registro(medida.DataConsulta, medida.ProfissionalId, medida.ProfissionalNome,
                medida.AutorizacaoId, medida.Cnes, medida.Estabelecimento)
            { Crescimento = medida };
        }

        foreach (var marco in crianca.MarcosDesenvolvimento.Where(m => !string.IsNullOrEmpty(m.ProfissionalId)))
        {
            yield return new Registro(marco.DataAvaliacao, marco.ProfissionalId, marco.ProfissionalNome,
                marco.AutorizacaoId, marco.Cnes, marco.Estabelecimento)
            { Marco = marco };
        }

        var profissionais = crianca.AutorizacoesAcesso
            .Select(a => a.ProfissionalId)
            .ToHashSet(StringComparer.OrdinalIgnoreCase);

        foreach (var anexo in crianca.Anexos)
        {
            var doProfissional = anexo.AutorizacaoId is not null
                                 || (profissionais.Contains(anexo.EnviadoPor)
                                     && !crianca.Responsaveis.Contains(anexo.EnviadoPor, StringComparer.OrdinalIgnoreCase));
            if (!doProfissional)
            {
                continue;
            }

            yield return new Registro(DataLocal(anexo.DataUpload), anexo.EnviadoPor, anexo.ProfissionalNome,
                anexo.AutorizacaoId, anexo.Cnes, anexo.Estabelecimento)
            { Anexo = anexo };
        }
    }

    private static Registro Completar(Registro registro, IReadOnlyList<AutorizacaoAcesso> aprovacoes)
    {
        var autorizacao = aprovacoes.FirstOrDefault(a => a.Id == registro.AutorizacaoId)
                          ?? AprovacaoMaisProxima(registro, aprovacoes);
        if (autorizacao is null)
        {
            return registro;
        }

        return registro with
        {
            ProfissionalNome = registro.ProfissionalNome ?? autorizacao.ProfissionalNome,
            Cnes = registro.Cnes ?? autorizacao.Cnes,
            Estabelecimento = registro.Cnes is null ? autorizacao.Estabelecimento : registro.Estabelecimento
        };
    }

    private static AutorizacaoAcesso? AprovacaoMaisProxima(Registro registro, IReadOnlyList<AutorizacaoAcesso> aprovacoes) =>
        DoProfissional(aprovacoes, registro.ProfissionalId)
            .MinBy(a => Math.Abs(DataLocal(a.DataResposta!.Value).DayNumber - registro.Data.DayNumber));

    private static ConsultaHistoricoResponse ParaConsulta(
        Crianca crianca,
        List<Registro> registros,
        IReadOnlyList<AutorizacaoAcesso> aprovacoes)
    {
        var primeiro = registros[0];
        var cnes = primeiro.Cnes;

        var liberadoEm = DoProfissional(aprovacoes, primeiro.ProfissionalId)
            .Where(a => cnes is null || a.Cnes is null || a.Cnes == cnes)
            .Select(a => a.DataResposta!.Value)
            .Where(momento => DataLocal(momento) == primeiro.Data)
            .Select(momento => (DateTime?)DateTime.SpecifyKind(momento, DateTimeKind.Utc))
            .Min();

        var crescimento = registros.LastOrDefault(r => r.Crescimento is not null)?.Crescimento;

        return new ConsultaHistoricoResponse
        {
            Data = primeiro.Data,
            LiberadoEm = liberadoEm,
            IdadeMeses = CrescimentoCalculator.CalcularIdadeEmMeses(crianca.DataNascimento, primeiro.Data),
            Profissional = new ProfissionalResumoDto
            {
                Id = primeiro.ProfissionalId,
                Nome = registros.Select(r => r.ProfissionalNome).FirstOrDefault(n => !string.IsNullOrWhiteSpace(n))
            },
            Cnes = cnes,
            Estabelecimento = registros.Select(r => r.Estabelecimento).FirstOrDefault(e => !string.IsNullOrWhiteSpace(e)),
            Vacinas = registros
                .Where(r => r.Vacina is not null)
                .Select(r => new VacinaDaConsultaDto
                {
                    Id = r.Vacina!.Id,
                    Vacina = r.Vacina.Vacina,
                    Dose = r.Vacina.Dose,
                    Lote = r.Vacina.Lote
                })
                .ToList(),
            Crescimento = crescimento is null
                ? null
                : new CrescimentoDaConsultaDto
                {
                    Id = crescimento.Id,
                    Peso = crescimento.Peso,
                    Altura = crescimento.Altura,
                    PerimetroCefalico = crescimento.PerimetroCefalico,
                    Imc = CrescimentoCalculator.CalcularImc(crescimento.Peso, crescimento.Altura)
                },
            Marcos = registros
                .Where(r => r.Marco is not null)
                .Select(r => new MarcoDaConsultaDto
                {
                    Id = r.Marco!.Id,
                    FaixaEtaria = r.Marco.FaixaEtaria,
                    Atingidos = r.Marco.Marcos.Count(m => m.Atingido),
                    Total = r.Marco.Marcos.Count,
                    NaoAtingidos = r.Marco.Marcos.Where(m => !m.Atingido).Select(m => m.Descricao).ToList(),
                    Observacoes = string.IsNullOrWhiteSpace(r.Marco.Observacoes) ? null : r.Marco.Observacoes
                })
                .ToList(),
            Anexos = registros
                .Where(r => r.Anexo is not null)
                .OrderBy(r => r.Anexo!.DataUpload)
                .Select(r => new AnexoDaConsultaDto
                {
                    Id = r.Anexo!.Id,
                    NomeArquivo = r.Anexo.NomeArquivo,
                    DescricaoAnexo = r.Anexo.DescricaoAnexo,
                    TipoConteudo = r.Anexo.TipoConteudo,
                    TamanhoBytes = r.Anexo.TamanhoBytes
                })
                .ToList()
        };
    }

    private static IEnumerable<AutorizacaoAcesso> DoProfissional(IEnumerable<AutorizacaoAcesso> aprovacoes, string profissionalId) =>
        aprovacoes.Where(a => string.Equals(a.ProfissionalId, profissionalId, StringComparison.OrdinalIgnoreCase));

    public static DateOnly DataLocal(DateTime instante)
    {
        var utc = instante.Kind == DateTimeKind.Utc ? instante : DateTime.SpecifyKind(instante, DateTimeKind.Utc);
        return DateOnly.FromDateTime(TimeZoneInfo.ConvertTimeFromUtc(utc, FusoDeBrasilia));
    }

    private static TimeZoneInfo ObterFusoDeBrasilia()
    {
        try
        {
            return TimeZoneInfo.FindSystemTimeZoneById("America/Sao_Paulo");
        }
        catch (Exception ex) when (ex is TimeZoneNotFoundException or InvalidTimeZoneException)
        {
            return TimeZoneInfo.CreateCustomTimeZone("BRT", TimeSpan.FromHours(-3), "Brasilia", "Brasilia");
        }
    }

    private sealed record Registro(
        DateOnly Data,
        string ProfissionalId,
        string? ProfissionalNome,
        string? AutorizacaoId,
        string? Cnes,
        string? Estabelecimento)
    {
        public Vacinacao? Vacina { get; init; }
        public RegistroCrescimento? Crescimento { get; init; }
        public MarcoDesenvolvimento? Marco { get; init; }
        public Anexo? Anexo { get; init; }
    }
}

public sealed class ResultadoHistoricoConsultas
{
    private ResultadoHistoricoConsultas(StatusAcessoCrianca status, IReadOnlyList<ConsultaHistoricoResponse> consultas)
    {
        Status = status;
        Consultas = consultas;
    }

    public StatusAcessoCrianca Status { get; }

    public IReadOnlyList<ConsultaHistoricoResponse> Consultas { get; }

    public static ResultadoHistoricoConsultas Ok(IReadOnlyList<ConsultaHistoricoResponse> consultas) =>
        new(StatusAcessoCrianca.Permitido, consultas);

    public static ResultadoHistoricoConsultas SemAcesso(StatusAcessoCrianca status) =>
        new(status, Array.Empty<ConsultaHistoricoResponse>());
}
