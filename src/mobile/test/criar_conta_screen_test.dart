import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids/features/cadastro/criar_conta_screen.dart';

/// Monta o app com o tema Forui usado no app real (touch) e o `FToaster`
/// necessário para os avisos.
Widget _app(Widget child) => MaterialApp(
  supportedLocales: FLocalizations.supportedLocales,
  localizationsDelegates: const [...FLocalizations.localizationsDelegates],
  theme: FTheme.neutral.light.touch.toApproximateMaterialTheme(),
  builder: (context, child) => FTheme(
    data: FTheme.neutral.light.touch,
    child: FToaster(child: FTooltipGroup(child: child!)),
  ),
  home: child,
);

void main() {
  testWidgets('Tela de criar conta desenha os campos do Figma', (tester) async {
    await tester.pumpWidget(
      _app(CriarContaScreen(serverDiscovery: () async => null)),
    );
    await tester.pumpAndSettle();

    for (final rotulo in [
      'Nome completo',
      'CPF',
      'Parentesco',
      'E-mail',
      'Telefone',
      'Senha',
      'Confirmar senha',
    ]) {
      expect(find.text(rotulo), findsOneWidget);
    }

    expect(find.widgetWithText(FButton, 'Criar conta'), findsOneWidget);
    expect(find.text('Já tenho conta · Entrar'), findsOneWidget);
  });

  testWidgets('Valida os campos vazios sem chamar o servidor', (tester) async {
    var descobertas = 0;

    await tester.pumpWidget(
      _app(
        CriarContaScreen(
          serverDiscovery: () async {
            descobertas++;
            return null;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final botao = find.widgetWithText(FButton, 'Criar conta');
    await tester.ensureVisible(botao);
    await tester.pumpAndSettle();
    await tester.tap(botao);
    await tester.pumpAndSettle();

    expect(find.text('Informe o nome completo.'), findsOneWidget);
    expect(find.text('Informe os 11 dígitos do CPF.'), findsOneWidget);
    expect(find.text('Informe o parentesco.'), findsOneWidget);
    expect(find.text('Informe o e-mail.'), findsOneWidget);
    expect(find.text('Informe o telefone com DDD.'), findsOneWidget);
    expect(
      find.text('A senha deve ter ao menos 6 caracteres.'),
      findsOneWidget,
    );
    expect(find.text('Confirme a senha.'), findsOneWidget);

    // A validação no cliente evita a descoberta de servidor/rede.
    expect(descobertas, 0);
  });

  testWidgets('Não estoura o layout em tela pequena (320 x 568)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320 * 2, 568 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(CriarContaScreen(serverDiscovery: () async => null)),
    );
    await tester.pumpAndSettle();

    final botao = find.widgetWithText(FButton, 'Criar conta');
    await tester.ensureVisible(botao);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(botao, findsOneWidget);
    expect(find.text('Já tenho conta · Entrar'), findsOneWidget);
  });
}
