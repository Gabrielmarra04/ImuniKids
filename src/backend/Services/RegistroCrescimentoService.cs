using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using MongoDB.Bson;

namespace ImuniKids.Backend.Services;

///  registro de crescimento da crianca pelo profissional
public sealed class RegistroCrescimentoService
{
    private readonly AcessoCriancaService _acessoCrianca;
    private readonly ICriancaRepository _criancas;
    private readonly TimeProvider _relogio;

    public RegistroCrescimentoService(
        AcessoCriancaService acessoCrianca,
        ICriancaRepository criancas,
        TimeProvider relogio)
    {
        _acessoCrianca = acessoCrianca;
        _criancas = criancas;
        _relogio = relogio;
    }

    public async Task<ResultadoRegistroCrescimento> RegistrarAsync(
        string criancaId,
        string usuarioId,
        string tipoUsuario,
        RegistrarCrescimentoRequest request,
        CancellationToken cancellationToken)
    {
        var acesso = await _acessoCrianca.VerificarAsync(criancaId, usuarioId, tipoUsuario, cancellationToken);
        if (acesso.Status != StatusAcessoCrianca.Permitido)
        {
            return ResultadoRegistroCrescimento.SemAcesso(acesso.Status);
        }

        var crianca = acesso.Crianca!;
        var dataConsulta = request.DataConsulta!.Value;
        var hoje = DateOnly.FromDateTime(_relogio.GetUtcNow().UtcDateTime);

        if (dataConsulta > hoje)
        {
            return ResultadoRegistroCrescimento.DadosInvalidos("A data da consulta nao pode ser futura.");
        }

        if (dataConsulta < crianca.DataNascimento)
        {
            return ResultadoRegistroCrescimento.DadosInvalidos(
                "A data da consulta nao pode ser anterior ao nascimento da crianca.");
        }

        var origem = OrigemDaConsulta.Do(crianca, usuarioId);

        var registro = new RegistroCrescimento
        {
            Id = ObjectId.GenerateNewId().ToString(),
            DataConsulta = dataConsulta,
            Peso = request.Peso!.Value,
            Altura = request.Altura!.Value,
            PerimetroCefalico = request.PerimetroCefalico!.Value,
            ProfissionalId = usuarioId,
            ProfissionalNome = origem.ProfissionalNome,
            AutorizacaoId = origem.AutorizacaoId,
            Cnes = origem.Cnes,
            Estabelecimento = origem.Estabelecimento
        };

        await _criancas.AdicionarCrescimentoAsync(criancaId, registro, cancellationToken);

        return ResultadoRegistroCrescimento.Ok(new CrescimentoItemResponse
        {
            Id = registro.Id,
            DataConsulta = registro.DataConsulta,
            IdadeMeses = CrescimentoCalculator.CalcularIdadeEmMeses(crianca.DataNascimento, registro.DataConsulta),
            Peso = registro.Peso,
            Altura = registro.Altura,
            PerimetroCefalico = registro.PerimetroCefalico,
            Imc = CrescimentoCalculator.CalcularImc(registro.Peso, registro.Altura)
        });
    }
}

public sealed class ResultadoRegistroCrescimento
{
    public StatusAcessoCrianca Status { get; private init; }
    public string? MensagemDeErro { get; private init; }
    public CrescimentoItemResponse? Registro { get; private init; }

    public bool DadosForamInvalidos => MensagemDeErro is not null;

    public static ResultadoRegistroCrescimento Ok(CrescimentoItemResponse registro) => new()
    {
        Status = StatusAcessoCrianca.Permitido,
        Registro = registro
    };

    public static ResultadoRegistroCrescimento SemAcesso(StatusAcessoCrianca status) => new()
    {
        Status = status
    };

    public static ResultadoRegistroCrescimento DadosInvalidos(string mensagem) => new()
    {
        Status = StatusAcessoCrianca.Permitido,
        MensagemDeErro = mensagem
    };
}