using ImuniKids.Backend.DTOs;
using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;

namespace ImuniKids.Backend.Tests;

public class CriancaServiceTests
{
    private readonly CriancaRepositoryFake _criancas = new();
    private readonly CriancaService _servico;

    public CriancaServiceTests()
    {
        _servico = new CriancaService(_criancas, new CpfValidator());
    }

    private static CadastroCriancaRequest Cadastro(
        string nome = "Helena Carvalho",
        DateOnly? dataNascimento = null,
        string sexo = "feminino",
        string cpf = "123.456.789-09",
        string? alergia = "lactose") =>
        new()
        {
            NomeCompleto = nome,
            DataNascimento = dataNascimento ?? new DateOnly(2020, 5, 10),
            Sexo = sexo,
            Cpf = cpf,
            Alergia = alergia
        };

    [Fact]
    public async Task Cadastro_vincula_crianca_ao_responsavel_do_token()
    {
        var resultado = await _servico.CadastrarAsync(Cadastro(), Dados.ResponsavelVinculado, CancellationToken.None);

        Assert.Equal(StatusCadastroCrianca.Ok, resultado.Status);
        var resposta = resultado.Resposta!;
        Assert.Equal("12345678909", resposta.Cpf);
        Assert.Contains(Dados.ResponsavelVinculado, resposta.Responsaveis);

        var persistida = await _criancas.ObterPorCpfAsync("12345678909", CancellationToken.None);
        Assert.NotNull(persistida);
        Assert.Equal(resposta.Id, persistida!.Id);
    }

    [Fact]
    public async Task Cadastro_sem_alergia_grava_campo_nulo()
    {
        var resultado = await _servico.CadastrarAsync(Cadastro(alergia: null), Dados.ResponsavelVinculado, CancellationToken.None);

        Assert.Equal(StatusCadastroCrianca.Ok, resultado.Status);
        Assert.Null(resultado.Resposta!.Alergia);
    }

    [Fact]
    public async Task Cadastro_com_cpf_duplicado_retorna_cpf_ja_cadastrado()
    {
        _criancas.Adicionar(new Crianca { Id = "650000000000000000000999", Cpf = "12345678909" });

        var resultado = await _servico.CadastrarAsync(Cadastro(), Dados.ResponsavelVinculado, CancellationToken.None);

        Assert.Equal(StatusCadastroCrianca.CpfJaCadastrado, resultado.Status);
    }

    [Fact]
    public async Task Cadastro_com_cpf_invalido_retorna_cpf_invalido()
    {
        var resultado = await _servico.CadastrarAsync(Cadastro(cpf: "123.456.789-08"), Dados.ResponsavelVinculado, CancellationToken.None);

        Assert.Equal(StatusCadastroCrianca.CpfInvalido, resultado.Status);
    }

    [Fact]
    public async Task Cadastro_com_nome_curto_retorna_dados_invalidos()
    {
        var resultado = await _servico.CadastrarAsync(Cadastro(nome: "He"), Dados.ResponsavelVinculado, CancellationToken.None);

        Assert.Equal(StatusCadastroCrianca.DadosInvalidos, resultado.Status);
    }

    [Fact]
    public async Task Cadastro_com_data_futura_retorna_dados_invalidos()
    {
        var amanha = DateOnly.FromDateTime(DateTime.UtcNow).AddDays(1);

        var resultado = await _servico.CadastrarAsync(Cadastro(dataNascimento: amanha), Dados.ResponsavelVinculado, CancellationToken.None);

        Assert.Equal(StatusCadastroCrianca.DadosInvalidos, resultado.Status);
    }

    [Fact]
    public async Task Cadastro_com_sexo_invalido_retorna_dados_invalidos()
    {
        var resultado = await _servico.CadastrarAsync(Cadastro(sexo: "outro"), Dados.ResponsavelVinculado, CancellationToken.None);

        Assert.Equal(StatusCadastroCrianca.DadosInvalidos, resultado.Status);
    }

    [Fact]
    public async Task Cadastro_com_alergia_longa_retorna_dados_invalidos()
    {
        var alergia = new string('a', 201);

        var resultado = await _servico.CadastrarAsync(Cadastro(alergia: alergia), Dados.ResponsavelVinculado, CancellationToken.None);

        Assert.Equal(StatusCadastroCrianca.DadosInvalidos, resultado.Status);
    }
}
