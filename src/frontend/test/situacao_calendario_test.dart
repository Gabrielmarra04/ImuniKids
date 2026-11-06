import 'package:flutter_test/flutter_test.dart';

import 'package:imunikids_web/core/models/vacinacao_models.dart';
import 'package:imunikids_web/features/vacinacao/situacao_calendario.dart';

Vacinacao _vacina(String vacina, String dose, DateTime data) => Vacinacao(
  id: 'v-$vacina',
  vacina: vacina,
  dataAplicacao: data,
  lote: 'L1',
  dose: dose,
);

void main() {
  group('somarMeses', () {
    test('não estoura o dia no fim do mês', () {
      expect(somarMeses(DateTime(2023, 1, 31), 1), DateTime(2023, 2, 28));
      expect(somarMeses(DateTime(2024, 1, 31), 1), DateTime(2024, 2, 29));
    });

    test('passa de ano', () {
      expect(somarMeses(DateTime(2026, 11, 10), 4), DateTime(2027, 3, 10));
    });
  });

  group('montarCalendario e proximaDose', () {
    final nascimento = DateTime(2026, 1, 10);
    final hoje = DateTime(2026, 3, 1);

    test('marca aplicada, atrasada e pendente', () {
      final calendario = montarCalendario(
        nascimento: nascimento,
        hoje: hoje,
        historico: [_vacina('BCG', 'Dose única', DateTime(2026, 1, 10))],
      );

      ItemCalendario item(String vacina, String dose) => calendario
          .firstWhere((i) => i.vacina == vacina && i.dose == dose);

      expect(item('BCG', 'Dose única').status, StatusDose.aplicada);
      expect(item('BCG', 'Dose única').aplicadaEm, DateTime(2026, 1, 10));
      expect(item('Hepatite B', '1ª dose').status, StatusDose.atrasada);
      expect(item('Penta (DTP+Hib+HB)', '1ª dose').status, StatusDose.pendente);
      expect(item('Penta (DTP+Hib+HB)', '1ª dose').previstaPara, DateTime(2026, 3, 10));
    });

    test('a próxima dose é a primeira que não foi aplicada', () {
      final calendario = montarCalendario(
        nascimento: nascimento,
        hoje: hoje,
        historico: [_vacina('BCG', 'Dose única', DateTime(2026, 1, 10))],
      );

      final proxima = proximaDose(calendario);

      expect(proxima?.vacina, 'Hepatite B');
      expect(proxima?.dose, '1ª dose');
    });

    test('compara sem acento e sem diferença de maiúscula', () {
      final calendario = montarCalendario(
        nascimento: nascimento,
        hoje: hoje,
        historico: [_vacina('bcg', 'Unica', DateTime(2026, 1, 10))],
      );

      expect(calendario.first.status, StatusDose.aplicada);
    });

    test('sem histórico, a próxima é a primeira do calendário', () {
      final calendario = montarCalendario(
        nascimento: nascimento,
        hoje: hoje,
        historico: const [],
      );

      expect(proximaDose(calendario)?.vacina, 'BCG');
    });
  });
}