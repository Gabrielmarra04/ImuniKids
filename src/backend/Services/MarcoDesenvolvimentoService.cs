using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using MongoDB.Bson;

namespace ImuniKids.Backend.Services;


/// RF-109: marcos de desenvolvimento da crianca.
public sealed class MarcoDesenvolvimentoService
{
    private readonly ICriancaRepository _criancas;
    private readonly TimeProvider _relogio;

    public MarcoDesenvolvimentoService(ICriancaRepository criancas, TimeProvider relogio)
    {
        _criancas = criancas;
        _relogio = relogio;
    }

    public async Task<ResultadoMarcoDesenvolvimento> ListarAsync(
        string criancaId,
        UsuarioAutenticado usuario,
        CancellationToken cancellationToken)
    {
        if (!ObjectId.TryParse(criancaId, out _))
        {
            return ResultadoMarcoDesenvolvimento.IdInvalido();
        }

        var crianca = await _criancas.ObterPorIdAsync(criancaId, cancellationToken);

        if (crianca is null)
        {
            return ResultadoMarcoDesenvolvimento.CriancaNaoEncontrada();
        }

        var acesso = VerificarAcesso(crianca, usuario);

        if (acesso != StatusAcessoCrianca.Permitido)
        {
            return ResultadoMarcoDesenvolvimento.SemAcesso(acesso);
        }

        return ResultadoMarcoDesenvolvimento.Ok(
            crianca.MarcosDesenvolvimento
                .OrderByDescending(m => m.DataAvaliacao)
                .ToList());
    }

    public async Task<ResultadoMarcoDesenvolvimento> RegistrarAsync(
        string criancaId,
        CriarMarcoDesenvolvimentoRequest request,
        UsuarioAutenticado usuario,
        CancellationToken cancellationToken)
    {
        if (!usuario.EhProfissional)
        {
            return ResultadoMarcoDesenvolvimento.SemAcesso();
        }

        if (!ObjectId.TryParse(criancaId, out _))
        {
            return ResultadoMarcoDesenvolvimento.IdInvalido();
        }

        var crianca = await _criancas.ObterPorIdAsync(criancaId, cancellationToken);

        if (crianca is null)
        {
            return ResultadoMarcoDesenvolvimento.CriancaNaoEncontrada();
        }

        var acesso = VerificarAcesso(crianca, usuario);

        if (acesso != StatusAcessoCrianca.Permitido)
        {
            return ResultadoMarcoDesenvolvimento.SemAcesso(acesso);
        }

        var origem = OrigemDaConsulta.Do(crianca, usuario.Id);

        var marco = new MarcoDesenvolvimento
        {
            FaixaEtaria = request.FaixaEtaria,
            DataAvaliacao = request.DataAvaliacao,
            Marcos = request.Marcos.Select(m => new MarcoAvaliado
            {
                Descricao = m.Descricao,
                Atingido = m.Atingido
            }).ToList(),
            Observacoes = request.Observacoes,
            ProfissionalId = usuario.Id,
            ProfissionalNome = origem.ProfissionalNome,
            AutorizacaoId = origem.AutorizacaoId,
            Cnes = origem.Cnes,
            Estabelecimento = origem.Estabelecimento
        };

        await _criancas.AdicionarMarcoDesenvolvimentoAsync(
            criancaId,
            marco,
            cancellationToken);

        return ResultadoMarcoDesenvolvimento.Ok(marco);
    }

