import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/brand_colors.dart';
import '../../core/models/crescimento_models.dart';
import '../../core/widgets/imuni_card.dart';
import '../perfil/perfil_screen.dart';
import 'crescimento_comum.dart';
import 'grafico_linha.dart';

// Detalhes do crescimento (RF-108): só leitura, o registro é feito na web pelo profissional
class CrescimentoDetalhesScreen extends StatefulWidget {
  const CrescimentoDetalhesScreen({
    super.key,
    required this.token,
    required this.criancaId,
    this.nomeCrianca,
    this.resolverServidor = PerfilScreen.resolverServidorPadrao,
    this.criarApi = criarCrescimentoApiPadrao,
  });

  final String token;
  final String criancaId;
  final String? nomeCrianca;

  final Future<String?> Function() resolverServidor;
  final CriarCrescimentoApi criarApi;

  @override
  State<CrescimentoDetalhesScreen> createState() =>
      _CrescimentoDetalhesScreenState();
}

class _CrescimentoDetalhesScreenState extends State<CrescimentoDetalhesScreen> {
  List<CrescimentoItem>? _itens;
  String? _erro;
  bool _carregando = true;
  int _selecionado = 0;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final itens = await carregarCrescimento(
        token: widget.token,
        criancaId: widget.criancaId,
        resolverServidor: widget.resolverServidor,
        criarApi: widget.criarApi,
      );
      if (!mounted) return;
      setState(() => _itens = itens);
    } catch (e) {
      if (!mounted) return;
      setState(() => _erro = mensagemErroCrescimento(e));
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: FHeader.nested(
        title: const Text('Crescimento'),
        prefixes: [
          FHeaderAction.back(onPress: () => Navigator.of(context).maybePop()),
        ],
      ),
      child: SafeArea(child: _conteudo(context)),
    );
  }

  Widget _conteudo(BuildContext context) {
    final theme = context.theme;

    if (_carregando) {
      return const Center(child: FCircularProgress());
    }

    final erro = _erro;
    if (erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Text(erro, textAlign: TextAlign.center),
              FButton(
                onPress: _carregar,
                variant: .outline,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final itens = _itens ?? const <CrescimentoItem>[];
    final nome = widget.nomeCrianca;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (nome != null)
            Text(
              nome,
              style: theme.typography.display.xl.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          if (itens.isEmpty)
            ImuniCard(
              titulo: 'Crescimento',
              child: Text(
                'Nenhuma medição registrada ainda. As medidas são registradas '
                'pelo profissional de saúde na consulta.',
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            )
          else ...[
            _graficoComIndicadores(itens),
            _ultimaMedicao(itens.last),
            _historico(itens),
          ],
        ],
      ),
    );
  }

  Widget _graficoComIndicadores(List<CrescimentoItem> itens) {
    final indicador = indicadoresCrescimento[_selecionado];

    return ImuniCard(
      titulo: 'Curva de crescimento — ${indicador.titulo}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          // ChoiceChip precisa de um Material acima dele (o FScaffold não tem)
          Material(
            type: MaterialType.transparency,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < indicadoresCrescimento.length; i++)
                  ChoiceChip(
                    label: Text(indicadoresCrescimento[i].nome),
                    selected: i == _selecionado,
                    selectedColor: ImuniColors.primary,
                    checkmarkColor: ImuniColors.primaryForeground,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: i == _selecionado
                          ? ImuniColors.primaryForeground
                          : ImuniColors.primaryDark,
                    ),
                    onSelected: (_) => setState(() => _selecionado = i),
                  ),
              ],
            ),
          ),
          GraficoLinha(
            pontos: pontosDe(itens, indicador),
            cor: ImuniColors.primary,
            corGrade: ImuniColors.border,
            corTexto: ImuniColors.textMuted,
            altura: 240,
            maxRotulos: 4,
          ),
        ],
      ),
    );
  }

  Widget _ultimaMedicao(CrescimentoItem ultima) {
    return ImuniCard(titulo: 'Última medição', child: _linhasDaMedicao(ultima));
  }

  Widget _historico(List<CrescimentoItem> itens) {
    // mais recente primeiro
    final ordem = itens.reversed.toList();

    return ImuniCard(
      titulo: 'Histórico de medições',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < ordem.length; i++) ...[
            if (i > 0) const Divider(height: 24, color: ImuniColors.border),
            _linhasDaMedicao(ordem[i]),
          ],
        ],
      ),
    );
  }

  Widget _linhasDaMedicao(CrescimentoItem m) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          dataCompleta(m.dataConsulta),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: ImuniColors.primaryDark,
          ),
        ),
        Text('Idade: ${m.idadeMeses} meses'),
        Text('Peso: ${numero(m.peso)} kg · Altura: ${numero(m.altura)} cm'),
        Text(
          'IMC: ${m.imc == null ? '—' : numero(m.imc!)} · '
          'Perímetro cefálico: ${numero(m.perimetroCefalico)} cm',
        ),
      ],
    );
  }
}
