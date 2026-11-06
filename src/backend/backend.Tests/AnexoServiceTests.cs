
using ImuniKids.Backend.DTOs.Anexos;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;
using Microsoft.AspNetCore.Http;
using Xunit;

namespace ImuniKids.Backend.Tests;

public class AnexoServiceTests
{
    private const string CriancaId = "650000000000000000000101";
    private const string ResponsavelId = "650000000000000000000001";
    private const string OutroResponsavelId = "650000000000000000000002";

    private const string ProfissionalId = "650000000000000000000011";

    private static readonly DateTime Agora = new(2026, 11, 6, 12, 0, 0, DateTimeKind.Utc);

    private readonly RelogioFake _relogio = new(new DateTimeOffset(Agora));
    private readonly AnexoRepositoryFake _repositorio = new();
    private readonly AnexoArquivoServiceFake _arquivos = new();
    private readonly AnexoService _servico;

    public AnexoServiceTests()
    {
        _servico = new AnexoService(_repositorio, _arquivos, _relogio);
    }

    private static UsuarioAutenticado Responsavel(string id = ResponsavelId) =>
        new(id, UsuarioAutenticado.TipoResponsavel);

    private Crianca CriancaComResponsavel() =>
        new()
        {
            Id = CriancaId,
            NomeCompleto = "Criança de teste",
            Responsaveis = new List<string> { ResponsavelId }
        };

    private static EnviarAnexoRequest NovoArquivo(
        string nome = "Documento.pdf",
        string tipo = "application/pdf",
        byte[]? conteudo = null)
    {
        conteudo ??= new byte[] { 1, 2, 3, 4 };

        var stream = new MemoryStream(conteudo);

        var arquivo = new FormFile(stream, 0, conteudo.Length, "Arquivo", nome)
        {
            Headers = new HeaderDictionary(),
            ContentType = tipo
        };

        return new EnviarAnexoRequest
        {
            Arquivo = arquivo,
            DescricaoAnexo = "Documento de identificação"
        };
    }

    [Fact]
    public async Task Enviar_com_responsavel_vinculado_retorna_anexo()
    {
        _repositorio.Adicionar(CriancaComResponsavel());

        var resultado = await _servico.EnviarAsync(
            CriancaId, NovoArquivo(), Responsavel(), CancellationToken.None);

        Assert.Equal(StatusAnexo.Ok, resultado.Status);

        var anexo = Assert.IsType<Anexo>(resultado.Dados);
        Assert.Equal("Documento.pdf", anexo.NomeArquivo);
        Assert.Equal("application/pdf", anexo.TipoConteudo);
        Assert.Equal(4, anexo.TamanhoBytes);
        Assert.Equal(ResponsavelId, anexo.EnviadoPor);
        Assert.False(string.IsNullOrWhiteSpace(anexo.ArquivoGridFsId));

        Assert.Single(_repositorio.ObterCrianca(CriancaId).Anexos);
    }

    [Fact]
    public async Task Enviar_com_responsavel_nao_vinculado_retorna_sem_acesso()
    {
        _repositorio.Adicionar(CriancaComResponsavel());

        var resultado = await _servico.EnviarAsync(
            CriancaId,
            NovoArquivo(),
            Responsavel(OutroResponsavelId),
            CancellationToken.None);

        Assert.Equal(StatusAnexo.SemAcesso, resultado.Status);
    }

    [Fact]
    public async Task Enviar_com_id_invalido_retorna_id_invalido()
    {
        var resultado = await _servico.EnviarAsync(
            "id-invalido",
            NovoArquivo(),
            Responsavel(),
            CancellationToken.None);

        Assert.Equal(StatusAnexo.IdInvalido, resultado.Status);
    }

    [Fact]
    public async Task Enviar_com_crianca_inexistente_retorna_nao_encontrada()
    {
        var resultado = await _servico.EnviarAsync(
            CriancaId,
            NovoArquivo(),
            Responsavel(),
            CancellationToken.None);

        Assert.Equal(StatusAnexo.CriancaNaoEncontrada, resultado.Status);
    }

