import 'package:flutter_test/flutter_test.dart';
import 'package:imunikids_web/core/models/autorizacao_models.dart';
import 'package:imunikids_web/features/painel/indicadores_painel.dart';
import 'package:material_ui/material_ui.dart';

// Data fixa para os testes não dependerem do dia em que rodam.
final _agora = DateTime(2026, 11, 8, 12);

SolicitacaoDoProfissional _solicitacao({
  required String id,
  required String criancaId,
  required StatusAutorizacao status,
  DateTime? dataResposta,
  DateTime? dataExpiracao,
}) {
  return SolicitacaoDoProfissional(
    id: id,
    criancaId: criancaId,
    nomeCrianca: 'Criança $criancaId',
    status: status,
    dataSolicitacao: DateTime(2026, 11, 8, 8),
    prazoResposta: DateTime(2026, 11, 8, 10),
    dataResposta: dataResposta,
    dataExpiracao: dataExpiracao,
  );
}

void main() {
  group('calcularIndicadores', () {
    test('lista vazia zera o número', () {
      final r = calcularIndicadores([], agora: _agora);

      expect(r.atendidosHoje, 0);
    });

    test('conta criança com acesso aprovado hoje', () {
      final r = calcularIndicadores([
        _solicitacao(
          id: '1',
          criancaId: 'a',
          status: StatusAutorizacao.aprovado,
          dataResposta: DateTime(2026, 11, 8, 9),
          dataExpiracao: DateTime(2026, 11, 8, 11),
        ),
      ], agora: _agora);

      expect(r.atendidosHoje, 1);
    });

    test('acesso aprovado hoje que já expirou ainda conta', () {
      final r = calcularIndicadores([
        _solicitacao(
          id: '1',
          criancaId: 'a',
          status: StatusAutorizacao.expirado,
          dataResposta: DateTime(2026, 11, 8, 7),
          dataExpiracao: DateTime(2026, 11, 8, 9),
        ),
      ], agora: _agora);

      expect(r.atendidosHoje, 1);
    });

    test('a mesma criança duas vezes conta uma só', () {
      final r = calcularIndicadores([
        _solicitacao(
          id: '1',
          criancaId: 'a',
          status: StatusAutorizacao.expirado,
          dataResposta: DateTime(2026, 11, 8, 7),
          dataExpiracao: DateTime(2026, 11, 8, 9),
        ),
        _solicitacao(
          id: '2',
          criancaId: 'a',
          status: StatusAutorizacao.aprovado,
          dataResposta: DateTime(2026, 11, 8, 10),
          dataExpiracao: DateTime(2026, 11, 8, 12),
        ),
      ], agora: _agora);

      expect(r.atendidosHoje, 1);
    });

    test('solicitação pendente não conta como atendida', () {
      final r = calcularIndicadores([
        _solicitacao(
          id: '1',
          criancaId: 'a',
          status: StatusAutorizacao.pendente,
        ),
      ], agora: _agora);

      expect(r.atendidosHoje, 0);
    });

    test('solicitação negada hoje não conta como atendida', () {
      final r = calcularIndicadores([
        _solicitacao(
          id: '1',
          criancaId: 'a',
          status: StatusAutorizacao.negado,
          dataResposta: DateTime(2026, 11, 8, 9),
        ),
      ], agora: _agora);

      expect(r.atendidosHoje, 0);
    });

    test('acesso aprovado ontem não conta', () {
      final r = calcularIndicadores([
        _solicitacao(
          id: '1',
          criancaId: 'a',
          status: StatusAutorizacao.expirado,
          dataResposta: DateTime(2026, 11, 7, 9),
          dataExpiracao: DateTime(2026, 11, 7, 11),
        ),
      ], agora: _agora);

      expect(r.atendidosHoje, 0);
    });
  });

  group('IndicadoresPainel', () {
    testWidgets('mostra o número e o título', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: IndicadoresPainel(
              indicadores: IndicadoresDoDia(atendidosHoje: 3),
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('indicador-atendidos')), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Crianças atendidas hoje'), findsOneWidget);
      expect(find.text('Autorizações pendentes'), findsNothing);
    });
  });
}