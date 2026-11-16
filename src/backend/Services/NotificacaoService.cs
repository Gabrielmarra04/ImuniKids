using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Repositories;

namespace ImuniKids.Backend.Services;

public class NotificacaoService
{
    private readonly INotificacaoRepository _notificacaoRepo;
    private readonly ICriancaRepository _criancaRepo;
    private readonly IUsuarioService _usuarios;

    public NotificacaoService(
        INotificacaoRepository notificacaoRepo,
        ICriancaRepository criancaRepo,
        IUsuarioService usuarios)
    {
        _notificacaoRepo = notificacaoRepo;
        _criancaRepo = criancaRepo;
        _usuarios = usuarios;
    }

    /// O nome do responsavel vem do banco, e nao do token: assim a home ja mostra o nome editado no perfil 
    public async Task<HomeResponsavelDto> ObterHomeAsync(
        string responsavelId,
        string nomeDoToken,
        CancellationToken cancellationToken = default)
    {
        var responsavel = await _usuarios.ObterPorIdAsync(responsavelId, cancellationToken);
        var nomeResponsavel = string.IsNullOrWhiteSpace(responsavel?.NomeCompleto)
            ? nomeDoToken
            : responsavel.NomeCompleto;

        var criancas = await _criancaRepo.ObterPorResponsavelAsync(responsavelId);
        var naoLidasCount = await _notificacaoRepo.ObterNaoLidasCountAsync(responsavelId);

        return new HomeResponsavelDto
        {
            Responsavel = new ResponsavelResumoDto { Id = responsavelId, Nome = nomeResponsavel },
            NotificacoesNaoLidas = naoLidasCount,
            Criancas = criancas.Select(c => new CriancaResumoHomeDto
            {
                Id = c.Id ?? string.Empty,
                NomeCompleto = c.NomeCompleto,
                DataNascimento = c.DataNascimento.ToString("yyyy-MM-dd"),
                StatusVacinal = "Em dia"
            }).ToList()
        };
    }

    public async Task<List<NotificacaoResponseDto>> ListarNotificacoesAsync(
        string responsavelId, bool? somenteNaoLidas)
    {
        var notificacoes = await _notificacaoRepo.ObterPorResponsavelAsync(responsavelId, somenteNaoLidas);

        var criancaIds = notificacoes
            .Select(n => n.CriancaId)
            .Distinct()
            .ToList();

        var criancas = await _criancaRepo.ObterPorIdsAsync(criancaIds);
        var nomesPorId = criancas
            .Where(c => c.Id != null)
            .ToDictionary(c => c.Id!, c => c.NomeCompleto);

        return notificacoes.Select(n => new NotificacaoResponseDto
        {
            Id = n.Id,
            CriancaId = n.CriancaId,
            NomeCrianca = nomesPorId.GetValueOrDefault(n.CriancaId, string.Empty),
            Tipo = n.Tipo,
            Titulo = n.Titulo,
            Mensagem = n.Mensagem,
            Data = n.Data,
            Lida = n.Lida
        }).ToList();
    }

    public async Task<bool> MarcarLidaAsync(string id, string responsavelId)
    {
        return await _notificacaoRepo.MarcarComoLidaAsync(id, responsavelId);
    }
}