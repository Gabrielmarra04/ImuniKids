import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids/features/vacinacao/proxima_dose_screen.dart';

const _criancaId = '650000000000000000000001';

// resposta falsa: dados da criança
const _criancaJson =
    '{"id":"650000000000000000000001","nomeCompleto":"Helena Teste",'
    '"cpf":"00000000000","dataNascimento":"2026-01-10","sexo":"F",'
    '"alergia":null,"responsaveis":[]}';

// resposta falsa: histórico só com a BCG
const _bcgAplicada =
    '[{"id":"v1","vacina":"BCG","dataAplicacao":"2026-01-10","lote":"L1",'
    '"dose":"Unica","profissional":null}]';

// servidor falso: criança, vacinas ou 404
http.Response _resposta(http.Request request, {String vacinas = '[]'}) {
  if (request.url.path == '/api/v1/crianca/$_criancaId') {
    return http.Response(_criancaJson, 200);
  }
  if (request.url.path == '/api/v1/crianca/$_criancaId/vacinacao') {
    return http.Response(vacinas, 200);
  }
  return http.Response('{}', 404);
}

// abre a tela com tema, tela grande e "hoje" fixo
Future<void> _abrir(WidgetTester tester, MockClient client) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      supportedLocales: FLocalizations.supportedLocales,
      localizationsDelegates: const [...FLocalizations.localizationsDelegates],
      theme: FTheme.neutral.light.touch.toApproximateMaterialTheme(),
      builder: (context, child) => FTheme(
        data: FTheme.neutral.light.touch,
        child: FToaster(child: FTooltipGroup(child: child!)),
      ),
      home: ProximaDoseScreen(
        baseUrl: 'http://localhost:5050',
        token: 'jwt-teste',
        criancaId: _criancaId,
        client: client,
        hoje: DateTime(2026, 3, 1),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mostra a criança, a próxima dose atrasada e o que já foi aplicado', (
    tester,
  ) async {
    final client = MockClient(
      (request) async => _resposta(request, vacinas: _bcgAplicada),
    );

    await _abrir(tester, client);

    expect(find.text('Helena Teste'), findsOneWidget);
    expect(find.text('Nascimento: 10/01/2026'), findsOneWidget);
    // BCG aplicada, então a próxima é a Hepatite B (atrasada)
    expect(find.text('Hepatite B - 1ª dose'), findsOneWidget);
    expect(find.text('Prevista para 10/01/2026'), findsOneWidget);
    expect(find.text('Aplicada em 10/01/2026'), findsOneWidget);
    expect(find.text('Calendário de vacinação'), findsOneWidget);
  });

  testWidgets('sem nenhuma vacina aplicada, a próxima é a primeira do calendário', (
    tester,
  ) async {
    final client = MockClient((request) async => _resposta(request));

    await _abrir(tester, client);

    expect(find.text('BCG - Dose única'), findsOneWidget);
    expect(find.text('Prevista para 10/01/2026'), findsOneWidget);
  });

  testWidgets('erro do servidor mostra a mensagem e "Tentar novamente" busca de novo', (
    tester,
  ) async {
    // começa com erro 403 e depois libera
    var liberado = false;
    final client = MockClient((request) async {
      if (!liberado) {
        return http.Response(
          '{"errorCode":"ACESSO_NEGADO","message":"Sem acesso."}',
          403,
        );
      }
      return _resposta(request);
    });

    await _abrir(tester, client);

    expect(find.text('Sem acesso.'), findsOneWidget);
    expect(find.text('Helena Teste'), findsNothing);

    // toca em "Tentar novamente"
    liberado = true;
    await tester.tap(find.widgetWithText(FButton, 'Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Helena Teste'), findsOneWidget);
  });

  testWidgets('sem conexão mostra aviso amigável', (tester) async {
    // simula falta de rede
    final client = MockClient((request) async {
      throw http.ClientException('sem rede');
    });

    await _abrir(tester, client);

    expect(find.text('Não foi possível conectar ao servidor.'), findsOneWidget);
    expect(find.widgetWithText(FButton, 'Tentar novamente'), findsOneWidget);
  });
}