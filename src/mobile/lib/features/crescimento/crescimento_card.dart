import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/crescimento_models.dart';
import '../../core/widgets/imuni_card.dart';
import '../perfil/perfil_screen.dart';
import 'crescimento_comum.dart';
import 'crescimento_detalhes_screen.dart';
import 'grafico_linha.dart';

// Cartão de crescimento da Home (RF-108): gráfico de peso e botão de detalhes
class CrescimentoCard extends StatefulWidget {
  const CrescimentoCard({
    super.key,
    required this.token,
    required this.criancaId,
    this.nomeCrianca,
    this.aoSessaoExpirada,
    this.resolverServidor = PerfilScreen.resolverServidorPadrao,
    this.criarApi = criarCrescimentoApiPadrao,
    this.abrirDetalhes,
  });

  final String token;
  // sem criança cadastrada o cartão aparece vazio, sem gráfico
  final String? criancaId;
  final String? nomeCrianca;

  // chamado quando a API responde 401
  final void Function()? aoSessaoExpirada;

  final Future<String?> Function() resolverServidor;
  final CriarCrescimentoApi criarApi;

  // troca a tela de detalhes nos testes
  final Widget Function()? abrirDetalhes;

  @override
  State<CrescimentoCard> createState() => _CrescimentoCardState();
}

class _CrescimentoCardState extends State<CrescimentoCard> {
  List<CrescimentoItem>? _itens;
  String? _erro;
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void didUpdateWidget(CrescimentoCard antigo) {
    super.didUpdateWidget(antigo);
    if (antigo.criancaId != widget.criancaId) _carregar();
  }

  Future<void> _carregar() async {
    final criancaId = widget.criancaId;
    if (criancaId == null) {
      setState(() {
        _carregando = false;
        _erro = null;
        _itens = const [];
      });
      return;
    }

    setState(() {
      _carregando = true;
      _erro = null;
      _itens = null;
    });

    try {
      final itens = await carregarCrescimento(
        token: widget.token,
        criancaId: criancaId,
        resolverServidor: widget.resolverServidor,
        criarApi: widget.criarApi,
      );
      if (!mounted) return;
      setState(() => _itens = itens);
    } catch (e) {
      if (!mounted) return;
      final aviso = widget.aoSessaoExpirada;
      if (e is ApiException && e.statusCode == 401 && aviso != null) {
        aviso();
        return;
      }
      setState(() => _erro = mensagemErroCrescimento(e));
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _abrirDetalhes() {
    final criancaId = widget.criancaId;
    if (criancaId == null) return;
    final tela =
        widget.abrirDetalhes?.call() ??
        CrescimentoDetalhesScreen(
          token: widget.token,
          criancaId: criancaId,
          nomeCrianca: widget.nomeCrianca,
          resolverServidor: widget.resolverServidor,
          criarApi: widget.criarApi,
        );
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => tela));
  }

  @override
  Widget build(BuildContext context) {
    return ImuniCard(titulo: 'Crescimento', child: _conteudo(context));
  }

  Widget _conteudo(BuildContext context) {
    final theme = context.theme;

    if (_carregando) {
      return const SizedBox(
        height: 120,
        child: Center(child: FCircularProgress()),
      );
    }

    final erro = _erro;
    if (erro != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(erro),
          FButton(
            onPress: _carregar,
            variant: .outline,
            child: const Text('Tentar novamente'),
          ),
        ],
      );
    }

    final itens = _itens ?? const <CrescimentoItem>[];
    if (itens.isEmpty) {
      return Text(
        widget.criancaId == null
            ? 'Cadastre uma criança para acompanhar o crescimento. As medidas '
                  'são registradas pelo profissional de saúde na consulta.'
            : 'Nenhuma medição registrada ainda. As medidas são registradas '
                  'pelo profissional de saúde na consulta.',
        style: theme.typography.body.sm.copyWith(
          color: theme.colors.mutedForeground,
        ),
      );
    }

    final ultima = itens.last;
    final peso = indicadoresCrescimento.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(
          'Peso por consulta (${peso.titulo})',
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        GraficoLinha(
          pontos: pontosDe(itens, peso),
          cor: ImuniColors.primary,
          corGrade: ImuniColors.border,
          corTexto: ImuniColors.textMuted,
          altura: 200,
          maxRotulos: 3,
        ),
        Text(
          'Última medição: ${dataCompleta(ultima.dataConsulta)} · '
          '${numero(ultima.peso)} kg · ${numero(ultima.altura)} cm',
          style: theme.typography.body.sm,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: FButton(
            onPress: _abrirDetalhes,
            child: const Text('Detalhes do crescimento'),
          ),
        ),
      ],
    );
  }
}
