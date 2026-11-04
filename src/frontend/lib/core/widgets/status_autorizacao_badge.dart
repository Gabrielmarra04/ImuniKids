import 'package:material_ui/material_ui.dart';

import '../models/autorizacao_models.dart';
import 'status_badge.dart';

/// Selo da situação de uma autorização de acesso (RF-111), com rótulo e cor
/// próprios para cada status.
class StatusAutorizacaoBadge extends StatelessWidget {
  const StatusAutorizacaoBadge({super.key, required this.status});

  final StatusAutorizacao status;

  static String rotulo(StatusAutorizacao status) => switch (status) {
    StatusAutorizacao.pendente => 'Aguardando resposta',
    StatusAutorizacao.aprovado => 'Aprovado',
    StatusAutorizacao.negado => 'Negado',
    StatusAutorizacao.expirado => 'Expirado',
  };

  @override
  Widget build(BuildContext context) => StatusBadge(
    texto: rotulo(status),
    status: switch (status) {
      StatusAutorizacao.pendente => ImuniStatus.info,
      StatusAutorizacao.aprovado => ImuniStatus.ok,
      StatusAutorizacao.negado => ImuniStatus.alerta,
      StatusAutorizacao.expirado => ImuniStatus.neutro,
    },
  );
}
