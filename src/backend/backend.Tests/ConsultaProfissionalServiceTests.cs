using ImuniKids.Backend.Configuration;
using ImuniKids.Backend.Models.Datasus;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace ImuniKids.Backend.Tests;

public class ConsultaProfissionalServiceTests
{
    private const string Cns = "700406463990141";
    private const string Cnes = "0015245";

    private readonly DatasusCnesClientFake _datasus = new();
    private readonly ConsultaProfissionalService _servico;

    public ConsultaProfissionalServiceTests()
    {
        _servico = new ConsultaProfissionalService(
            _datasus,
            new CnsValidator(),
            new CboMapper(),
            Options.Create(new DatasusOptions { EnriquecerEstabelecimentos = false }),
            NullLogger<ConsultaProfissionalService>.Instance);
    }

    [Fact]
    public async Task Consulta_mapeia_profissional_e_vinculos()
    {
        _datasus.Profissionais = new[] { new ProfissionalCnes { Id = "cnes-1", Nome = "Rodrigo", Cns = Cns } };
        _datasus.Detalhe = new ProfissionalCnesDetalhe
        {
            Nome = "Rodrigo Figueiredo",
            Cns = Cns,
            Vinculos = new List<VinculoCnes>
            {
                new()
                {
                    Cnes = Cnes,
                    NomeFantasia = "UBS Centro",
                    Municipio = "Belo Horizonte",
                    Uf = "MG",
                    Cbo = "223505",
                    DescricaoCbo = "Enfermeiro",
                    Existe = "0",
                    Sus = "S",
                    Vinculacao = "Vinculo empregaticio",
                    Vinculo = "CLT",
                    SubVinculo = "Nao informado",
                    CargaHorariaAmbulatorial = 40
                }
            }
        };

        var resultado = await _servico.ConsultarAsync("700.4064.6399.0141", CancellationToken.None);

        Assert.Equal(StatusConsultaCns.Ok, resultado.Status);
        var resposta = resultado.Resposta!;
        Assert.Equal("Rodrigo Figueiredo", resposta.Nome);
        Assert.Equal(Cns, resposta.Cns);

        var vinculo = Assert.Single(resposta.Vinculos);
        Assert.Equal(Cnes, vinculo.Cnes);
        Assert.Equal("UBS Centro", vinculo.Estabelecimento);
        Assert.Equal("enfermeiro", vinculo.Papel);
        Assert.True(vinculo.Ativo);
        Assert.True(vinculo.Sus);
        Assert.Null(vinculo.UnidadeAtiva);
    }

    [Fact]
    public async Task Cns_invalido_retorna_cns_invalido_sem_consultar_datasus()
    {
        var resultado = await _servico.ConsultarAsync("123", CancellationToken.None);

        Assert.Equal(StatusConsultaCns.CnsInvalido, resultado.Status);
        Assert.False(_datasus.ConsultouProfissionais);
    }

    [Fact]
    public async Task Profissional_nao_encontrado_retorna_nao_encontrado()
    {
        _datasus.Profissionais = Array.Empty<ProfissionalCnes>();

        var resultado = await _servico.ConsultarAsync(Cns, CancellationToken.None);

        Assert.Equal(StatusConsultaCns.NaoEncontrado, resultado.Status);
    }

    [Fact]
    public async Task Profissional_sem_vinculos_retorna_sem_vinculos()
    {
        _datasus.Profissionais = new[] { new ProfissionalCnes { Id = "cnes-1" } };
        _datasus.Detalhe = new ProfissionalCnesDetalhe();

        var resultado = await _servico.ConsultarAsync(Cns, CancellationToken.None);

        Assert.Equal(StatusConsultaCns.SemVinculos, resultado.Status);
    }

    [Fact]
    public async Task Falha_de_comunicacao_retorna_datasus_indisponivel()
    {
        _datasus.Falha = new HttpRequestException("falha simulada");

        var resultado = await _servico.ConsultarAsync(Cns, CancellationToken.None);

        Assert.Equal(StatusConsultaCns.DatasusIndisponivel, resultado.Status);
    }
}