    [Fact]
    public async Task Enviar_com_arquivo_vazio_retorna_arquivo_vazio()
    {
        _repositorio.Adicionar(CriancaComResponsavel());

        var resultado = await _servico.EnviarAsync(
            CriancaId,
            NovoArquivo(conteudo: Array.Empty<byte>()),
            Responsavel(),
            CancellationToken.None);

        Assert.Equal(StatusAnexo.ArquivoVazio, resultado.Status);
    }

    [Fact]
    public async Task Enviar_com_extensao_invalida_retorna_arquivo_invalido()
    {
        _repositorio.Adicionar(CriancaComResponsavel());

        var resultado = await _servico.EnviarAsync(
            CriancaId,
            NovoArquivo("Documento.docx", "application/pdf"),
            Responsavel(),
            CancellationToken.None);

        Assert.Equal(StatusAnexo.ArquivoInvalido, resultado.Status);
    }

    [Fact]
    public async Task Enviar_com_tipo_de_conteudo_incompativel_retorna_arquivo_invalido()
    {
        _repositorio.Adicionar(CriancaComResponsavel());

        var resultado = await _servico.EnviarAsync(
            CriancaId,
            NovoArquivo("Documento.pdf", "image/png"),
            Responsavel(),
            CancellationToken.None);

        Assert.Equal(StatusAnexo.ArquivoInvalido, resultado.Status);
    }

    [Fact]
    public async Task Enviar_com_arquivo_maior_que_10_mb_retorna_arquivo_muito_grande()
    {
        _repositorio.Adicionar(CriancaComResponsavel());

        var conteudo = new byte[10 * 1024 * 1024 + 1];

        var resultado = await _servico.EnviarAsync(
            CriancaId,
            NovoArquivo(conteudo: conteudo),
            Responsavel(),
            CancellationToken.None);

        Assert.Equal(StatusAnexo.ArquivoMuitoGrande, resultado.Status);
    }

    [Fact]
    public async Task Listar_retorna_anexos_da_crianca()
    {
        var crianca = CriancaComResponsavel();
        crianca.Anexos.Add(new Anexo { NomeArquivo = "Documento.pdf" });
        _repositorio.Adicionar(crianca);

        var resultado = await _servico.ListarAsync(
            CriancaId, Responsavel(), CancellationToken.None);

        Assert.Equal(StatusAnexo.Ok, resultado.Status);

        var anexos = Assert.IsType<List<Anexo>>(resultado.Dados);
        Assert.Single(anexos);
    }

    [Fact]
    public async Task Baixar_retorna_conteudo_do_arquivo()
    {
        _repositorio.Adicionar(CriancaComResponsavel());

        var envio = await _servico.EnviarAsync(
            CriancaId, NovoArquivo(), Responsavel(), CancellationToken.None);

        var anexo = Assert.IsType<Anexo>(envio.Dados);

        var resultado = await _servico.BaixarAsync(
            CriancaId, anexo.Id, Responsavel(), CancellationToken.None);

        Assert.Equal(StatusAnexo.Ok, resultado.Status);

        var arquivo = Assert.IsType<BaixarAnexoResponse>(resultado.Dados);
        Assert.Equal("Documento.pdf", arquivo.NomeArquivo);
        Assert.Equal("application/pdf", arquivo.TipoConteudo);
        Assert.Equal(new byte[] { 1, 2, 3, 4 }, arquivo.Conteudo);
    }

    [Fact]
    public async Task Atualizar_altera_metadados_do_anexo()
    {
        var crianca = CriancaComResponsavel();
        var anexo = new Anexo
        {
            NomeArquivo = "Antigo.pdf",
            DescricaoAnexo = "Descrição antiga"
        };

        crianca.Anexos.Add(anexo);
        _repositorio.Adicionar(crianca);

        var resultado = await _servico.AtualizarAsync(
            CriancaId,
            anexo.Id,
            new CriarAnexoRequest
            {
                NomeArquivo = "Novo.pdf",
                DescricaoAnexo = "Descrição atualizada"
            },
            Responsavel(),
            CancellationToken.None);

        Assert.Equal(StatusAnexo.Ok, resultado.Status);
        Assert.Equal("Novo.pdf", anexo.NomeArquivo);
        Assert.Equal("Descrição atualizada", anexo.DescricaoAnexo);
    }

