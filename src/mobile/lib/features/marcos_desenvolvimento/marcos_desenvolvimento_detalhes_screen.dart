import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/marcos_desenvolvimento_models.dart';
import '../../core/widgets/imuni_card.dart';
import '../perfil/perfil_screen.dart';
import 'marcos_desenvolvimento_comum.dart';

class MarcosDesenvolvimentoDetalhesScreen extends StatefulWidget {
  const MarcosDesenvolvimentoDetalhesScreen({
    super.key,
    required this.token,
    required this.criancaId,
    this.nomeCrianca,
    this.aoSessaoExpirada,
    this.resolverServidor = PerfilScreen.resolverServidorPadrao,
    this.criarApi = criarMarcosDesenvolvimentoApiPadrao,
  });

  final String token;
  final String criancaId;
  final String? nomeCrianca;
  final void Function()? aoSessaoExpirada;

  final Future<String?> Function() resolverServidor;
  final CriarMarcosDesenvolvimentoApi criarApi;

  @override
  State<MarcosDesenvolvimentoDetalhesScreen> createState() =>
      _MarcosDesenvolvimentoDetalhesScreenState();
}

class _MarcosDesenvolvimentoDetalhesScreenState
    extends State<MarcosDesenvolvimentoDetalhesScreen> {
  List<AvaliacaoMarcosDesenvolvimento>? _avaliacoes;
  String? _erro;
  bool _carregando = true;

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
      final avaliacoes = await carregarMarcosDesenvolvimento(
        token: widget.token,
        criancaId: widget.criancaId,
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

  String _formatarData(DateTime data) =>
      '${data.day.toString().padLeft(2, '0')}/'
      '${data.month.toString().padLeft(2, '0')}/${data.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.nomeCrianca == null
              ? 'Marcos do desenvolvimento'
              : 'Marcos · ${widget.nomeCrianca}',
        ),
      ),
      body: SafeArea(child: _conteudo(context)),
    );
  }

  Widget _conteudo(BuildContext context) {
    final theme = context.theme;

    if (_carregando) {
      return const Center(child: FCircularProgress());
    }

    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Text(_erro!),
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

    final avaliacoes = _avaliacoes ?? const [];

    if (avaliacoes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Nenhuma avaliação de desenvolvimento registrada.',
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (widget.nomeCrianca != null) ...[
          Text(widget.nomeCrianca!, style: theme.typography.body.sm),
          const SizedBox(height: 8),
        ],
        Text(
          'Histórico de avaliações',
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        const SizedBox(height: 16),
        for (final avaliacao in avaliacoes) ...[
          ImuniCard(
            titulo: avaliacao.faixaEtaria,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Text(
                  'Data da avaliação: ${_formatarData(avaliacao.dataAvaliacao)}',
                ),
                const Divider(),
                for (final marco in avaliacao.marcos)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        marco.atingido
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined,
                        color: marco.atingido
                            ? theme.colors.primary
                            : theme.colors.mutedForeground,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(marco.descricao)),
                    ],
                  ),
                if (avaliacao.observacoes != null &&
                    avaliacao.observacoes!.isNotEmpty) ...[
                  const Divider(),
                  Text(
                    'Observações do profissional',
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                  Text(avaliacao.observacoes!),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
