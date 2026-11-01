import 'package:material_ui/material_ui.dart';

import '../config/brand_colors.dart';

/// Botão do protótipo: principal (verde) ou secundário (cinza).
class ImuniButton extends StatelessWidget {
  const ImuniButton({
    super.key,
    required this.texto,
    required this.onPressed,
    this.principal = true,
  });

  final String texto;
  final VoidCallback? onPressed;
  final bool principal;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: principal ? ImuniColors.primary : ImuniColors.background,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Text(
            texto,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: principal ? ImuniColors.primaryForeground : ImuniColors.primaryDark,
            ),
          ),
        ),
      ),
    );
  }
}