using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;

namespace ImuniKids.Backend.Services;

/// <summary>RF-102: cadastro da crianca vinculada ao responsavel autenticado (id vindo do JWT).</summary>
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
        var nome = request.NomeCompleto?.Trim();
        if (string.IsNullOrEmpty(nome) || nome.Length < TamanhoMinimoNome || nome.Length > TamanhoMaximoNome)
        {
            return ResultadoCadastroCrianca.DadosInvalidos();
        }

        if (request.DataNascimento is null || request.DataNascimento.Value > DateOnly.FromDateTime(DateTime.UtcNow))
        {
            return ResultadoCadastroCrianca.DadosInvalidos();
        }

        var sexo = request.Sexo?.Trim().ToLowerInvariant();
        if (string.IsNullOrEmpty(sexo) || !SexosValidos.Contains(sexo))
        {
            return ResultadoCadastroCrianca.DadosInvalidos();
        }

        var alergia = request.Alergia?.Trim();
        if (alergia is { Length: > TamanhoMaximoAlergia })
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
            DataNascimento = request.DataNascimento.Value,
            Sexo = sexo,
            Cpf = cpf!,
            Alergia = string.IsNullOrEmpty(alergia) ? null : alergia,
            Responsaveis = new List<string> { responsavelId }
        };

        await _criancas.CriarAsync(crianca, cancellationToken);

        return ResultadoCadastroCrianca.Ok(new CriancaResponse
        {
            Id = crianca.Id!,
            NomeCompleto = crianca.NomeCompleto,
            DataNascimento = crianca.DataNascimento,
            Sexo = crianca.Sexo,
            Cpf = crianca.Cpf,
            Alergia = crianca.Alergia,
            Responsaveis = crianca.Responsaveis
        });
    }
}
