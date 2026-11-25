import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/historico_models.dart';
import '../perfil/perfil_screen.dart';
import 'historico_comum.dart';
import 'historico_detalhe_screen.dart';

/// RF-119: aba Histórico
class HistoricoScreen extends StatefulWidget {
  const HistoricoScreen({
    super.key,
    required this.token,
    required this.criancaId,
    required this.nomeCrianca,
    this.dataNascimento,
    this.aoSessaoExpirada,
    this.resolverServidor = PerfilScreen.resolverServidorPadrao,
    this.criarApi = criarHistoricoApiPadrao,
    this.salvarAnexo,
  });

  final String token;
  final String criancaId;
  final String nomeCrianca;
  final DateTime? dataNascimento;
  final void Function()? aoSessaoExpirada;
  final Future<String?> Function() resolverServidor;
  final CriarHistoricoApi criarApi;

  final SalvarAnexoDaConsulta? salvarAnexo;

  @override
  State<HistoricoScreen> createState() => _HistoricoScreenState();
}

class _HistoricoScreenState extends State<HistoricoScreen> {
  List<ConsultaHistorico>? _consultas;
  String? _erro;
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = _consultas == null;
      _erro = null;
    });

    try {
      final consultas = await carregarHistorico(
        token: widget.token,
        criancaId: widget.criancaId,
        resolverServidor: widget.resolverServidor,
        criarApi: widget.criarApi,
      );
      if (!mounted) return;
      setState(() => _consultas = consultas);
    } catch (e) {
      if (!mounted) return;

      final aviso = widget.aoSessaoExpirada;
      if (e is ApiException && e.statusCode == 401 && aviso != null) {
        aviso();
        return;
      }

      setState(() => _erro = mensagemErroHistorico(e));
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  String get _primeiroNome =>
      widget.nomeCrianca.trim().split(RegExp(r'\s+')).first;

  Future<void> _abrir(ConsultaHistorico consulta) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HistoricoDetalheScreen(
          consulta: consulta,
          nomeCrianca: _primeiroNome,
          token: widget.token,
          criancaId: widget.criancaId,
          resolverServidor: widget.resolverServidor,
          salvarAnexo: widget.salvarAnexo,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final nascimento = widget.dataNascimento;
    final subtitulo = nascimento == null
        ? _primeiroNome
        : '$_primeiroNome · ${idadePorExtenso(mesesDesde(nascimento))}';

    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        children: [
          Text(
            'Histórico',
            style: theme.typography.display.md.copyWith(
              color: ImuniColors.primaryDark,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitulo,
            style: theme.typography.body.md.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const SizedBox(height: 24),
          ..._conteudo(context),
        ],
      ),
    );
  }

  List<Widget> _conteudo(BuildContext context) {
    final theme = context.theme;

    if (_carregando) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 48),
          child: Center(child: FCircularProgress()),
        ),
      ];
    }

    if (_erro != null) {
      return [
        Text(_erro!, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Center(
          child: FButton(
            onPress: _carregar,
            variant: .outline,
            child: const Text('Tentar novamente'),
          ),
        ),
      ];
    }

    final consultas = _consultas ?? const [];
    if (consultas.isEmpty) {
      return [
        Text(
          'Nenhuma consulta registrada ainda. As consultas aparecem aqui '
          'quando um profissional de saúde registra vacinas, medidas, marcos '
          'do desenvolvimento ou anexos de $_primeiroNome.',
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
      ];
    }

    return [
      for (var i = 0; i < consultas.length; i++)
        _ItemDaLinhaDoTempo(
          consulta: consultas[i],
          primeiro: i == 0,
          ultimo: i == consultas.length - 1,
          aoTocar: () => _abrir(consultas[i]),
        ),
    ];
  }
}

class _ItemDaLinhaDoTempo extends StatelessWidget {
  const _ItemDaLinhaDoTempo({
    required this.consulta,
    required this.primeiro,
    required this.ultimo,
    required this.aoTocar,
  });

  final ConsultaHistorico consulta;
  final bool primeiro;
  final bool ultimo;
  final VoidCallback aoTocar;

  static const _topoDoPonto = 18.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final resumo = consulta.resumo;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 18,
            child: Stack(
              children: [
                if (!(primeiro && ultimo))
                  Positioned(
                    left: 4,
                    width: 2,
                    top: primeiro ? _topoDoPonto : 0,
                    bottom: ultimo ? null : 0,
                    height: ultimo ? _topoDoPonto : null,
                    child: const ColoredBox(color: ImuniColors.border),
                  ),
                Positioned(
                  left: 0,
                  top: _topoDoPonto,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: ImuniColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: aoTocar,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [
                              Text(
                                dataDaLista(consulta.data),
                                style: theme.typography.body.xs.copyWith(
                                  color: theme.colors.mutedForeground,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.7,
                                ),
                              ),
                              Text(
                                consulta.profissionalNome ??
                                    'Profissional não identificado',
                                style: theme.typography.body.md.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                consulta.estabelecimento ??
                                    'Unidade não informada',
                                style: theme.typography.body.sm,
                              ),
                              if (resumo.isNotEmpty)
                                Text(
                                  resumo,
                                  style: theme.typography.body.xs.copyWith(
                                    color: ImuniColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: theme.colors.mutedForeground,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
