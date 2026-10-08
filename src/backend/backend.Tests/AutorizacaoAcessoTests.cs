using ImuniKids.Backend.Models;
using ImuniKids.Backend.Tests.Suporte;

namespace ImuniKids.Backend.Tests;

/// <summary>Status calculado na leitura (tabela "Status da autorizacao" da secao 5.1 do contexto.md).</summary>
public class AutorizacaoAcessoTests
{
    private static readonly DateTime Agora = Dados.Agora;

    [Fact]
    public void Pendente_dentro_do_prazo_continua_pendente_e_nao_libera_acesso()
    {
        var pendente = Dados.Pendente(Agora);

        var depois = Agora.AddHours(2).AddSeconds(-1);

        Assert.Equal(StatusAutorizacao.Pendente, pendente.StatusEm(depois));
        Assert.False(pendente.LiberaAcessoEm(depois));
        Assert.True(pendente.EstaEmAbertoEm(depois));
    }

    [Fact]
    public void Pendente_sem_resposta_em_2_horas_fica_expirada()
    {
        var pendente = Dados.Pendente(Agora);

        var prazo = Agora.AddHours(2);

        Assert.Equal(StatusAutorizacao.Expirado, pendente.StatusEm(prazo));
        Assert.False(pendente.EstaEmAbertoEm(prazo));
    }

    [Fact]
    public void Aprovada_libera_acesso_ate_2_horas_depois_da_resposta()
    {
        var aprovada = Dados.Aprovada(Agora);

        Assert.True(aprovada.LiberaAcessoEm(Agora.AddHours(2).AddSeconds(-1)));
        Assert.Equal(StatusAutorizacao.Aprovado, aprovada.StatusEm(Agora.AddHours(1)));
        Assert.True(aprovada.EstaEmAbertoEm(Agora.AddHours(1)));
    }

    [Fact]
    public void Aprovada_fica_expirada_ao_atingir_a_data_de_expiracao()
    {
        var aprovada = Dados.Aprovada(Agora);

        var expiracao = Agora.AddHours(2);

        Assert.Equal(StatusAutorizacao.Expirado, aprovada.StatusEm(expiracao));
        Assert.False(aprovada.LiberaAcessoEm(expiracao));
        Assert.False(aprovada.EstaEmAbertoEm(expiracao));
    }

    [Fact]
    public void Negada_continua_negada_e_nunca_libera_acesso()
    {
        var negada = Dados.Negada(Agora);

        Assert.Equal(StatusAutorizacao.Negado, negada.StatusEm(Agora.AddDays(1)));
        Assert.False(negada.LiberaAcessoEm(Agora.AddMinutes(1)));
        Assert.False(negada.EstaEmAbertoEm(Agora.AddMinutes(1)));
    }

    [Fact]
    public void Aprovada_sem_data_de_expiracao_nao_libera_acesso()
    {
        var aprovada = Dados.Aprovada(Agora);
        aprovada.DataExpiracao = null;

        Assert.Equal(StatusAutorizacao.Expirado, aprovada.StatusEm(Agora));
        Assert.False(aprovada.LiberaAcessoEm(Agora));
    }

    [Fact]
    public void Pendente_sem_prazo_gravado_e_tratada_como_expirada()
    {
        var pendente = new AutorizacaoAcesso { ProfissionalId = Dados.Profissional, DataSolicitacao = Agora };

        Assert.Equal(StatusAutorizacao.Expirado, pendente.StatusEm(Agora));
    }
}
