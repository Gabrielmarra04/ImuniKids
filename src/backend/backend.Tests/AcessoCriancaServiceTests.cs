using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;

namespace ImuniKids.Backend.Tests;

public class AcessoCriancaServiceTests
{
    private readonly CriancaRepositoryFake _repositorio = new();
    private readonly RelogioFake _relogio = new(Dados.Agora);
    private readonly AcessoCriancaService _servico;

    public AcessoCriancaServiceTests()
    {
        _servico = new AcessoCriancaService(_repositorio, _relogio);
    }

    private Task<ResultadoAcessoCrianca> Verificar(string usuarioId, string tipo, string criancaId = Dados.CriancaId) =>
        _servico.VerificarAsync(criancaId, usuarioId, tipo, CancellationToken.None);

    private Task<ResultadoAcessoCrianca> VerificarProfissional(string profissionalId = Dados.Profissional) =>
        Verificar(profissionalId, TiposUsuario.Profissional);

    private void AdicionarCriancaCom(params AutorizacaoAcesso[] autorizacoes) =>
        _repositorio.Adicionar(Dados.NovaCrianca(autorizacoes: autorizacoes));

    [Fact]
    public async Task Responsavel_vinculado_a_crianca_tem_acesso()
    {
        _repositorio.Adicionar(Dados.NovaCrianca());

        var resultado = await Verificar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        Assert.Equal(StatusAcessoCrianca.Permitido, resultado.Status);
        Assert.NotNull(resultado.Crianca);
    }

    [Fact]
    public async Task Responsavel_nao_vinculado_a_crianca_e_negado()
    {
        _repositorio.Adicionar(Dados.NovaCrianca());

        var resultado = await Verificar(Dados.OutroResponsavel, TiposUsuario.Responsavel);

        Assert.Equal(StatusAcessoCrianca.SemPermissao, resultado.Status);
        Assert.Null(resultado.Crianca);
    }

    [Fact]
    public async Task Crianca_inexistente_retorna_nao_encontrada()
    {
        var resultado = await Verificar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel);

        Assert.Equal(StatusAcessoCrianca.CriancaNaoEncontrada, resultado.Status);
    }

    [Theory]
    [InlineData("abc")]
    [InlineData("123")]
    [InlineData("650000000000000000000zzz")]
    public async Task Id_que_nao_e_objectid_retorna_nao_encontrada_sem_consultar_o_banco(string criancaId)
    {
        var resultado = await Verificar(Dados.ResponsavelVinculado, TiposUsuario.Responsavel, criancaId);

        Assert.Equal(StatusAcessoCrianca.CriancaNaoEncontrada, resultado.Status);
        Assert.Equal(0, _repositorio.Consultas);
    }

    [Theory]
    [InlineData("administrador")]
    [InlineData("")]
    public async Task Perfil_desconhecido_e_negado(string tipo)
    {
        AdicionarCriancaCom(Dados.Aprovada(Dados.Agora));

        var resultado = await Verificar(Dados.Profissional, tipo);

        Assert.Equal(StatusAcessoCrianca.SemPermissao, resultado.Status);
    }

    [Fact]
    public async Task Profissional_sem_solicitacao_nao_tem_acesso()
    {
        AdicionarCriancaCom();

        var resultado = await VerificarProfissional();

        Assert.Equal(StatusAcessoCrianca.AutorizacaoNaoConcedida, resultado.Status);
        Assert.Null(resultado.Crianca);
    }

    [Fact]
    public async Task Profissional_com_solicitacao_pendente_nao_tem_acesso()
    {
        AdicionarCriancaCom(Dados.Pendente(Dados.Agora.AddMinutes(-10)));

        var resultado = await VerificarProfissional();

        Assert.Equal(StatusAcessoCrianca.AutorizacaoNaoConcedida, resultado.Status);
    }

    [Fact]
    public async Task Profissional_com_solicitacao_negada_nao_tem_acesso()
    {
        AdicionarCriancaCom(Dados.Negada(Dados.Agora.AddMinutes(-10)));

        var resultado = await VerificarProfissional();

        Assert.Equal(StatusAcessoCrianca.AutorizacaoNaoConcedida, resultado.Status);
    }

    [Fact]
    public async Task Profissional_com_aprovacao_dentro_do_prazo_tem_acesso()
    {
        AdicionarCriancaCom(Dados.Aprovada(Dados.Agora.AddMinutes(-30)));

        var resultado = await VerificarProfissional();

        Assert.Equal(StatusAcessoCrianca.Permitido, resultado.Status);
        Assert.NotNull(resultado.Crianca);
    }

    [Fact]
    public async Task Aprovacao_vale_por_2_horas_e_expira_no_instante_limite()
    {
        AdicionarCriancaCom(Dados.Aprovada(Dados.Agora));

        _relogio.Avancar(Dados.DuasHoras - TimeSpan.FromSeconds(1));
        Assert.Equal(StatusAcessoCrianca.Permitido, (await VerificarProfissional()).Status);

        _relogio.Avancar(TimeSpan.FromSeconds(1));
        Assert.Equal(StatusAcessoCrianca.AutorizacaoExpirada, (await VerificarProfissional()).Status);
    }

    [Fact]
    public async Task Aprovacao_de_outro_profissional_nao_libera_acesso()
    {
        AdicionarCriancaCom(Dados.Aprovada(Dados.Agora, Dados.OutroProfissional));

        var resultado = await VerificarProfissional();

        Assert.Equal(StatusAcessoCrianca.AutorizacaoNaoConcedida, resultado.Status);
    }

    [Fact]
    public async Task Aprovacao_vale_somente_para_a_crianca_autorizada()
    {
        const string outraCrianca = "650000000000000000000102";
        AdicionarCriancaCom(Dados.Aprovada(Dados.Agora));
        _repositorio.Adicionar(Dados.NovaCrianca(id: outraCrianca));

        var resultado = await Verificar(Dados.Profissional, TiposUsuario.Profissional, outraCrianca);

        Assert.Equal(StatusAcessoCrianca.AutorizacaoNaoConcedida, resultado.Status);
    }

    [Fact]
    public async Task Nova_solicitacao_pendente_apos_aprovacao_vencida_e_tratada_como_nao_concedida()
    {
        AdicionarCriancaCom(
            Dados.Aprovada(Dados.Agora.AddHours(-3)),
            Dados.Pendente(Dados.Agora.AddMinutes(-5)));

        var resultado = await VerificarProfissional();

        Assert.Equal(StatusAcessoCrianca.AutorizacaoNaoConcedida, resultado.Status);
    }
}
