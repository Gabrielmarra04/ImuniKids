using ImuniKids.Backend.Models;
using ImuniKids.Backend.Services;
using ImuniKids.Backend.Tests.Suporte;

namespace ImuniKids.Backend.Tests;

public class HistoricoConsultasServiceTests
{
    private static readonly DateOnly DiaDaConsulta = DateOnly.FromDateTime(Dados.Agora);

    private static AutorizacaoAcesso AprovadaEm(DateTime momento, string profissionalId = Dados.Profissional,
        string cnes = Dados.Cnes, string estabelecimento = Dados.Estabelecimento, string nome = Dados.NomeDoProfissional)
    {
        var autorizacao = Dados.Aprovada(momento, profissionalId);
        autorizacao.Cnes = cnes;
        autorizacao.Estabelecimento = estabelecimento;
        autorizacao.ProfissionalNome = nome;
        return autorizacao;
    }

    private static Vacinacao VacinaDa(AutorizacaoAcesso autorizacao, string nome, DateOnly data)
    {
        var vacina = Dados.Vacina(nome, data, profissionalId: autorizacao.ProfissionalId,
            profissionalNome: autorizacao.ProfissionalNome);
        vacina.AutorizacaoId = autorizacao.Id;
        vacina.Cnes = autorizacao.Cnes;
        vacina.Estabelecimento = autorizacao.Estabelecimento;
        return vacina;
    }

    private static RegistroCrescimento MedidaDa(AutorizacaoAcesso autorizacao, DateOnly data) => new()
    {
        DataConsulta = data,
        Peso = 12.4,
        Altura = 87.5,
        PerimetroCefalico = 47.4,
        ProfissionalId = autorizacao.ProfissionalId,
        ProfissionalNome = autorizacao.ProfissionalNome,
        AutorizacaoId = autorizacao.Id,
        Cnes = autorizacao.Cnes,
        Estabelecimento = autorizacao.Estabelecimento
    };

    [Fact]
    public void Junta_os_registros_do_profissional_no_mesmo_dia_em_uma_consulta()
    {
        var aprovacao = AprovadaEm(Dados.Agora);
        var crianca = Dados.NovaCrianca(
            vacinacoes: new[] { VacinaDa(aprovacao, "Hepatite A", DiaDaConsulta) },
            autorizacoes: new[] { aprovacao });
        crianca.Crescimento.Add(MedidaDa(aprovacao, DiaDaConsulta));
        crianca.MarcosDesenvolvimento.Add(new MarcoDesenvolvimento
        {
            FaixaEtaria = "2 anos",
            DataAvaliacao = DiaDaConsulta,
            ProfissionalId = Dados.Profissional,
            AutorizacaoId = aprovacao.Id,
            Cnes = Dados.Cnes,
            Estabelecimento = Dados.Estabelecimento,
            Observacoes = "Acompanhar fala.",
            Marcos = new List<MarcoAvaliado>
            {
                new() { Descricao = "Corre", Atingido = true },
                new() { Descricao = "Forma frases", Atingido = false }
            }
        });

        var consulta = Assert.Single(HistoricoConsultasService.Montar(crianca));

        Assert.Equal(DiaDaConsulta, consulta.Data);
        Assert.Equal(Dados.Agora, consulta.LiberadoEm);
        Assert.Equal(DateTimeKind.Utc, consulta.LiberadoEm!.Value.Kind);
        Assert.Equal(28, consulta.IdadeMeses);
        Assert.Equal(Dados.Profissional, consulta.Profissional.Id);
        Assert.Equal(Dados.NomeDoProfissional, consulta.Profissional.Nome);
        Assert.Equal(Dados.Cnes, consulta.Cnes);
        Assert.Equal(Dados.Estabelecimento, consulta.Estabelecimento);
        Assert.Equal("Hepatite A", Assert.Single(consulta.Vacinas).Vacina);
        Assert.NotNull(consulta.Crescimento);
        Assert.Equal(16.2, consulta.Crescimento!.Imc);

        var marco = Assert.Single(consulta.Marcos);
        Assert.Equal(1, marco.Atingidos);
        Assert.Equal(2, marco.Total);
        Assert.Equal(new[] { "Forma frases" }, marco.NaoAtingidos);
        Assert.Equal("Acompanhar fala.", marco.Observacoes);
        Assert.Empty(consulta.Anexos);
    }

    [Fact]
    public void Ordena_da_consulta_mais_recente_para_a_mais_antiga()
    {
        var antiga = AprovadaEm(Dados.Agora.AddMonths(-3));
        var recente = AprovadaEm(Dados.Agora);
        var crianca = Dados.NovaCrianca(
            vacinacoes: new[]
            {
                VacinaDa(antiga, "Triplice viral", DateOnly.FromDateTime(antiga.DataResposta!.Value)),
                VacinaDa(recente, "Hepatite A", DiaDaConsulta)
            },
            autorizacoes: new[] { antiga, recente });

        var consultas = HistoricoConsultasService.Montar(crianca);

        Assert.Equal(new[] { DiaDaConsulta, DiaDaConsulta.AddMonths(-3) }, consultas.Select(c => c.Data));
    }

    [Fact]
    public void Profissionais_diferentes_no_mesmo_dia_sao_consultas_separadas()
    {
        var primeira = AprovadaEm(Dados.Agora.AddHours(-3));
        var segunda = AprovadaEm(Dados.Agora, Dados.OutroProfissional, "0099999", "UBS Norte", "Marina Lopes");
        var crianca = Dados.NovaCrianca(
            vacinacoes: new[]
            {
                VacinaDa(primeira, "Hepatite A", DiaDaConsulta),
                VacinaDa(segunda, "Varicela", DiaDaConsulta)
            },
            autorizacoes: new[] { primeira, segunda });

        var consultas = HistoricoConsultasService.Montar(crianca);

        Assert.Equal(2, consultas.Count);
        Assert.Equal("Marina Lopes", consultas[0].Profissional.Nome);
        Assert.Equal("UBS Norte", consultas[0].Estabelecimento);
        Assert.Equal(Dados.NomeDoProfissional, consultas[1].Profissional.Nome);
    }

