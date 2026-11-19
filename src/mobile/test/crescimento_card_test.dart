import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids/core/api/crescimento_api.dart';
import 'package:imunikids/features/crescimento/crescimento_card.dart';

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

// Monta o cartão com o tema do app, sem rede.
Future<List<http.Request>> _abrir(
  WidgetTester tester, {
  required Future<http.Response> Function(http.Request) handler,
  void Function()? aoSessaoExpirada,
  Widget Function()? detalhes,
  bool semCrianca = false,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  final requisicoes = <http.Request>[];
  await tester.pumpWidget(
    MaterialApp(
      supportedLocales: FLocalizations.supportedLocales,
      localizationsDelegates: const [...FLocalizations.localizationsDelegates],
      theme: FTheme.neutral.light.touch.toApproximateMaterialTheme(),
      builder: (context, child) => FTheme(
        data: FTheme.neutral.light.touch,
        child: FToaster(child: FTooltipGroup(child: child!)),
      ),
      home: FScaffold(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: CrescimentoCard(
            token: 'jwt-teste',
            criancaId: semCrianca ? null : 'abc123',
            nomeCrianca: 'Sophia Ramos Andrade',
            aoSessaoExpirada: aoSessaoExpirada,
            resolverServidor: () async => _servidor,
            criarApi: (baseUrl, token) => CrescimentoApi(
              baseUrl: baseUrl,
              token: token,
              client: MockClient((request) {
                requisicoes.add(request);
                return handler(request);
              }),
            ),
            abrirDetalhes: detalhes,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return requisicoes;
}

void main() {
  testWidgets('Com medições mostra o resumo e o botão de detalhes', (tester) async {
    final requisicoes = await _abrir(tester, handler: (_) async => _json(_dados()));

    expect(requisicoes.single.url.toString(), '$_servidor/api/v1/crianca/abc123/crescimento');
    expect(requisicoes.single.headers['Authorization'], 'Bearer jwt-teste');
    expect(find.text('Crescimento'), findsOneWidget);
    expect(find.text('Última medição: 10/05/2026 · 12,4 kg · 87,5 cm'), findsOneWidget);
    expect(find.widgetWithText(FButton, 'Detalhes do crescimento'), findsOneWidget);
  });

  testWidgets('Sem criança o cartão fica vazio e não chama o servidor', (tester) async {
    final requisicoes = await _abrir(tester, handler: (_) async => _json(_dados()), semCrianca: true);

    expect(requisicoes, isEmpty);
    expect(find.text('Crescimento'), findsOneWidget);
    expect(find.textContaining('Cadastre uma criança'), findsOneWidget);
    expect(find.text('Detalhes do crescimento'), findsNothing);
  });

  testWidgets('Sem medições explica que o registro é feito pelo profissional', (tester) async {
    await _abrir(tester, handler: (_) async => _json(<Object>[]));

    expect(
      find.text(
        'Nenhuma medição registrada ainda. As medidas são registradas '
        'pelo profissional de saúde na consulta.',
      ),
      findsOneWidget,
    );
    expect(find.text('Detalhes do crescimento'), findsNothing);
  });

  testWidgets('Falha mostra o erro e "Tentar novamente" recarrega', (tester) async {
    var falhar = true;
    await _abrir(
      tester,
      handler: (_) async => falhar
          ? _json({'errorCode': 'ERRO', 'message': 'Falha no servidor.'}, 500)
          : _json(_dados()),
    );

    expect(find.text('Falha no servidor.'), findsOneWidget);

    falhar = false;
    await tester.tap(find.widgetWithText(FButton, 'Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Falha no servidor.'), findsNothing);
    expect(find.widgetWithText(FButton, 'Detalhes do crescimento'), findsOneWidget);
  });

  testWidgets('403 mostra que não tem acesso aos dados da criança', (tester) async {
    await _abrir(
      tester,
      handler: (_) async => _json({'errorCode': 'ACESSO_NEGADO', 'message': 'x'}, 403),
    );

    expect(find.text('Você não tem acesso aos dados desta criança.'), findsOneWidget);
  });

  testWidgets('401 avisa a Home para encerrar a sessão', (tester) async {
    var avisos = 0;
    await _abrir(
      tester,
      handler: (_) async => _json({'errorCode': 'TOKEN_EXPIRADO', 'message': 'x'}, 401),
      aoSessaoExpirada: () => avisos++,
    );

    expect(avisos, 1);
  });

  testWidgets('O botão abre a tela de detalhes', (tester) async {
    await _abrir(
      tester,
      handler: (_) async => _json(_dados()),
      detalhes: () => const Scaffold(body: Text('Tela de detalhes')),
    );

    await tester.tap(find.widgetWithText(FButton, 'Detalhes do crescimento'));
    await tester.pumpAndSettle();

    expect(find.text('Tela de detalhes'), findsOneWidget);
  });
}