    public async Task<ResultadoMarcoDesenvolvimento> AtualizarAsync(
        string criancaId,
        string marcoId,
        AtualizarMarcoDesenvolvimentoRequest request,
        UsuarioAutenticado usuario,
        CancellationToken cancellationToken)
    {
        if (!usuario.EhProfissional)
        {
            return ResultadoMarcoDesenvolvimento.SemAcesso();
        }

        if (!ObjectId.TryParse(criancaId, out _))
        {
            return ResultadoMarcoDesenvolvimento.IdInvalido();
        }

        var crianca = await _criancas.ObterPorIdAsync(criancaId, cancellationToken);

        if (crianca is null)
        {
            return ResultadoMarcoDesenvolvimento.CriancaNaoEncontrada();
        }

        var acesso = VerificarAcesso(crianca, usuario);

        if (acesso != StatusAcessoCrianca.Permitido)
        {
            return ResultadoMarcoDesenvolvimento.SemAcesso(acesso);
        }

        var marco = crianca.MarcosDesenvolvimento
            .FirstOrDefault(m => m.Id == marcoId);

        if (marco is null)
        {
            return ResultadoMarcoDesenvolvimento.MarcoNaoEncontrado();
        }

        if (request.FaixaEtaria is not null)
        {
            marco.FaixaEtaria = request.FaixaEtaria;
        }

        if (request.DataAvaliacao.HasValue)
        {
            marco.DataAvaliacao = request.DataAvaliacao.Value;
        }

        if (request.Marcos is not null)
        {
            marco.Marcos = request.Marcos.Select(m => new MarcoAvaliado
            {
                Descricao = m.Descricao,
                Atingido = m.Atingido
            }).ToList();
        }

        if (request.Observacoes is not null)
        {
            marco.Observacoes = request.Observacoes;
        }

        var atualizado = await _criancas.AtualizarMarcoDesenvolvimentoAsync(
            criancaId,
            marcoId,
            marco,
            cancellationToken);

        return atualizado
            ? ResultadoMarcoDesenvolvimento.Ok(marco)
            : ResultadoMarcoDesenvolvimento.MarcoNaoEncontrado();
    }

    public async Task<ResultadoMarcoDesenvolvimento> RemoverAsync(
        string criancaId,
        string marcoId,
        UsuarioAutenticado usuario,
        CancellationToken cancellationToken)
    {
        if (!usuario.EhProfissional)
        {
            return ResultadoMarcoDesenvolvimento.SemAcesso();
        }

        if (!ObjectId.TryParse(criancaId, out _))
        {
            return ResultadoMarcoDesenvolvimento.IdInvalido();
        }

        var crianca = await _criancas.ObterPorIdAsync(criancaId, cancellationToken);

        if (crianca is null)
        {
            return ResultadoMarcoDesenvolvimento.CriancaNaoEncontrada();
        }

        var acesso = VerificarAcesso(crianca, usuario);

        if (acesso != StatusAcessoCrianca.Permitido)
        {
            return ResultadoMarcoDesenvolvimento.SemAcesso(acesso);
        }

        var removido = await _criancas.RemoverMarcoDesenvolvimentoAsync(
            criancaId,
            marcoId,
            cancellationToken);

        return removido
            ? ResultadoMarcoDesenvolvimento.Ok(null)
            : ResultadoMarcoDesenvolvimento.MarcoNaoEncontrado();
    }

    private StatusAcessoCrianca VerificarAcesso(Crianca crianca, UsuarioAutenticado usuario) =>
        AcessoCriancaService.Avaliar(
            crianca,
            usuario.Id,
            usuario.Tipo,
            _relogio.GetUtcNow().UtcDateTime);
}

public enum StatusMarcoDesenvolvimento
{
    Ok,
    IdInvalido,
    CriancaNaoEncontrada,
    MarcoNaoEncontrado,
    SemAcesso
}

public sealed class ResultadoMarcoDesenvolvimento
{
    public StatusMarcoDesenvolvimento Status { get; private set; }
    public object? Dados { get; private set; }

    public StatusAcessoCrianca MotivoSemAcesso { get; private set; } = StatusAcessoCrianca.SemPermissao;

    public static ResultadoMarcoDesenvolvimento Ok(object? dados) => new()
    {
        Status = StatusMarcoDesenvolvimento.Ok,
        Dados = dados
    };

    public static ResultadoMarcoDesenvolvimento IdInvalido() => new()
    {
        Status = StatusMarcoDesenvolvimento.IdInvalido
    };

    public static ResultadoMarcoDesenvolvimento CriancaNaoEncontrada() => new()
    {
        Status = StatusMarcoDesenvolvimento.CriancaNaoEncontrada
    };

    public static ResultadoMarcoDesenvolvimento MarcoNaoEncontrado() => new()
    {
        Status = StatusMarcoDesenvolvimento.MarcoNaoEncontrado
    };

    public static ResultadoMarcoDesenvolvimento SemAcesso(
        StatusAcessoCrianca motivo = StatusAcessoCrianca.SemPermissao) => new()
        {
            Status = StatusMarcoDesenvolvimento.SemAcesso,
            MotivoSemAcesso = motivo
        };
}