    [Fact]
    public void Registro_antigo_sem_cnes_usa_a_aprovacao_mais_proxima_e_fica_sem_horario_em_outro_dia()
    {
        var longe = AprovadaEm(Dados.Agora.AddDays(-60), cnes: "1111111", estabelecimento: "UBS Antiga");
        var perto = AprovadaEm(Dados.Agora.AddDays(-2));
        var legado = Dados.Vacina("Hepatite A", DiaDaConsulta);
        var crianca = Dados.NovaCrianca(vacinacoes: new[] { legado }, autorizacoes: new[] { longe, perto });

        var consulta = Assert.Single(HistoricoConsultasService.Montar(crianca));

        Assert.Equal(Dados.Cnes, consulta.Cnes);
        Assert.Equal(Dados.Estabelecimento, consulta.Estabelecimento);
        Assert.Null(consulta.LiberadoEm);
    }

    [Fact]
    public void Registro_sem_nenhuma_autorizacao_fica_sem_unidade()
    {
        var crianca = Dados.NovaCrianca(vacinacoes: new[] { Dados.Vacina("Hepatite A", DiaDaConsulta) });

        var consulta = Assert.Single(HistoricoConsultasService.Montar(crianca));

        Assert.Null(consulta.Cnes);
        Assert.Null(consulta.Estabelecimento);
        Assert.Null(consulta.LiberadoEm);
        Assert.Equal(Dados.NomeDoProfissional, consulta.Profissional.Nome);
    }

    [Fact]
    public void Usa_o_horario_de_brasilia_para_casar_a_aprovacao_com_a_data()
    {
        // 29/09 01:30 em UTC ainda e 28/09 22:30 em Brasilia.
        var aprovacao = AprovadaEm(new DateTime(2026, 9, 29, 1, 30, 0, DateTimeKind.Utc));
        var crianca = Dados.NovaCrianca(
            vacinacoes: new[] { VacinaDa(aprovacao, "Hepatite A", new DateOnly(2026, 9, 28)) },
            autorizacoes: new[] { aprovacao });

        var consulta = Assert.Single(HistoricoConsultasService.Montar(crianca));

        Assert.Equal(aprovacao.DataResposta, consulta.LiberadoEm);
    }

    [Fact]
    public void Registros_do_responsavel_ficam_fora_do_historico()
    {
        var aprovacao = AprovadaEm(Dados.Agora);
        var vacinaDoResponsavel = Dados.Vacina("BCG", DiaDaConsulta, profissionalId: string.Empty, profissionalNome: null);
        var crianca = Dados.NovaCrianca(vacinacoes: new[] { vacinaDoResponsavel }, autorizacoes: new[] { aprovacao });
        crianca.Anexos.Add(new Anexo { NomeArquivo = "certidao.pdf", EnviadoPor = Dados.ResponsavelVinculado, DataUpload = Dados.Agora });

        Assert.Empty(HistoricoConsultasService.Montar(crianca));
    }

    [Fact]
    public void Anexo_enviado_pelo_profissional_entra_na_consulta_do_dia()
    {
        var aprovacao = AprovadaEm(Dados.Agora);
        var crianca = Dados.NovaCrianca(
            vacinacoes: new[] { VacinaDa(aprovacao, "Hepatite A", DiaDaConsulta) },
            autorizacoes: new[] { aprovacao });
        crianca.Anexos.Add(new Anexo
        {
            NomeArquivo = "receita.pdf",
            TipoConteudo = "application/pdf",
            TamanhoBytes = 2048,
            EnviadoPor = Dados.Profissional,
            DataUpload = Dados.Agora.AddMinutes(10),
            AutorizacaoId = aprovacao.Id,
            Cnes = Dados.Cnes,
            Estabelecimento = Dados.Estabelecimento
        });

        var consulta = Assert.Single(HistoricoConsultasService.Montar(crianca));

        var anexo = Assert.Single(consulta.Anexos);
        Assert.Equal("receita.pdf", anexo.NomeArquivo);
        Assert.Equal(2048, anexo.TamanhoBytes);
    }

    [Fact]
    public async Task Responsavel_vinculado_ve_o_historico_e_outro_responsavel_nao()
    {
        var repositorio = new CriancaRepositoryFake();
        var aprovacao = AprovadaEm(Dados.Agora);
        repositorio.Adicionar(Dados.NovaCrianca(
            vacinacoes: new[] { VacinaDa(aprovacao, "Hepatite A", DiaDaConsulta) },
            autorizacoes: new[] { aprovacao }));
        var servico = new HistoricoConsultasService(new AcessoCriancaService(repositorio, new RelogioFake(Dados.Agora)));

        var vinculado = await servico.ListarAsync(
            Dados.CriancaId, Dados.ResponsavelVinculado, TiposUsuario.Responsavel, CancellationToken.None);
        var outro = await servico.ListarAsync(
            Dados.CriancaId, Dados.OutroResponsavel, TiposUsuario.Responsavel, CancellationToken.None);

        Assert.Equal(StatusAcessoCrianca.Permitido, vinculado.Status);
        Assert.Single(vinculado.Consultas);
        Assert.Equal(StatusAcessoCrianca.SemPermissao, outro.Status);
        Assert.Empty(outro.Consultas);
    }
}
