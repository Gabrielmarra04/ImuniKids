import 'package:material_ui/material_ui.dart';

import '../config/brand_colors.dart';

/// Cartão branco usado nas telas de autenticação (mesmo padrão do portal web
/// em `src/frontend/lib/core/widgets/imuni_card.dart`).
class ImuniCard extends StatelessWidget {
  const ImuniCard({super.key, required this.child, this.titulo});

  final Widget child;
  final String? titulo;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ImuniColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ImuniColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (titulo != null) ...[
            Text(
              titulo!,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: ImuniColors.primaryDark,
              ),
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}
