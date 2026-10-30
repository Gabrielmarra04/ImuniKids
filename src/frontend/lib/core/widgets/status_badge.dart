import 'package:material_ui/material_ui.dart';

import '../config/brand_colors.dart';

enum ImuniStatus { ok, alerta }

/// Selo de status: verde (em dia) ou laranja (atenção).
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.texto, this.status = ImuniStatus.ok});

  final String texto;
  final ImuniStatus status;

  @override
  Widget build(BuildContext context) {
    final cor = status == ImuniStatus.ok ? ImuniColors.success : ImuniColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFFFFFFFF),
        ),
      ),
    );
  }
}