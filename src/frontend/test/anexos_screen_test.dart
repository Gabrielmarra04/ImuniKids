import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids_web/core/models/profissional_models.dart';
import 'package:imunikids_web/features/anexos/anexos_screen.dart';

void main() {
  testWidgets('deve exibir a tela de anexos da criança', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AnexosScreen(
          criancaId: '123',
          nomeCrianca: 'Joaquina Gomes Dias',
          login: LoginResponse(
            token: 'token-teste',
            tipoUsuario: 'profissional',
            expiraEm: DateTime.now().add(const Duration(hours: 1)),
          ),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('Anexos — Joaquina Gomes Dias'), findsOneWidget);
    expect(find.text('Documentos e imagens'), findsOneWidget);
    expect(find.text('Documentos anexados'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
