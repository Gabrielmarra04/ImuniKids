import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids_web/features/login/login_screen.dart';

void main() {
  testWidgets('Tela de login renderiza os campos e valida CNS vazio sem acessar a rede', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: FLocalizations.supportedLocales,
        localizationsDelegates: const [...FLocalizations.localizationsDelegates],
        theme: FTheme.neutral.light.desktop.toApproximateMaterialTheme(),
        builder: (context, child) => FTheme(
          data: FTheme.neutral.light.desktop,
          child: FToaster(child: FTooltipGroup(child: child!)),
        ),
        home: const LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ImuniKids'), findsOneWidget);
    expect(find.text('CNS'), findsOneWidget);
    expect(find.text('Estabelecimento de saúde'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Primeiro acesso'), findsOneWidget);

    // Bloco de dados para teste (abaixo do formulário).
    expect(find.text('Dados para teste'), findsOneWidget);
    expect(find.text('CNS: 700406463990141'), findsOneWidget);
    expect(find.text('Senha: Teste123'), findsOneWidget);

    // Sem CNS, o clique apenas exibe o aviso — não há chamada de rede.
    await tester.tap(find.widgetWithText(FButton, 'Entrar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Informe os 15 dígitos do CNS.'), findsOneWidget);
  });

  testWidgets('Link de primeiro acesso abre a tela de cadastro', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: FLocalizations.supportedLocales,
        localizationsDelegates: const [...FLocalizations.localizationsDelegates],
        theme: FTheme.neutral.light.desktop.toApproximateMaterialTheme(),
        builder: (context, child) => FTheme(
          data: FTheme.neutral.light.desktop,
          child: FToaster(child: FTooltipGroup(child: child!)),
        ),
        home: const LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Primeiro acesso'));
    await tester.pumpAndSettle();

    expect(find.text('Primeiro acesso do profissional'), findsOneWidget);
    expect(find.text('CNS'), findsOneWidget);
    expect(find.text('Confirmar senha'), findsOneWidget);
    expect(find.text('Criar acesso'), findsOneWidget);
  });
}
