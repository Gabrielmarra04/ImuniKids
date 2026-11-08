import 'package:material_ui/material_ui.dart';

import '../../core/config/brand_colors.dart';
import '../../core/models/autorizacao_models.dart';

/// Número do resumo do dia mostrado no painel.
class IndicadoresDoDia {
  final int atendidosHoje;

  const IndicadoresDoDia({required this.atendidosHoje});
}

/// Calcula os indicadores a partir da lista de solicitações.
IndicadoresDoDia calcularIndicadores(
  List<SolicitacaoDoProfissional> solicitacoes, {
  DateTime? agora,
}) {
  final hoje = agora ?? DateTime.now();

  final criancasHoje = <String>{};
  for (final s in solicitacoes) {
    final resposta = s.dataResposta;
    if (resposta == null || s.dataExpiracao == null) continue;
    final local = resposta.toLocal();
    final mesmoDia = local.year == hoje.year &&
        local.month == hoje.month &&
        local.day == hoje.day;
    if (mesmoDia) criancasHoje.add(s.criancaId);
  }

  return IndicadoresDoDia(atendidosHoje: criancasHoje.length);
}

class IndicadoresPainel extends StatelessWidget {
  final IndicadoresDoDia indicadores;

  const IndicadoresPainel({super.key, required this.indicadores});

  @override
  Widget build(BuildContext context) {
    return _Indicador(
      chave: const Key('indicador-atendidos'),
      icone: Icons.child_care,
      valor: indicadores.atendidosHoje,
      titulo: 'Crianças atendidas hoje',
    );
  }
}

class _Indicador extends StatelessWidget {
  final Key chave;
  final IconData icone;
  final int valor;
  final String titulo;

  const _Indicador({
    required this.chave,
    required this.icone,
    required this.valor,
    required this.titulo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: chave,
      padding: const EdgeInsets.only(left: 20),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: ImuniColors.border)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: ImuniColors.primary,
            foregroundColor: Colors.white,
            child: Icon(icone),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$valor',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: ImuniColors.primaryDark,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                titulo,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: ImuniColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}