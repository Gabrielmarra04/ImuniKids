using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using MongoDB.Bson;

namespace ImuniKids.Backend.Services;

public sealed class VacinacaoService
{
    private readonly AcessoCriancaService _acessoCrianca;
    private readonly ICriancaRepository _criancaRepository;

    public VacinacaoService(AcessoCriancaService acessoCrianca, ICriancaRepository criancaRepository)
    {
        _acessoCrianca = acessoCrianca;
        _criancaRepository = criancaRepository;
    }

    public async Task<ResultadoListaVacinacao> ListarAsync(
        string criancaId,
        string usuarioId,
        string tipoUsuario,
        CancellationToken cancellationToken)
    {
        var acesso = await _acessoCrianca.VerificarAsync(criancaId, usuarioId, tipoUsuario, cancellationToken);
        if (acesso.Status != StatusAcessoCrianca.Permitido)
        {
            return ResultadoListaVacinacao.SemAcesso(acesso.Status);
        }

        var vacinacoes = acesso.Crianca!.Vacinacoes
            .OrderByDescending(vacinacao => vacinacao.DataAplicacao)
            .ThenBy(vacinacao => vacinacao.Vacina, StringComparer.OrdinalIgnoreCase)
            .Select(ParaResposta)
            .ToList();

        return ResultadoListaVacinacao.Ok(vacinacoes);
    }

    public async Task<ResultadoRegistroVacinacao> RegistrarAsync(
        string criancaId,
        string usuarioId,
        string tipoUsuario,
        string? profissionalNome,
        RegistrarVacinacaoRequest request,
        CancellationToken cancellationToken)
    {
        var acesso = await _acessoCrianca.VerificarAsync(criancaId, usuarioId, tipoUsuario, cancellationToken);
        if (acesso.Status != StatusAcessoCrianca.Permitido)
        {
            return ResultadoRegistroVacinacao.SemAcesso(acesso.Status);
        }

        var ehProfissional = tipoUsuario == TiposUsuario.Profissional;
        var origem = ehProfissional
            ? OrigemDaConsulta.Do(acesso.Crianca!, usuarioId)
            : OrigemDaConsulta.Vazia;

        var novaVacinacao = new Vacinacao
        {
            Id = ObjectId.GenerateNewId().ToString(),
            Vacina = request.Vacina,
            DataAplicacao = request.DataAplicacao,
            Lote = request.Lote,
            Dose = request.Dose,
            ProfissionalId = ehProfissional ? usuarioId : string.Empty,
            ProfissionalNome = ehProfissional ? profissionalNome ?? origem.ProfissionalNome : null,
            AutorizacaoId = origem.AutorizacaoId,
            Cnes = origem.Cnes,
            Estabelecimento = origem.Estabelecimento
        };

        await _criancaRepository.AdicionarVacinacaoAsync(criancaId, novaVacinacao, cancellationToken);

        return ResultadoRegistroVacinacao.Ok(ParaResposta(novaVacinacao));
    }

    private static VacinacaoResponse ParaResposta(Vacinacao vacinacao) => new()
    {
        Id = vacinacao.Id,
        Vacina = vacinacao.Vacina,
        DataAplicacao = vacinacao.DataAplicacao,
        Lote = vacinacao.Lote,
        Dose = vacinacao.Dose,
        Profissional = string.IsNullOrEmpty(vacinacao.ProfissionalId)
            ? null
            : new ProfissionalResumoDto
            {
                Id = vacinacao.ProfissionalId,
                Nome = vacinacao.ProfissionalNome
            }
    };
}

public sealed class ResultadoRegistroVacinacao
{
    public StatusAcessoCrianca Status { get; private set; }
    public VacinacaoResponse? Vacinacao { get; private set; }

    public static ResultadoRegistroVacinacao Ok(VacinacaoResponse vacinacao) => new()
    {
        Status = StatusAcessoCrianca.Permitido,
        Vacinacao = vacinacao
    };

    public static ResultadoRegistroVacinacao SemAcesso(StatusAcessoCrianca status) => new()
    {
        Status = status,
        Vacinacao = null
    };
}