import 'package:material_ui/material_ui.dart';

import '../config/brand_colors.dart';

enum ImuniStatus { ok, alerta, info, neutro }

/// Selo de status: verde (em dia), laranja (atenção), verde-petróleo
/// (em andamento) ou cinza (encerrado).
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.texto, this.status = ImuniStatus.ok});

  final String texto;
  final ImuniStatus status;

  @override
  Widget build(BuildContext context) {
    final (fundo, cor) = switch (status) {
      ImuniStatus.ok => (ImuniColors.success, const Color(0xFFFFFFFF)),
      ImuniStatus.alerta => (ImuniColors.warning, const Color(0xFFFFFFFF)),
      ImuniStatus.info => (ImuniColors.primary, ImuniColors.primaryForeground),
      // Cinza claro com texto escuro: branco sobre o cinza da paleta fica ilegível.
      ImuniStatus.neutro => (ImuniColors.border, ImuniColors.primaryDark),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: cor,
        ),
      ),
    );
  }
}
