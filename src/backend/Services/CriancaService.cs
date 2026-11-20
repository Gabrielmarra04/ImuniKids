using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using MongoDB.Bson;

namespace ImuniKids.Backend.Services;

/// <summary>RF-102: cadastro, listagem e edicao das criancas do responsavel autenticado (id vindo do JWT).</summary>
public sealed class CriancaService
{
    private const int TamanhoMinimoNome = 3;
    private const int TamanhoMaximoNome = 120;
    private const int TamanhoMaximoAlergia = 200;

    private static readonly HashSet<string> SexosValidos = new(StringComparer.OrdinalIgnoreCase)
    {
        "masculino",
        "feminino"
    };

    private readonly ICriancaRepository _criancas;
    private readonly CpfValidator _cpfValidator;

    public CriancaService(ICriancaRepository criancas, CpfValidator cpfValidator)
    {
        _criancas = criancas;
        _cpfValidator = cpfValidator;
    }

    public async Task<ResultadoCadastroCrianca> CadastrarAsync(
        CadastroCriancaRequest request,
        string responsavelId,
        CancellationToken cancellationToken)
    {
        if (!DadosValidos(request, out var nome, out var sexo, out var alergia))
        {
            return ResultadoCadastroCrianca.DadosInvalidos();
        }

        var cpf = CpfValidator.Normalizar(request.Cpf);
        if (!_cpfValidator.EhValido(cpf))
        {
            return ResultadoCadastroCrianca.CpfInvalido();
        }

        var existente = await _criancas.ObterPorCpfAsync(cpf!, cancellationToken);
        if (existente is not null)
        {
            return ResultadoCadastroCrianca.CpfJaCadastrado();
        }

        var crianca = new Crianca
        {
            NomeCompleto = nome,
            DataNascimento = request.DataNascimento!.Value,
            Sexo = sexo,
            Cpf = cpf!,
            Alergia = string.IsNullOrEmpty(alergia) ? null : alergia,
            Responsaveis = new List<string> { responsavelId }
        };

        await _criancas.CriarAsync(crianca, cancellationToken);

        return ResultadoCadastroCrianca.Ok(ParaResponse(crianca));
    }

    /// <summary>Criancas vinculadas ao responsavel, ordenadas pelo nome.</summary>
    public async Task<List<CriancaResponse>> ListarAsync(
        string responsavelId,
        CancellationToken cancellationToken)
    {
        var criancas = await _criancas.ObterPorResponsavelAsync(responsavelId, cancellationToken);

        return criancas
            .OrderBy(crianca => crianca.NomeCompleto, StringComparer.OrdinalIgnoreCase)
            .Select(ParaResponse)
            .ToList();
    }

    /// <summary>
    /// Atualiza os dados de identificacao da crianca. Somente um responsavel
    /// vinculado pode editar; o CPF continua unico entre as criancas.
    /// </summary>
    public async Task<ResultadoAtualizacaoCrianca> AtualizarAsync(
        string criancaId,
        CadastroCriancaRequest request,
        string responsavelId,
        CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(criancaId, out _))
        {
            return ResultadoAtualizacaoCrianca.CriancaNaoEncontrada();
        }

        var crianca = await _criancas.ObterPorIdAsync(criancaId, cancellationToken);
        if (crianca is null)
        {
            return ResultadoAtualizacaoCrianca.CriancaNaoEncontrada();
        }

        if (!crianca.Responsaveis.Contains(responsavelId, StringComparer.OrdinalIgnoreCase))
        {
            return ResultadoAtualizacaoCrianca.SemPermissao();
        }

        if (!DadosValidos(request, out var nome, out var sexo, out var alergia))
        {
            return ResultadoAtualizacaoCrianca.DadosInvalidos();
        }

        var cpf = CpfValidator.Normalizar(request.Cpf);
        if (!_cpfValidator.EhValido(cpf))
        {
            return ResultadoAtualizacaoCrianca.CpfInvalido();
        }

        var outra = await _criancas.ObterPorCpfAsync(cpf!, cancellationToken);
        if (outra is not null && !string.Equals(outra.Id, criancaId, StringComparison.OrdinalIgnoreCase))
        {
            return ResultadoAtualizacaoCrianca.CpfJaCadastrado();
        }

        crianca.NomeCompleto = nome;
        crianca.DataNascimento = request.DataNascimento!.Value;
        crianca.Sexo = sexo;
        crianca.Cpf = cpf!;
        crianca.Alergia = string.IsNullOrEmpty(alergia) ? null : alergia;

        await _criancas.AtualizarAsync(crianca, cancellationToken);

        return ResultadoAtualizacaoCrianca.Ok(ParaResponse(crianca));
    }

    /// <summary>Regras de nome, nascimento, sexo e alergia compartilhadas por cadastro e edicao.</summary>
    private static bool DadosValidos(
        CadastroCriancaRequest request,
        out string nome,
        out string sexo,
        out string? alergia)
    {
        nome = request.NomeCompleto?.Trim() ?? string.Empty;
        sexo = request.Sexo?.Trim().ToLowerInvariant() ?? string.Empty;
        alergia = request.Alergia?.Trim();

        return nome.Length is >= TamanhoMinimoNome and <= TamanhoMaximoNome
            && request.DataNascimento is not null
            && request.DataNascimento.Value <= DateOnly.FromDateTime(DateTime.UtcNow)
            && SexosValidos.Contains(sexo)
            && (alergia is null || alergia.Length <= TamanhoMaximoAlergia);
    }

    private static CriancaResponse ParaResponse(Crianca crianca) => new()
    {
        Id = crianca.Id ?? string.Empty,
        NomeCompleto = crianca.NomeCompleto,
        DataNascimento = crianca.DataNascimento,
        Sexo = crianca.Sexo,
        Cpf = crianca.Cpf,
        Alergia = crianca.Alergia,
        Responsaveis = crianca.Responsaveis
    };
}
