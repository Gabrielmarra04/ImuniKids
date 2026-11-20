import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids/core/models/home_models.dart';
import 'package:imunikids/features/home/minhas_criancas_card.dart';

Widget _app(Widget child) => MaterialApp(
  supportedLocales: FLocalizations.supportedLocales,
  localizationsDelegates: const [...FLocalizations.localizationsDelegates],
  theme: FTheme.neutral.light.touch.toApproximateMaterialTheme(),
  builder: (context, child) => FTheme(
    data: FTheme.neutral.light.touch,
    child: FToaster(child: FTooltipGroup(child: child!)),
  ),
  home: Center(child: SizedBox(width: 360, child: child)),
);

CriancaHome _crianca() => CriancaHome(
  id: 'c1',
  nomeCompleto: 'Helena Carvalho',
  // 15 de janeiro de 5 anos atrás: sempre exibe "5a", sem depender do dia.
  dataNascimento: DateTime(DateTime.now().year - 5, 1, 15),
);

void main() {
  testWidgets('Mostra o perfil à esquerda e o + sempre à direita', (
    tester,
  ) async {
    var cadastrou = 0;
    CriancaHome? selecionada;
    CriancaHome? editada;

    await tester.pumpWidget(
      _app(
        MinhasCriancasCard(
          criancas: [_crianca()],
          selecionadaId: null,
          aoSelecionar: (c) => selecionada = c,
          aoCadastrar: () => cadastrou++,
          aoEditar: (c) => editada = c,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Minhas crianças'), findsOneWidget);
    expect(find.text('Helena, 5a'), findsOneWidget);

    final perfil = tester.getRect(find.text('Helena, 5a'));
    final adicionar = tester.getRect(find.byIcon(FLucideIcons.plus));
    expect(adicionar.center.dx, greaterThan(perfil.center.dx));

    await tester.tap(find.text('Helena, 5a'));
    await tester.tap(find.byIcon(FLucideIcons.plus));
    await tester.tap(find.byIcon(FLucideIcons.pencil));
    expect(selecionada?.id, 'c1');
    expect(cadastrou, 1);
    expect(editada?.id, 'c1');
  });

  testWidgets('Sem crianças mostra o estado vazio e o +', (tester) async {
    await tester.pumpWidget(
      _app(
        MinhasCriancasCard(
          criancas: const [],
          selecionadaId: null,
          aoSelecionar: (_) {},
          aoCadastrar: () {},
          aoEditar: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma criança cadastrada'), findsOneWidget);
    expect(
      find.text('Toque em + para cadastrar a primeira criança.'),
      findsOneWidget,
    );
    expect(find.byIcon(FLucideIcons.plus), findsOneWidget);
  });
}
