import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids/core/api/crescimento_api.dart';
import 'package:imunikids/features/crescimento/crescimento_detalhes_screen.dart';

const _servidor = 'http://localhost:5149';

http.Response _json(Object corpo, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(corpo)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

// do mais recente ao mais antigo, como o back-end responde
List<Map<String, Object?>> _dados() => [
  {
    'id': '2',
    'dataConsulta': '2026-05-10',
    'idadeMeses': 24,
    'peso': 12.4,
    'altura': 87.5,
    'perimetroCefalico': 47.4,
    'imc': 16.2,
  },
  {
    'id': '1',
    'dataConsulta': '2025-05-10',
    'idadeMeses': 12,
    'peso': 9.6,
    'altura': 75.5,
    'perimetroCefalico': 45.2,
    'imc': null,
  },
];

// Monta a tela com o tema do app, sem rede.
Future<void> _abrir(
  WidgetTester tester, {
  required Future<http.Response> Function(http.Request) handler,
}) async {
  tester.view.physicalSize = const Size(1080, 4800);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      supportedLocales: FLocalizations.supportedLocales,
      localizationsDelegates: const [...FLocalizations.localizationsDelegates],
      theme: FTheme.neutral.light.touch.toApproximateMaterialTheme(),
      builder: (context, child) => FTheme(
        data: FTheme.neutral.light.touch,
        child: FToaster(child: FTooltipGroup(child: child!)),
      ),
      home: CrescimentoDetalhesScreen(
        token: 'jwt-teste',
        criancaId: 'abc123',
        nomeCrianca: 'Sophia Ramos Andrade',
        resolverServidor: () async => _servidor,
        criarApi: (baseUrl, token) => CrescimentoApi(
          baseUrl: baseUrl,
          token: token,
          client: MockClient(handler),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Mostra o gráfico, a última medição e todo o histórico', (tester) async {
    await _abrir(tester, handler: (_) async => _json(_dados()));

    expect(find.text('Sophia Ramos Andrade'), findsOneWidget);
    expect(find.text('Curva de crescimento — Peso (kg)'), findsOneWidget);
    expect(find.text('Última medição'), findsOneWidget);
    expect(find.text('Histórico de medições'), findsOneWidget);
    // a medição mais recente aparece na última medição e no histórico
    expect(find.text('10/05/2026'), findsNWidgets(2));
    expect(find.text('10/05/2025'), findsOneWidget);
    expect(find.text('IMC: — · Perímetro cefálico: 45,2 cm'), findsOneWidget);
  });

  testWidgets('É só leitura: não tem campos nem botão de registro', (tester) async {
    await _abrir(tester, handler: (_) async => _json(_dados()));

    expect(find.byType(FTextField), findsNothing);
    expect(find.textContaining('Registrar'), findsNothing);
  });

  testWidgets('Trocar o indicador muda o título do gráfico', (tester) async {
    await _abrir(tester, handler: (_) async => _json(_dados()));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Altura'));
    await tester.pumpAndSettle();
    expect(find.text('Curva de crescimento — Altura (cm)'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Perímetro cefálico'));
    await tester.pumpAndSettle();
    expect(find.text('Curva de crescimento — Perímetro cefálico (cm)'), findsOneWidget);
  });

  testWidgets('Sem medições mostra o aviso', (tester) async {
    await _abrir(tester, handler: (_) async => _json(<Object>[]));

    expect(
      find.text(
        'Nenhuma medição registrada ainda. As medidas são registradas '
        'pelo profissional de saúde na consulta.',
      ),
      findsOneWidget,
    );
    expect(find.text('Histórico de medições'), findsNothing);
  });

  testWidgets('Falha mostra o erro e "Tentar novamente" recarrega', (tester) async {
    var chamadas = 0;
    await _abrir(
      tester,
      handler: (_) async {
        chamadas++;
        return chamadas == 1
            ? _json({'errorCode': 'ERRO', 'message': 'Falha no servidor.'}, 500)
            : _json(_dados());
      },
    );

    expect(find.text('Falha no servidor.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FButton, 'Tentar novamente'));
    await tester.pumpAndSettle();

    expect(chamadas, 2);
    expect(find.text('Última medição'), findsOneWidget);
  });
}
