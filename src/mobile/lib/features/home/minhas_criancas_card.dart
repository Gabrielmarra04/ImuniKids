import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/brand_colors.dart';
import '../../core/models/home_models.dart';

/// Card "Minhas crianças" da home.
///
/// * os perfis ficam em uma lista horizontal (`ListView.separated`), à
///   esquerda, que rola quando há mais crianças do que cabe na largura;
/// * o botão de adicionar criança fica **sempre visível à direita**;
/// * margem de 5 dp nas laterais/embaixo e 10 dp no topo.
///
/// Usa o resumo `CriancaHome` e os callbacks de seleção/cadastro da home.
class MinhasCriancasCard extends StatelessWidget {
  const MinhasCriancasCard({
    super.key,
    required this.criancas,
    required this.selecionadaId,
    required this.aoSelecionar,
    required this.aoCadastrar,
    required this.aoEditar,
  });

  final List<CriancaHome> criancas;

  final String? selecionadaId;

  final void Function(CriancaHome crianca) aoSelecionar;

  final void Function() aoCadastrar;

  final void Function(CriancaHome crianca) aoEditar;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Container(
      margin: const EdgeInsets.fromLTRB(5, 10, 5, 5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ImuniColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ImuniColors.border),
      ),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 10,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Minhas crianças',
              style: theme.typography.body.sm.copyWith(
                color: ImuniColors.primaryDark,
                fontWeight: .w600,
              ),
            ),
          ),
          if (criancas.isEmpty)
            Row(
              children: [
                // Mensagem de estado vazio, à esquerda do botão "+".
                const Expanded(child: _SemCriancas()),
                _CelulaAdicionar(onPress: aoCadastrar),
              ],
            )
          else
            Row(
              children: [
                // Lista horizontal (antes do botão): rola os perfis quando há
                // mais crianças do que cabe na largura disponível.
                Expanded(
                  child: Stack(
                    alignment: Alignment.centerRight,
                    children: [
                      SizedBox(
                        height: 96,
                        child: ListView.separated(
                          scrollDirection: .horizontal,
                          padding: const EdgeInsets.only(right: 12),
                          itemCount: criancas.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final crianca = criancas[index];
                            return _CelulaCrianca(
                              crianca: crianca,
                              selecionada: crianca.id == selecionadaId,
                              onPress: () => aoSelecionar(crianca),
                              onEditar: () => aoEditar(crianca),
                            );
                          },
                        ),
                      ),
                      // Degradê branco no fim da lista: esconde o perfil que
                      // encostaria na borda do botão "+", sem bloquear o scroll.
                      Positioned(
                        top: 0,
                        bottom: 0,
                        right: 0,
                        width: 28,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  ImuniColors.card.withValues(alpha: 0),
                                  ImuniColors.card,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Botão de adicionar criança sempre alinhado à direita.
                _CelulaAdicionar(onPress: aoCadastrar),
              ],
            ),
        ],
      ),
    );
  }
}

/// Mensagem exibida quando o responsável ainda não cadastrou nenhuma criança.
class _SemCriancas extends StatelessWidget {
  const _SemCriancas();

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 12),
      child: Column(
        mainAxisAlignment: .center,
        crossAxisAlignment: .start,
        spacing: 2,
        children: [
          Text(
            'Nenhuma criança cadastrada',
            style: theme.typography.body.sm.copyWith(
              color: ImuniColors.primaryDark,
              fontWeight: .w600,
            ),
          ),
          Text(
            'Toque em + para cadastrar a primeira criança.',
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

/// Perfil resumido de uma criança ("Joao, 5a").
///
/// Tocar no cartão seleciona a criança (atualiza os dados exibidos na home);
/// o botão circular com lápis abre o cadastro dela para edição.
class _CelulaCrianca extends StatelessWidget {
  const _CelulaCrianca({
    required this.crianca,
    required this.selecionada,
    required this.onPress,
    required this.onEditar,
  });

  final CriancaHome crianca;

  final bool selecionada;

  final VoidCallback onPress;

  final VoidCallback onEditar;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final primary = theme.colors.primary;
    final idade = crianca.idadeCurta();
    final nome = crianca.primeiroNome.isEmpty ? '?' : crianca.primeiroNome;
    final rotulo = idade == null ? nome : '$nome, $idade';

    return SizedBox(
      width: 88,
      height: 96,
      // O badge de editar fica fora do Semantics/GestureDetector do cartão
      // para ter semântica e toque próprios.
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Semantics(
              button: true,
              selected: selecionada,
              label: 'Selecionar ${crianca.nomeCompleto}',
              excludeSemantics: true,
              child: GestureDetector(
                onTap: onPress,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selecionada
                        ? ImuniColors.primary.withValues(alpha: 0.08)
                        : ImuniColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selecionada
                          ? ImuniColors.primary
                          : ImuniColors.border,
                      width: selecionada ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: .center,
                    spacing: 8,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ImuniColors.primary.withValues(alpha: 0.14),
                        ),
                        child: Text(
                          nome.substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: ImuniColors.primaryDark,
                          ),
                        ),
                      ),
                      Text(
                        rotulo,
                        maxLines: 1,
                        overflow: .ellipsis,
                        textAlign: .center,
                        style: theme.typography.body.xs.copyWith(
                          color: ImuniColors.primaryDark,
                          fontWeight: .w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Botão circular de editar, no canto superior direito do cartão.
          Positioned(
            top: 2,
            right: 2,
            child: Semantics(
              button: true,
              label: 'Editar ${crianca.nomeCompleto}',
              excludeSemantics: true,
              child: GestureDetector(
                onTap: onEditar,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ImuniColors.card,
                    shape: BoxShape.circle,
                    border: Border.all(color: ImuniColors.border),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 2,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Icon(FLucideIcons.pencil, size: 13, color: primary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Botão quadrado com o "+". Abre o cadastro de uma nova criança.
class _CelulaAdicionar extends StatelessWidget {
  const _CelulaAdicionar({required this.onPress});

  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final primary = context.theme.colors.primary;

    return Semantics(
      button: true,
      label: 'Cadastrar criança',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onPress,
        behavior: HitTestBehavior.opaque,
        child: CustomPaint(
          // Borda tracejada por cima do fundo branco do botão.
          foregroundPainter: const _DashedBorderPainter(
            color: ImuniColors.border,
            radius: 12,
          ),
          child: Container(
            width: 88,
            height: 96,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ImuniColors.card,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: primary, width: 1.5),
              ),
              child: Icon(FLucideIcons.plus, size: 22, color: primary),
            ),
          ),
        ),
      ),
    );
  }
}

/// Desenha uma borda tracejada (arredondada) usando `PathMetric`.
///
/// O Flutter não tem borda tracejada nativa em `BoxDecoration`; este pintor
/// percorre o contorno do `RRect` e desenha cada traço com [dash] e [gap].
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, this.radius = 12});

  final Color color;
  final double radius;

  static const double _dash = 6;
  static const double _gap = 4;
  static const double _strokeWidth = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;

    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );

    for (final metric in outline.computeMetrics()) {
      var start = 0.0;
      while (start < metric.length) {
        final end = (start + _dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(start, end), paint);
        start = end + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) =>
      old.color != color || old.radius != radius;
}
