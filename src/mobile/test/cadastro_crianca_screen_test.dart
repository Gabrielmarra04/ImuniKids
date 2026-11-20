import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids/features/crianca/cadastro_crianca_screen.dart';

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
  testWidgets('Desenha os campos do cadastro da criança do wireframe', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const CadastroCriancaScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Cadastro - Nova criança'), findsOneWidget);

    for (final rotulo in [
      'Nome completo',
      'Data de Nascimento',
      'Sexo',
      'CPF',
      'Alergia',
    ]) {
      expect(find.text(rotulo), findsOneWidget);
    }

    expect(find.text('Anexar documento'), findsOneWidget);
    expect(find.text('Carteirinha e exames do bebê'), findsOneWidget);
    expect(find.textContaining('Carteirinha física'), findsOneWidget);
    expect(find.text('Foto'), findsOneWidget);
    expect(find.widgetWithText(FButton, 'Continuar'), findsOneWidget);
    expect(find.widgetWithText(FButton, 'Cancelar'), findsNothing);
  });

  testWidgets('Com dados da criança abre em modo de edição preenchido', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const CadastroCriancaScreen(
          crianca: CriancaFormInicial(
            id: 'c1',
            nomeCompleto: 'Helena Carvalho',
            dataNascimento: '2021-01-15',
            sexo: 'feminino',
            cpf: '12345678909',
            alergia: 'Lactose',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cadastro - Editar criança'), findsOneWidget);
    expect(find.text('Helena Carvalho'), findsOneWidget);
    expect(find.text('15/01/2021'), findsOneWidget);
    expect(find.text('Feminino'), findsOneWidget);
    expect(find.text('12345678909'), findsOneWidget);
    expect(find.text('Lactose'), findsOneWidget);
    expect(find.widgetWithText(FButton, 'Salvar'), findsOneWidget);
    expect(find.widgetWithText(FButton, 'Continuar'), findsNothing);
  });

  testWidgets('Voltar no app bar retorna para a tela anterior', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => Center(
            child: FButton(
              onPress: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CadastroCriancaScreen(),
                ),
              ),
              child: const Text('Abrir cadastro'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir cadastro'));
    await tester.pumpAndSettle();
    expect(find.text('Cadastro - Nova criança'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Voltar'));
    await tester.pumpAndSettle();

    expect(find.text('Abrir cadastro'), findsOneWidget);
    expect(find.text('Cadastro - Nova criança'), findsNothing);
  });

  testWidgets('Não estoura o layout em tela pequena (320 x 568)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320 * 2, 568 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const CadastroCriancaScreen()));
    await tester.pumpAndSettle();

    final continuar = find.widgetWithText(FButton, 'Continuar');
    await tester.ensureVisible(continuar);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(continuar, findsOneWidget);
  });
}
