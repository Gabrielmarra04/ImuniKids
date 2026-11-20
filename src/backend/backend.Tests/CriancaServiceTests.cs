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

    private static Crianca CriancaExistente(
        string id = Dados.CriancaId,
        string cpf = Dados.Cpf,
        string responsavelId = Dados.ResponsavelVinculado) => new()
    {
        Id = id,
        NomeCompleto = "Helena Carvalho",
        DataNascimento = new DateOnly(2024, 5, 10),
        Sexo = "feminino",
        Cpf = cpf,
        Alergia = "lactose",
        Responsaveis = new List<string> { responsavelId }
    };

    [Fact]
    public async Task Atualizar_grava_novos_dados_da_crianca()
    {
        _criancas.Adicionar(CriancaExistente());

        var resultado = await _servico.AtualizarAsync(
            Dados.CriancaId,
            Cadastro(nome: "Helena Souza", sexo: "FEMININO", cpf: "529.982.247-25", alergia: null),
            Dados.ResponsavelVinculado,
            CancellationToken.None);

        Assert.Equal(StatusAtualizacaoCrianca.Ok, resultado.Status);
        Assert.Equal("Helena Souza", resultado.Resposta!.NomeCompleto);
        Assert.Equal("52998224725", resultado.Resposta.Cpf);
        Assert.Null(resultado.Resposta.Alergia);

        var persistida = _criancas.Obter(Dados.CriancaId);
        Assert.Equal("Helena Souza", persistida.NomeCompleto);
        Assert.Equal("52998224725", persistida.Cpf);
        Assert.Contains(Dados.ResponsavelVinculado, persistida.Responsaveis);
    }

    [Fact]
    public async Task Atualizar_crianca_inexistente_retorna_nao_encontrada()
    {
        var resultado = await _servico.AtualizarAsync(
            "650000000000000000000999",
            Cadastro(),
            Dados.ResponsavelVinculado,
            CancellationToken.None);

        Assert.Equal(StatusAtualizacaoCrianca.CriancaNaoEncontrada, resultado.Status);
    }

    [Fact]
    public async Task Atualizar_id_invalido_retorna_nao_encontrada()
    {
        var resultado = await _servico.AtualizarAsync(
            "abc",
            Cadastro(),
            Dados.ResponsavelVinculado,
            CancellationToken.None);

        Assert.Equal(StatusAtualizacaoCrianca.CriancaNaoEncontrada, resultado.Status);
    }

    [Fact]
    public async Task Atualizar_sem_vinculo_retorna_sem_permissao()
    {
        _criancas.Adicionar(CriancaExistente(responsavelId: Dados.OutroResponsavel));

        var resultado = await _servico.AtualizarAsync(
            Dados.CriancaId,
            Cadastro(),
            Dados.ResponsavelVinculado,
            CancellationToken.None);

        Assert.Equal(StatusAtualizacaoCrianca.SemPermissao, resultado.Status);
        Assert.Equal("Helena Carvalho", _criancas.Obter(Dados.CriancaId).NomeCompleto);
    }

    [Fact]
    public async Task Atualizar_com_cpf_de_outra_crianca_retorna_cpf_ja_cadastrado()
    {
        _criancas
            .Adicionar(CriancaExistente(cpf: "12345678909"))
            .Adicionar(CriancaExistente(id: "650000000000000000000102", cpf: "52998224725"));

        var resultado = await _servico.AtualizarAsync(
            Dados.CriancaId,
            Cadastro(cpf: "529.982.247-25"),
            Dados.ResponsavelVinculado,
            CancellationToken.None);

        Assert.Equal(StatusAtualizacaoCrianca.CpfJaCadastrado, resultado.Status);
    }

    [Fact]
    public async Task Atualizar_mantendo_o_proprio_cpf_e_permitido()
    {
        _criancas.Adicionar(CriancaExistente());

        var resultado = await _servico.AtualizarAsync(
            Dados.CriancaId,
            Cadastro(nome: "Helena Souza"),
            Dados.ResponsavelVinculado,
            CancellationToken.None);

        Assert.Equal(StatusAtualizacaoCrianca.Ok, resultado.Status);
        Assert.Equal("Helena Souza", _criancas.Obter(Dados.CriancaId).NomeCompleto);
    }

    [Fact]
    public async Task Atualizar_com_dados_invalidos_retorna_dados_invalidos()
    {
        _criancas.Adicionar(CriancaExistente());

        var resultado = await _servico.AtualizarAsync(
            Dados.CriancaId,
            Cadastro(nome: "He"),
            Dados.ResponsavelVinculado,
            CancellationToken.None);

        Assert.Equal(StatusAtualizacaoCrianca.DadosInvalidos, resultado.Status);
    }

    [Fact]
    public async Task Listar_retorna_somente_as_criancas_do_responsavel_em_ordem_alfabetica()
    {
        _criancas.Adicionar(CriancaExistente(id: "650000000000000000000101", cpf: "12345678909"));

        var ana = CriancaExistente(id: "650000000000000000000102", cpf: "52998224725");
        ana.NomeCompleto = "Ana Clara";
        _criancas
            .Adicionar(ana)
            .Adicionar(CriancaExistente(
                id: "650000000000000000000103",
                cpf: "11144477735",
                responsavelId: Dados.OutroResponsavel));

        var lista = await _servico.ListarAsync(Dados.ResponsavelVinculado, CancellationToken.None);

        Assert.Equal(new[] { "Ana Clara", "Helena Carvalho" }, lista.Select(c => c.NomeCompleto));
    }
}
