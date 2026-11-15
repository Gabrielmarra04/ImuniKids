import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../config/brand_colors.dart';

/// Link de ação em linha usado no rodapé das telas de autenticação.
///
/// Formato do Figma: `«texto de apoio» · «ação»` — por exemplo
/// "Já tenho conta · Entrar" na tela de cadastro e
/// "Não tem conta · Criar conta" na tela de login.
///
/// O texto de apoio usa [ImuniColors.textMuted] (cinza da paleta) e a ação usa
/// `context.theme.colors.primary` (cor da marca), conforme `AGENTS.md`.
class ImuniLink extends StatelessWidget {
  const ImuniLink({
    super.key,
    required this.prefixo,
    required this.acao,
    required this.onPress,
  });

  /// Texto de apoio antes do separador (ex.: `Já tenho conta`).
  final String prefixo;

  /// Rótulo da ação (ex.: `Entrar`, `Criar conta`).
  final String acao;

  /// Callback disparado ao tocar em qualquer ponto do link.
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$prefixo. $acao',
      onTap: onPress,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPress,
        child: Padding(
          // Área de toque confortável (>= 44 dp) sem aumentar o peso visual.
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Text.rich(
            TextSpan(
              text: '$prefixo · ',
              style: const TextStyle(
                color: ImuniColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
              children: [
                TextSpan(
                  text: acao,
                  style: TextStyle(
                    color: context.theme.colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