    [Fact]
    public async Task Remover_exclui_anexo_e_arquivo()
    {
        _repositorio.Adicionar(CriancaComResponsavel());

        var envio = await _servico.EnviarAsync(
            CriancaId, NovoArquivo(), Responsavel(), CancellationToken.None);

        var anexo = Assert.IsType<Anexo>(envio.Dados);

        var resultado = await _servico.RemoverAsync(
            CriancaId, anexo.Id, Responsavel(), CancellationToken.None);

        Assert.Equal(StatusAnexo.Ok, resultado.Status);
        Assert.Empty(_repositorio.ObterCrianca(CriancaId).Anexos);

        var download = await _servico.BaixarAsync(
            CriancaId, anexo.Id, Responsavel(), CancellationToken.None);

        Assert.Equal(StatusAnexo.AnexoNaoEncontrado, download.Status);
    }

    private static UsuarioAutenticado Profissional() =>
        new(ProfissionalId, UsuarioAutenticado.TipoProfissional);

    private Crianca CriancaComSolicitacao(string status, DateTime? dataExpiracao = null)
    {
        var crianca = CriancaComResponsavel();
        crianca.AutorizacoesAcesso.Add(new AutorizacaoAcesso
        {
            ProfissionalId = ProfissionalId,
            Status = status,
            DataSolicitacao = Agora.AddMinutes(-30),
            PrazoResposta = Agora.AddMinutes(90),
            DataExpiracao = dataExpiracao
        });
        return crianca;
    }

    [Fact]
    public async Task Profissional_com_acesso_liberado_pelo_responsavel_lista_e_envia_anexos()
    {
        _repositorio.Adicionar(CriancaComSolicitacao(StatusAutorizacao.Aprovado, Agora.AddHours(8)));

        var envio = await _servico.EnviarAsync(
            CriancaId, NovoArquivo(), Profissional(), CancellationToken.None);
        var lista = await _servico.ListarAsync(
            CriancaId, Profissional(), CancellationToken.None);

        Assert.Equal(StatusAnexo.Ok, envio.Status);
        Assert.Equal(ProfissionalId, Assert.IsType<Anexo>(envio.Dados).EnviadoPor);
        Assert.Equal(StatusAnexo.Ok, lista.Status);
        Assert.Single(Assert.IsType<List<Anexo>>(lista.Dados));
    }

    [Fact]
    public async Task Profissional_sem_nenhuma_solicitacao_recebe_autorizacao_nao_concedida()
    {
        _repositorio.Adicionar(CriancaComResponsavel());

        var resultado = await _servico.ListarAsync(
            CriancaId, Profissional(), CancellationToken.None);

        Assert.Equal(StatusAnexo.SemAcesso, resultado.Status);
        Assert.Equal(StatusAcessoCrianca.AutorizacaoNaoConcedida, resultado.MotivoSemAcesso);
    }

    [Fact]
    public async Task Profissional_perde_acesso_aos_anexos_quando_a_liberacao_vence()
    {
        _repositorio.Adicionar(CriancaComSolicitacao(StatusAutorizacao.Aprovado, Agora.AddHours(1)));

        var antes = await _servico.ListarAsync(
            CriancaId, Profissional(), CancellationToken.None);
        _relogio.Avancar(TimeSpan.FromHours(2));
        var depois = await _servico.ListarAsync(
            CriancaId, Profissional(), CancellationToken.None);

        Assert.Equal(StatusAnexo.Ok, antes.Status);
        Assert.Equal(StatusAnexo.SemAcesso, depois.Status);
        Assert.Equal(StatusAcessoCrianca.AutorizacaoExpirada, depois.MotivoSemAcesso);
    }
}
