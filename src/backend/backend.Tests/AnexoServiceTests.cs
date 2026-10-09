
using ImuniKids.Backend.DTOs.Anexos;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;
using Xunit;

namespace ImuniKids.Backend.Tests;

public class AnexoServiceTests
{
    private const string CriancaId = "650000000000000000000101";
    private const string ResponsavelId = "650000000000000000000001";
    private const string OutroResponsavelId = "650000000000000000000002";

    private readonly AnexoRepositoryFake _repositorio = new();
    private readonly AnexoService _servico;

    public AnexoServiceTests()
    {
        _servico = new AnexoService(_repositorio);
    }

    private static UsuarioAutenticado Responsavel(string id = ResponsavelId) =>
        new(id, UsuarioAutenticado.TipoResponsavel);

    private static CriarAnexoRequest NovoAnexo(
        string nome = "Documento.pdf",
        string? descricao = "Documento de identificação") =>
        new()
        {
            NomeArquivo = nome,
            DescricaoAnexo = descricao
        };

    private Crianca CriancaComResponsavel() =>
        new()
        {
            Id = CriancaId,
            NomeCompleto = "Criança de teste",
            Responsaveis = new List<string> { ResponsavelId }
        };

    [Fact]
    public async Task Adicionar_com_responsavel_vinculado_retorna_anexo()
    {
        _repositorio.Adicionar(CriancaComResponsavel());

        var resultado = await _servico.AdicionarAsync(
            CriancaId, NovoAnexo(), Responsavel(), CancellationToken.None);

        Assert.Equal(StatusAnexo.Ok, resultado.Status);
        Assert.Single(_repositorio.ObterCrianca(CriancaId).Anexos);
    }

    [Fact]
    public async Task Adicionar_com_responsavel_nao_vinculado_retorna_sem_acesso()
    {
        _repositorio.Adicionar(CriancaComResponsavel());

        var resultado = await _servico.AdicionarAsync(
            CriancaId,
            NovoAnexo(),
            Responsavel(OutroResponsavelId),
            CancellationToken.None);

        Assert.Equal(StatusAnexo.SemAcesso, resultado.Status);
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
    public async Task Adicionar_com_id_invalido_retorna_id_invalido()
    {
        var resultado = await _servico.AdicionarAsync(
            "id-invalido",
            NovoAnexo(),
            Responsavel(),
            CancellationToken.None);

        Assert.Equal(StatusAnexo.IdInvalido, resultado.Status);
    }
}
