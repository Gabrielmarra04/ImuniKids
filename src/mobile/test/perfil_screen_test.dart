import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids/core/api/perfil_api.dart';
import 'package:imunikids/features/perfil/perfil_screen.dart';

const _servidor = 'http://localhost:5149';

Map<String, dynamic> _perfil({
  String nome = 'Maria Silva',
  String email = 'responsavel@imunikids.com',
  String telefone = '11987654321',
}) => {
  'id': '650000000000000000000001',
  'nomeCompleto': nome,
  'cpf': '22334455628',
  'parentesco': 'Mãe',
  'email': email,
  'telefone': telefone,
  'criadoEm': '2026-11-01T10:00:00Z',
};

http.Response _json(Object body, int status) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Monta a tela com o mesmo tema do app, sem rede: servidor e HTTP injetados.
Future<List<http.Request>> _abrir(
  WidgetTester tester, {
  required Future<http.Response> Function(http.Request) handler,
  Future<String?> Function()? servidor,
}) async {
  // Tela de celular (360x800) para o conteúdo caber sem rolagem.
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
      home: PerfilScreen(
        token: 'jwt-teste',
        resolverServidor: servidor ?? () async => _servidor,
        criarApi: (baseUrl) => PerfilApi(
          baseUrl: baseUrl,
          client: MockClient((request) {
            requisicoes.add(request);
            return handler(request);
          }),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return requisicoes;
}

Future<void> _abrirModal(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FButton, 'Editar dados'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Exibe os dados do perfil com CPF e telefone formatados', (tester) async {
    final requisicoes = await _abrir(tester, handler: (_) async => _json(_perfil(), 200));

    expect(requisicoes.single.method, 'GET');
    expect(requisicoes.single.headers['Authorization'], 'Bearer jwt-teste');
    expect(find.text('Meu perfil'), findsOneWidget);
    // Nome e e-mail aparecem no topo e no cartão.
    expect(find.text('Maria Silva'), findsNWidgets(2));
    expect(find.text('responsavel@imunikids.com'), findsNWidgets(2));
    expect(find.text('223.344.556-28'), findsOneWidget);
    expect(find.text('Mãe'), findsOneWidget);
    expect(find.text('(11) 98765-4321'), findsOneWidget);
    expect(find.widgetWithText(FButton, 'Editar dados'), findsOneWidget);
  });

  testWidgets('Editar dados envia o PUT e atualiza a tela', (tester) async {
    final requisicoes = await _abrir(
      tester,
      handler: (request) async {
        if (request.method == 'PUT') {
          final corpo = jsonDecode(request.body) as Map<String, dynamic>;
          return _json(
            _perfil(
              nome: corpo['nomeCompleto'] as String,
              email: corpo['email'] as String,
              telefone: corpo['telefone'] as String,
            ),
            200,
          );
        }
        return _json(_perfil(), 200);
      },
    );

    await _abrirModal(tester);
    expect(find.text('Atualize seu nome, o e-mail usado no login e o telefone.'), findsOneWidget);

    // Modal abre preenchido com os dados atuais.
    final campos = find.byType(EditableText);
    expect(tester.widget<EditableText>(campos.at(0)).controller.text, 'Maria Silva');
    expect(tester.widget<EditableText>(campos.at(1)).controller.text, 'responsavel@imunikids.com');
    // Telefone abre com máscara.
    expect(tester.widget<EditableText>(campos.at(2)).controller.text, '(11) 98765-4321');

    await tester.enterText(campos.at(0), '  Maria Souza ');
    await tester.enterText(campos.at(1), 'Maria.Souza@Email.com');
    await tester.enterText(campos.at(2), '(31) 3333-4444');
    await tester.tap(find.widgetWithText(FButton, 'Salvar'));
    await tester.pumpAndSettle();

    final put = requisicoes.last;
    expect(put.method, 'PUT');
    // Telefone vai só com os dígitos.
    expect(jsonDecode(put.body), {
      'nomeCompleto': 'Maria Souza',
      'email': 'maria.souza@email.com',
      'telefone': '3133334444',
    });

    // Modal fechado, tela atualizada e aviso de sucesso.
    expect(find.text('Atualize seu nome, o e-mail usado no login e o telefone.'), findsNothing);
    expect(find.text('Maria Souza'), findsNWidgets(2));
    expect(find.text('maria.souza@email.com'), findsNWidgets(2));
    expect(find.text('(31) 3333-4444'), findsOneWidget);
    expect(find.text('Perfil atualizado'), findsOneWidget);

    // Deixa o toast expirar (timer de 5 s) antes de encerrar o teste.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('E-mail já usado por outra conta (409) mostra o erro no campo e mantém o modal', (tester) async {
    await _abrir(
      tester,
      handler: (request) async => request.method == 'PUT'
          ? _json({'errorCode': 'EMAIL_JA_CADASTRADO', 'message': 'Ja existe outra conta.'}, 409)
          : _json(_perfil(), 200),
    );

    await _abrirModal(tester);
    await tester.enterText(find.byType(EditableText).at(1), 'outra@email.com');
    await tester.tap(find.widgetWithText(FButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Este e-mail já está em uso por outra conta.'), findsOneWidget);
    expect(find.text('Atualize seu nome, o e-mail usado no login e o telefone.'), findsOneWidget);
  });

  testWidgets('Validação local bloqueia nome curto, e-mail e telefone inválidos sem chamar a API', (tester) async {
    final requisicoes = await _abrir(tester, handler: (_) async => _json(_perfil(), 200));

    await _abrirModal(tester);
    await tester.enterText(find.byType(EditableText).at(0), 'Al');
    await tester.enterText(find.byType(EditableText).at(1), 'sem-arroba');
    await tester.enterText(find.byType(EditableText).at(2), '9999-0000');
    await tester.tap(find.widgetWithText(FButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Informe o nome completo (mínimo de 3 caracteres).'), findsOneWidget);
    expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    expect(find.text('Informe o telefone com DDD (10 ou 11 dígitos).'), findsOneWidget);
    expect(requisicoes.where((r) => r.method == 'PUT'), isEmpty);
  });

  testWidgets('Cancelar fecha o modal sem salvar', (tester) async {
    final requisicoes = await _abrir(tester, handler: (_) async => _json(_perfil(), 200));

    await _abrirModal(tester);
    await tester.enterText(find.byType(EditableText).first, 'Outro Nome');
    await tester.tap(find.widgetWithText(FButton, 'Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Atualize seu nome, o e-mail usado no login e o telefone.'), findsNothing);
    expect(find.text('Maria Silva'), findsNWidgets(2));
    expect(requisicoes.where((r) => r.method == 'PUT'), isEmpty);
  });

  testWidgets('Sem servidor mostra o erro e permite tentar novamente', (tester) async {
    var tentativas = 0;
    await _abrir(
      tester,
      handler: (_) async => _json(_perfil(), 200),
      servidor: () async => ++tentativas == 1 ? null : _servidor,
    );

    expect(find.textContaining('Servidor não encontrado'), findsOneWidget);

    await tester.tap(find.widgetWithText(FButton, 'Tentar novamente'));
    await tester.pumpAndSettle();

    expect(tentativas, 2);
    expect(find.text('Maria Silva'), findsNWidgets(2));
  });
}
