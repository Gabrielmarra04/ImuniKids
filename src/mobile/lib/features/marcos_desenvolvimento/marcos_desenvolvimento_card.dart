import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/marcos_desenvolvimento_models.dart';
import '../../core/widgets/imuni_card.dart';
import '../perfil/perfil_screen.dart';
import 'marcos_desenvolvimento_comum.dart';
import 'marcos_desenvolvimento_detalhes_screen.dart';

class MarcosDesenvolvimentoCard extends StatefulWidget {
  const MarcosDesenvolvimentoCard({
    super.key,
    required this.token,
    required this.criancaId,
    this.nomeCrianca,
    this.aoSessaoExpirada,
    this.resolverServidor = PerfilScreen.resolverServidorPadrao,
    this.criarApi = criarMarcosDesenvolvimentoApiPadrao,
    this.abrirDetalhes,
  });

  final String token;
  final String? criancaId;
  final String? nomeCrianca;
  final void Function()? aoSessaoExpirada;

  final Future<String?> Function() resolverServidor;
  final CriarMarcosDesenvolvimentoApi criarApi;

  final Widget Function()? abrirDetalhes;

  @override
  State<MarcosDesenvolvimentoCard> createState() =>
      _MarcosDesenvolvimentoCardState();
}

class _MarcosDesenvolvimentoCardState extends State<MarcosDesenvolvimentoCard> {
  List<AvaliacaoMarcosDesenvolvimento>? _avaliacoes;
  String? _erro;
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void didUpdateWidget(MarcosDesenvolvimentoCard antigo) {
    super.didUpdateWidget(antigo);

    if (antigo.criancaId != widget.criancaId) {
      _carregar();
    }
  }

  Future<void> _carregar() async {
    final criancaId = widget.criancaId;

    if (criancaId == null) {
      setState(() {
        _carregando = false;
        _erro = null;
        _avaliacoes = const [];
      });
      return;
    }

    setState(() {
      _carregando = true;
      _erro = null;
      _avaliacoes = null;
    });

    try {
      final avaliacoes = await carregarMarcosDesenvolvimento(
        token: widget.token,
        criancaId: criancaId,
        resolverServidor: widget.resolverServidor,
        criarApi: widget.criarApi,
      );

      if (!mounted) return;
      setState(() => _avaliacoes = avaliacoes);
    } catch (e) {
      if (!mounted) return;

      final aviso = widget.aoSessaoExpirada;
      if (e is ApiException && e.statusCode == 401 && aviso != null) {
        aviso();
        return;
      }

      setState(() => _erro = mensagemErroMarcosDesenvolvimento(e));
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  void _abrirDetalhes() {
    final criancaId = widget.criancaId;
    if (criancaId == null) return;

    final tela =
        widget.abrirDetalhes?.call() ??
        MarcosDesenvolvimentoDetalhesScreen(
          token: widget.token,
          criancaId: criancaId,
          nomeCrianca: widget.nomeCrianca,
          aoSessaoExpirada: widget.aoSessaoExpirada,
          resolverServidor: widget.resolverServidor,
          criarApi: widget.criarApi,
        );

    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => tela));
  }

  @override
  Widget build(BuildContext context) {
    return ImuniCard(
      titulo: 'Marcos do desenvolvimento',
      child: _conteudo(context),
    );
  }

  Widget _conteudo(BuildContext context) {
    final theme = context.theme;

    if (_carregando) {
      return const SizedBox(
        height: 100,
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

    final avaliacoes = _avaliacoes ?? const [];

    if (avaliacoes.isEmpty) {
      return Text(
        widget.criancaId == null
            ? 'Cadastre uma criança para acompanhar os marcos do desenvolvimento.'
            : 'Nenhuma avaliação de desenvolvimento registrada ainda. '
                  'Os marcos são avaliados pelo profissional de saúde.',
        style: theme.typography.body.sm.copyWith(
          color: theme.colors.mutedForeground,
        ),
      );
    }

    final ultima = avaliacoes.first;
    final totalMarcos = ultima.marcos.length;
    final atingidos = ultima.marcos.where((m) => m.atingido).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(
          'Última avaliação · ${ultima.faixaEtaria}',
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        Text('$atingidos de $totalMarcos marcos atingidos'),

        Align(
          alignment: Alignment.centerRight,
          child: FButton(
            onPress: _abrirDetalhes,
            child: const Text('Ver avaliações'),
          ),
        ),
      ],
    );
  }
}
