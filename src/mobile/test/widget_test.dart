import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids/core/config/test_credentials.dart';
import 'package:imunikids/features/login/login_screen.dart';

void main() {
  testWidgets(
    'Tela de login pré-preenche credenciais de teste e valida campos vazios',
    (tester) async {
      // Descoberta do servidor injetada: nenhum acesso de rede no teste.
      await tester.pumpWidget(
        MaterialApp(
          supportedLocales: FLocalizations.supportedLocales,
          localizationsDelegates: const [
            ...FLocalizations.localizationsDelegates,
          ],
          theme: FTheme.neutral.light.touch.toApproximateMaterialTheme(),
          builder: (context, child) => FTheme(
            data: FTheme.neutral.light.touch,
            child: FToaster(child: FTooltipGroup(child: child!)),
          ),
          home: LoginScreen(
            serverDiscovery: () async => 'http://localhost:5050',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Entrar'), findsOneWidget);
      expect(
        find.text('Servidor conectado: http://localhost:5050'),
        findsOneWidget,
      );

      // Pré-preenchimento da conta de teste (RF-102).
      final email = tester
          .widget<EditableText>(find.byType(EditableText).first)
          .controller
          .text;
      final senha = tester
          .widget<EditableText>(find.byType(EditableText).last)
          .controller
          .text;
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
    },
  );

  testWidgets('Link "Criar conta" abre a tela de cadastro do responsável', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: FLocalizations.supportedLocales,
        localizationsDelegates: const [
          ...FLocalizations.localizationsDelegates,
        ],
        theme: FTheme.neutral.light.touch.toApproximateMaterialTheme(),
        builder: (context, child) => FTheme(
          data: FTheme.neutral.light.touch,
          child: FToaster(child: FTooltipGroup(child: child!)),
        ),
        home: LoginScreen(serverDiscovery: () async => 'http://localhost:5050'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Não tem conta · Criar conta'), findsOneWidget);

    await tester.tap(find.text('Não tem conta · Criar conta'));
    await tester.pumpAndSettle();

    // Formulário do Figma, na ordem do cadastro.
    expect(find.text('Nome completo'), findsOneWidget);
    expect(find.text('Confirmar senha'), findsOneWidget);
    expect(find.widgetWithText(FButton, 'Criar conta'), findsOneWidget);
    expect(find.text('Já tenho conta · Entrar'), findsOneWidget);
  });

  testWidgets('Link "Esqueceu a senha" abre a recuperação com o e-mail digitado', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: FLocalizations.supportedLocales,
        localizationsDelegates: const [
          ...FLocalizations.localizationsDelegates,
        ],
        theme: FTheme.neutral.light.touch.toApproximateMaterialTheme(),
        builder: (context, child) => FTheme(
          data: FTheme.neutral.light.touch,
          child: FToaster(child: FTooltipGroup(child: child!)),
        ),
        home: LoginScreen(serverDiscovery: () async => 'http://localhost:5050'),
      ),
    );
    await tester.pumpAndSettle();

    final link = find.text('Esqueceu a senha · Recuperar');
    expect(link, findsOneWidget);

    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text('Esqueceu sua senha?'), findsOneWidget);
    // Em debug o login vem com a conta de teste: o e-mail segue para a recuperação.
    expect(find.text(TestCredentials.email), findsOneWidget);
    expect(find.widgetWithText(FButton, 'Enviar código'), findsOneWidget);
  });

  testWidgets('Tela de login não estoura em tela pequena (320 x 568)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320 * 2, 568 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: FLocalizations.supportedLocales,
        localizationsDelegates: const [
          ...FLocalizations.localizationsDelegates,
        ],
        theme: FTheme.neutral.light.touch.toApproximateMaterialTheme(),
        builder: (context, child) => FTheme(
          data: FTheme.neutral.light.touch,
          child: FToaster(child: FTooltipGroup(child: child!)),
        ),
        home: LoginScreen(serverDiscovery: () async => 'http://localhost:5050'),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.widgetWithText(FButton, 'Entrar'), findsOneWidget);
  });
}
