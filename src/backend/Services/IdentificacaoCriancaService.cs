using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;

namespace ImuniKids.Backend.Services;

/// Dados de identificacao da crianca (CPF, nascimento, sexo, alergia e nome dos responsaveis)
public sealed class IdentificacaoCriancaService
{
    private readonly AcessoCriancaService _acessoCrianca;
    private readonly IResponsavelRepository _responsaveis;

    public IdentificacaoCriancaService(AcessoCriancaService acessoCrianca, IResponsavelRepository responsaveis)
    {
        _acessoCrianca = acessoCrianca;
        _responsaveis = responsaveis;
    }

    public async Task<ResultadoIdentificacaoCrianca> ObterAsync(
        string criancaId,
        string usuarioId,
        string tipoUsuario,
        CancellationToken cancellationToken)
    {
        var acesso = await _acessoCrianca.VerificarAsync(criancaId, usuarioId, tipoUsuario, cancellationToken);
        if (acesso.Status != StatusAcessoCrianca.Permitido)
        {
            return new ResultadoIdentificacaoCrianca(acesso.Status, null);
        }

        var crianca = acesso.Crianca!;
        var responsaveis = await _responsaveis.ObterNomesAsync(crianca.Responsaveis, cancellationToken);

        return new ResultadoIdentificacaoCrianca(StatusAcessoCrianca.Permitido, new CriancaDetalheResponse
        {
            Id = crianca.Id!,
            NomeCompleto = crianca.NomeCompleto,
            Cpf = crianca.Cpf,
            DataNascimento = crianca.DataNascimento,
            Sexo = crianca.Sexo,
            Alergia = string.IsNullOrWhiteSpace(crianca.Alergia) ? null : crianca.Alergia,
            Responsaveis = crianca.Responsaveis
                .Select(id => responsaveis.FirstOrDefault(r => string.Equals(r.Id, id, StringComparison.OrdinalIgnoreCase)))
                .OfType<Usuario>()
                .Select(r => new ResponsavelNomeDto { Nome = r.NomeCompleto })
                .ToList()
        });
    }
}

public sealed record ResultadoIdentificacaoCrianca(StatusAcessoCrianca Status, CriancaDetalheResponse? Crianca);
