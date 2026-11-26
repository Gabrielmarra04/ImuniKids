import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids/core/api/notificacao_api.dart';
import 'package:imunikids/features/notificacoes/notificacoes_screen.dart';

const _servidor = 'http://localhost:5149';

http.Response _json(Object corpo, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(corpo)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, Object?> _notificacao({
  String id = 'n1',
  String criancaId = 'c1',
  int tipo = 1,
  String titulo = 'Campanha Nacional de Vacinação',
  String mensagem = 'A caderneta indica uma dose pendente.',
  bool lida = false,
}) => {
  'id': id,
  'criancaId': criancaId,
  'nomeCrianca': 'Helena Silva',
  'tipo': tipo,
  'titulo': titulo,
  'mensagem': mensagem,
  'data': '2026-11-08T14:43:21.973Z',
  'lida': lida,
};

Future<void> _abrir(
  WidgetTester tester, {
  required Future<http.Response> Function(http.Request) handler,
  void Function()? aoSessaoExpirada,
  List<http.Request>? requisicoes,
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
      home: FScaffold(
        child: NotificacoesScreen(
          token: 'jwt-teste',
          responsavelId: 'r1',
          resolverServidor: () async => _servidor,
          criarApi: (baseUrl, token) => NotificacaoApi(
            baseUrl: baseUrl,
            token: token,
            client: MockClient((request) {
              requisicoes?.add(request);
              return handler(request);
            }),
            aoSessaoExpirada: aoSessaoExpirada,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Lista as notificações com título e mensagem', (tester) async {
    await _abrir(
      tester,
      handler: (_) async => _json([
        _notificacao(id: 'n1', tipo: 1, titulo: 'Campanha de Gripe'),
        _notificacao(
          id: 'n2',
          tipo: 2,
          titulo: 'Pedido de acesso aos dados',
          mensagem: 'Dr. Fulano pediu acesso aos dados de Helena.',
        ),
      ]),
    );

    expect(find.text('Notificações'), findsOneWidget);
    expect(find.text('Campanha de Gripe'), findsOneWidget);
    expect(find.text('Pedido de acesso aos dados'), findsOneWidget);
    expect(find.text('Toque para responder'), findsOneWidget);
  });

  testWidgets('Sem notificações mostra o aviso', (tester) async {
    await _abrir(tester, handler: (_) async => _json(<Object>[]));

    expect(
      find.text('Você não tem notificações no momento.'),
      findsOneWidget,
    );
  });

  testWidgets('Erro mostra a mensagem e tenta de novo', (tester) async {
    var chamadas = 0;
    await _abrir(
      tester,
      handler: (_) async {
        chamadas++;
        return chamadas == 1
            ? _json({'errorCode': 'ERRO', 'message': 'Falhou.'}, 500)
            : _json([_notificacao(titulo: 'Campanha de Gripe')]);
      },
    );

    expect(find.text('Falhou.'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Campanha de Gripe'), findsOneWidget);
  });

  testWidgets('Tocar numa notificação de campanha a marca como lida', (
    tester,
  ) async {
    final requisicoes = <http.Request>[];
    await _abrir(
      tester,
      requisicoes: requisicoes,
      handler: (request) async {
        if (request.method == 'PATCH') return http.Response('', 204);
        return _json([_notificacao(id: 'n1', tipo: 1, lida: false)]);
      },
    );

    await tester.tap(find.text('Campanha Nacional de Vacinação'));
    await tester.pumpAndSettle();

    final patch = requisicoes.where((r) => r.method == 'PATCH');
    expect(patch, isNotEmpty);
    expect(
      patch.first.url.toString(),
      '$_servidor/api/v1/responsavel/notificacoes/n1/lida',
    );
  });

  testWidgets('Tocar no pedido de acesso abre o modal Permitir/Não permitir', (
    tester,
  ) async {
    await _abrir(
      tester,
      handler: (request) async {
        final url = request.url.toString();
        if (request.method == 'PATCH' && url.contains('/lida')) {
          return http.Response('', 204);
        }
        if (url.contains('/autorizacao?status=pendente')) {
          return _json([
            {'id': 'a1', 'criancaId': 'c1', 'status': 'pendente'},
          ]);
        }
        return _json([
          _notificacao(
            id: 'n2',
            criancaId: 'c1',
            tipo: 2,
            titulo: 'Pedido de acesso aos dados',
            mensagem: 'Dr. Fulano pediu acesso aos dados de Helena.',
          ),
        ]);
      },
    );

    await tester.tap(find.text('Pedido de acesso aos dados'));
    await tester.pumpAndSettle();

    expect(find.text('Permitir'), findsOneWidget);
    expect(find.text('Não permitir'), findsOneWidget);
  });

  testWidgets('Pedido de acesso sem pendência avisa que expirou', (
    tester,
  ) async {
    await _abrir(
      tester,
      handler: (request) async {
        final url = request.url.toString();
        if (request.method == 'PATCH' && url.contains('/lida')) {
          return http.Response('', 204);
        }
        if (url.contains('/autorizacao?status=pendente')) {
          return _json(<Object>[]);
        }
        return _json([
          _notificacao(
            id: 'n2',
            criancaId: 'c1',
            tipo: 2,
            titulo: 'Pedido de acesso aos dados',
          ),
        ]);
      },
    );

    await tester.tap(find.text('Pedido de acesso aos dados'));
    await tester.pumpAndSettle();

    expect(find.text('Pedido indisponível'), findsOneWidget);
  });

}