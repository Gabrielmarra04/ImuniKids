import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids_web/core/models/profissional_models.dart';
import 'package:imunikids_web/features/marcos_desenvolvimento/marcos_desenvolvimento_screen.dart';

void main() {
  late LoginResponse loginExpirado;

  setUp(() {
    loginExpirado = LoginResponse(
      token: 'token-teste',
      tipoUsuario: 'profissional',
      expiraEm: DateTime.now().subtract(const Duration(hours: 1)),
    );
  });

  Widget montarTela() {
    return MaterialApp(
      home: MarcosDesenvolvimentoScreen(
        criancaId: 'crianca-123',
        login: loginExpirado,
      ),
    );
  }

  group('MarcosDesenvolvimentoScreen', () {
    testWidgets('deve exibir o título da tela', (tester) async {
      await tester.pumpWidget(montarTela());

      expect(find.text('Marcos de desenvolvimento'), findsOneWidget);
    });

    testWidgets('deve exibir o histórico de avaliações', (tester) async {
      await tester.pumpWidget(montarTela());

      expect(find.text('Histórico de avaliações'), findsOneWidget);
    });

    testWidgets('deve informar que a sessão expirou', (tester) async {
      await tester.pumpWidget(montarTela());

      expect(
        find.text('Sua sessão expirou. Faça login novamente.'),
        findsOneWidget,
      );
    });

    testWidgets('deve manter o histórico visível mesmo com sessão expirada', (
      tester,
    ) async {
      await tester.pumpWidget(montarTela());

      expect(find.text('Histórico de avaliações'), findsOneWidget);

      expect(
        find.text('Sua sessão expirou. Faça login novamente.'),
        findsOneWidget,
      );
    });

    testWidgets('não deve exibir o formulário com sessão expirada', (
      tester,
    ) async {
      await tester.pumpWidget(montarTela());

      expect(find.text('Registrar avaliação'), findsNothing);
      expect(find.text('Adicionar marco'), findsNothing);
    });
  });
}
