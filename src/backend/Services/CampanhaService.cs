using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Repositories;
using System.Net;
//using System.Net.Mail;
using MailKit.Net.Smtp;
using MimeKit;

namespace ImuniKids.Backend.Services;

public class CampanhaService
{
    private readonly ICampanhaRepository _campanhaRepo;
    private readonly INotificacaoRepository _notificacaoRepo;
    private readonly ICriancaRepository _criancaRepo;
    private readonly UsuarioService _usuarioService;

    public CampanhaService(
        ICampanhaRepository campanhaRepo,
        INotificacaoRepository notificacaoRepo,
        ICriancaRepository criancaRepo,
        UsuarioService usuarioService)
    {
        _campanhaRepo = campanhaRepo;
        _notificacaoRepo = notificacaoRepo;
        _criancaRepo = criancaRepo;
        _usuarioService = usuarioService;
    }

    public async Task<AlertaCampanhaResponseDto> CriarAlertaAsync(
        CriarAlertaCampanhaRequestDto dto,
        string profissionalId,
        string cnes,
        string estabelecimento,
        CancellationToken cancellationToken)
    {
        var alerta = new AlertaCampanha
        {
            CriadoPor = profissionalId,
            UnidadeSaudeId = cnes,
            UnidadeSaudeNome = estabelecimento,
            CampanhaVacina = dto.CampanhaVacina,
            FaixaEtariaAlvo = dto.FaixaEtariaAlvo,
            Canal = dto.Canal,
            Mensagem = dto.Mensagem,
            DataEnvio = dto.DataEnvio,
            Status = TipoStatusAlerta.Rascunho
        };

        await _campanhaRepo.CriarAsync(alerta);

        var notificacoes = new List<Notificacao>();

        if (dto.Canal == TipoCanal.Todos || dto.Canal == TipoCanal.PushNotification)
        {
            var todasCriancas = await _criancaRepo.ObterTodasAsync();

            var criancas = string.IsNullOrWhiteSpace(dto.FaixaEtariaAlvo)
                ? todasCriancas
                : FiltrarPorFaixaEtaria(todasCriancas, dto.FaixaEtariaAlvo);

            foreach (var crianca in criancas)
            {
                foreach (var responsavelId in crianca.Responsaveis)
                {
                    var responsavel = await _usuarioService.ObterPorIdAsync(responsavelId, cancellationToken);

                    notificacoes.Add(new Notificacao
                    {
                        ResponsavelId = responsavelId,
                        CriancaId = crianca.Id ?? string.Empty,
                        Tipo = TipoNotificacao.Campanha,
                        Titulo = dto.CampanhaVacina,
                        Mensagem = dto.Mensagem,
                        Data = DateTime.UtcNow,
                        Email = responsavel.Email,
                        Lida = false
                    });
                }
            }

            if (notificacoes.Count > 0)
                await _notificacaoRepo.CriarMuitosAsync(notificacoes);
        }
        
        if(dto.Canal == TipoCanal.Todos || dto.Canal == TipoCanal.Email)
        {
            foreach (var notificacao in notificacoes)
            {
                await EnviarEmailGratuitoAsync(notificacao); 
            }
        }

        alerta.Status = TipoStatusAlerta.Enviado;
        await _campanhaRepo.AtualizarStatusAsync(alerta.Id, alerta.Status);

        return new AlertaCampanhaResponseDto
        {
            Id = alerta.Id,
            CampanhaVacina = alerta.CampanhaVacina,
            FaixaEtariaAlvo = alerta.FaixaEtariaAlvo,
            DataEnvio = alerta.DataEnvio,
            Canal = alerta.Canal,
            Mensagem = alerta.Mensagem,
            Status = alerta.Status,
            UnidadeSaudeNome = alerta.UnidadeSaudeNome,
            ResponsaveisNotificadosCount = notificacoes
                .Select(n => n.ResponsavelId)
                .Distinct()
                .Count()
        };
    }

    private static List<Crianca> FiltrarPorFaixaEtaria(List<Crianca> criancas, string faixaEtaria)
    {
        var partes = faixaEtaria.Split('-');
        if (partes.Length != 2
            || !int.TryParse(partes[0], out var idadeMin)
            || !int.TryParse(partes[1], out var idadeMax))
        {
            return criancas;
        }

        var dataHoje = DateOnly.FromDateTime(DateTime.UtcNow);

        return criancas.Where(c =>
        {
            var idadeAnos = dataHoje.Year - c.DataNascimento.Year;
            if (c.DataNascimento.AddYears(idadeAnos) > dataHoje) idadeAnos--;
            return idadeAnos >= idadeMin && idadeAnos < idadeMax;
        }).ToList();
    }

    public static async Task EnviarEmailGratuitoAsync(Notificacao notificacao)
    {
        var message = new MimeMessage();
        message.From.Add(new MailboxAddress("ImuniKids - Alerta Campanha", "imunikids@gmail.com"));
        message.To.Add(new MailboxAddress("Destinatario", notificacao.Email ?? "nathaliene.cristina2@gmail.com"));
        message.Subject = notificacao.Titulo;
        message.Body = new TextPart("plain")
        {
            Text = "Olá! Este é um e-mail de alerta da ImuniKids. \n\nMensagem: " + notificacao.Mensagem
        };

        using (var client = new SmtpClient())
        {
            try
            {
                await client.ConnectAsync("smtp.gmail.com", 587, MailKit.Security.SecureSocketOptions.StartTls);

                await client.AuthenticateAsync("imunikids@gmail.com", "eiiq apkx edik bque");

                await client.SendAsync(message);
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Erro ao enviar e-mail: {ex.Message}");
            }
            finally
            {
                await client.DisconnectAsync(true);
            }
        }
    }
}