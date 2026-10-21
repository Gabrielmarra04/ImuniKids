import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids/core/config/test_credentials.dart';
import 'package:imunikids/features/login/login_screen.dart';

void main() {
  testWidgets('Tela de login pré-preenche credenciais de teste e valida campos vazios', (tester) async {
    // Descoberta do servidor injetada: nenhum acesso de rede no teste.
    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: FLocalizations.supportedLocales,
        localizationsDelegates: const [...FLocalizations.localizationsDelegates],
        theme: FTheme.neutral.light.touch.toApproximateMaterialTheme(),
        builder: (context, child) => FTheme(
          data: FTheme.neutral.light.touch,
          child: FToaster(child: FTooltipGroup(child: child!)),
        ),
        home: LoginScreen(serverDiscovery: () async => 'http://localhost:5050'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Servidor conectado: http://localhost:5050'), findsOneWidget);

    // Pré-preenchimento da conta de teste (RF-102).
    final email = tester.widget<EditableText>(find.byType(EditableText).first).controller.text;
    final senha = tester.widget<EditableText>(find.byType(EditableText).last).controller.text;
    expect(email, TestCredentials.email);
    expect(senha, TestCredentials.senha);

    // Submissão com campos esvaziados deve apenas desenhar os erros.
    // (o campo de senha tem um FButton interno de visibilidade; mira em "Entrar")
    await tester.enterText(find.byType(EditableText).first, '');
    await tester.enterText(find.byType(EditableText).last, '');
    await tester.tap(find.widgetWithText(FButton, 'Entrar'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Informe o e-mail.'), findsOneWidget);
    expect(find.text('Informe a senha.'), findsOneWidget);
  });
}
