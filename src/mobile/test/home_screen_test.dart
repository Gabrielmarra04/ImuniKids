import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids/core/api/home_api.dart';
import 'package:imunikids/core/models/login_models.dart';
import 'package:imunikids/features/home/home_screen.dart';

const _servidor = 'http://localhost:5149';

http.Response _home(String nome) => http.Response.bytes(
  utf8.encode(jsonEncode({
    'responsavel': {'id': 'r1', 'nome': nome},
    'notificacoesNaoLidas': 0,
    'criancas': <Object>[],
  })),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Monta a Home com o tema do app, sem rede: servidor, HTTP e perfil injetados.
Future<List<http.Request>> _abrir(
  WidgetTester tester, {
  required Future<http.Response> Function(http.Request) handler,
  Widget Function(String token)? perfil,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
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
      home: HomeScreen(
        login: LoginResponse(
          token: 'jwt-teste',
          tipoUsuario: 'responsavel',
          expiraEm: DateTime.now().add(const Duration(hours: 1)),
        ),
        resolverServidor: () async => _servidor,
        criarApi: (baseUrl, token) => HomeApi(
          baseUrl: baseUrl,
          token: token,
          client: MockClient((request) {
            requisicoes.add(request);
            return handler(request);
          }),
        ),
        abrirPerfil: perfil ?? (_) => const SizedBox.shrink(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return requisicoes;
}

void main() {
  testWidgets('Mostra a saudação com o nome vindo da API da home', (tester) async {
    final requisicoes = await _abrir(tester, handler: (_) async => _home('Maria Silva'));

    expect(requisicoes.single.url.toString(), '$_servidor/api/v1/responsavel/home');
    expect(requisicoes.single.headers['Authorization'], 'Bearer jwt-teste');
    expect(find.text('Olá, Maria!'), findsOneWidget);
    expect(find.text('Maria Silva'), findsOneWidget);
  });

  testWidgets('Ao voltar do perfil a Home recarrega e mostra o nome editado sem novo login', (tester) async {
    var nome = 'Maria Silva';
    final requisicoes = await _abrir(
      tester,
      handler: (_) async => _home(nome),
      // Perfil simulado: "edita" o nome no servidor e volta para a Home.
      perfil: (token) => Builder(
        builder: (context) => Center(
          child: FButton(
            onPress: () {
              expect(token, 'jwt-teste');
              nome = 'Joana Souza';
              Navigator.of(context).pop();
            },
            child: const Text('Salvar e voltar'),
          ),
        ),
      ),
    );
    expect(find.text('Olá, Maria!'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Meu perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FButton, 'Salvar e voltar'));
    await tester.pumpAndSettle();

    expect(requisicoes, hasLength(2));
    expect(requisicoes.every((r) => r.headers['Authorization'] == 'Bearer jwt-teste'), isTrue);
    expect(find.text('Olá, Joana!'), findsOneWidget);
    expect(find.text('Joana Souza'), findsOneWidget);
    expect(find.text('Olá, Maria!'), findsNothing);
  });

  testWidgets('Falha ao carregar mostra erro e permite tentar de novo', (tester) async {
    var falhar = true;
    await _abrir(
      tester,
      handler: (_) async => falhar
          ? http.Response('{"errorCode":"ERRO","message":"Falha no servidor."}', 500)
          : _home('Maria Silva'),
    );

    expect(find.text('Olá!'), findsOneWidget);
    expect(find.text('Falha no servidor.'), findsOneWidget);

    falhar = false;
    await tester.tap(find.widgetWithText(FButton, 'Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Maria!'), findsOneWidget);
  });
}
