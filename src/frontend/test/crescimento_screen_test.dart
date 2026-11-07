import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:imunikids_web/core/api/crescimento_api.dart';
import 'package:imunikids_web/core/models/profissional_models.dart';
import 'package:imunikids_web/features/crescimento/crescimento_screen.dart';
import 'package:imunikids_web/features/crescimento/registrar_crescimento_card.dart';
import 'package:material_ui/material_ui.dart';

const _json = {'content-type': 'application/json; charset=utf-8'};

final _tema = FThemeData(
  colors: FTheme.neutral.light.desktop.colors,
  typography: FTheme.neutral.light.desktop.typography,
  touch: false,
);

LoginResponse _login(String tipo) => LoginResponse(
  token: 'token-teste',
  tipoUsuario: tipo,
  expiraEm: DateTime.now().add(const Duration(hours: 1)),
);

// Do mais recente ao mais antigo, como o backend responde.
String _corpo() => jsonEncode([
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
]);

Future<void> _abre(WidgetTester tester, MockClient client, {String tipo = 'profissional'}) async {
  tester.view.physicalSize = const Size(1400, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      supportedLocales: FLocalizations.supportedLocales,
      localizationsDelegates: const [...FLocalizations.localizationsDelegates],
      builder: (context, child) => FTheme(data: _tema, child: child!),
      home: CrescimentoScreen(
        login: _login(tipo),
        criancaId: 'abc123',
        nomeCrianca: 'Sophia Ramos Andrade',
        autorizado: true,
        api: CrescimentoApi(client: client, baseUrl: 'http://teste'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('envia o token e mostra cabeçalho, última medição e histórico', (tester) async {
    late http.Request enviada;
    final client = MockClient((request) async {
      enviada = request;
      return http.Response(_corpo(), 200, headers: _json);
    });

    await _abre(tester, client);

    expect(enviada.method, 'GET');
    expect(enviada.url.path, '/api/v1/crianca/abc123/crescimento');
    expect(enviada.headers['Authorization'], 'Bearer token-teste');

    expect(find.text('Sophia Ramos Andrade'), findsOneWidget);
    expect(find.text('Autorizado'), findsOneWidget);
    expect(find.text('Última medição'), findsOneWidget);
    expect(find.text('Idade: 24 meses'), findsOneWidget);
    expect(find.text('Histórico de medições'), findsOneWidget);
    expect(find.text('Curva de crescimento — Peso por idade (kg)'), findsOneWidget);
  });

  testWidgets('trocar o indicador muda o título do gráfico', (tester) async {
    final client = MockClient((_) async => http.Response(_corpo(), 200, headers: _json));
    await _abre(tester, client);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Altura'));
    await tester.pumpAndSettle();
    expect(find.text('Curva de crescimento — Altura por idade (cm)'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Perímetro cefálico'));
    await tester.pumpAndSettle();
    expect(
      find.text('Curva de crescimento — Perímetro cefálico por idade (cm)'),
      findsOneWidget,
    );
  });

  testWidgets('sem medições mostra o aviso', (tester) async {
    final client = MockClient((_) async => http.Response('[]', 200, headers: _json));
    await _abre(tester, client);

    expect(
      find.text('Nenhuma medição de crescimento registrada para esta criança.'),
      findsOneWidget,
    );
  });

  testWidgets('403 sem autorização mostra a mensagem do responsável', (tester) async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'errorCode': 'AUTORIZACAO_NAO_CONCEDIDA',
          'message': 'O responsavel ainda nao autorizou o acesso a esta crianca.',
        }),
        403,
        headers: _json,
      ),
    );
    await _abre(tester, client);

    expect(
      find.text('O responsável ainda não autorizou o acesso a esta criança.'),
      findsOneWidget,
    );
    expect(find.text('Tentar novamente'), findsOneWidget);
  });

  testWidgets('404 criança não encontrada', (tester) async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({'errorCode': 'CRIANCA_NAO_ENCONTRADA', 'message': 'x'}),
        404,
        headers: _json,
      ),
    );
    await _abre(tester, client);

    expect(
      find.text('Nenhuma criança foi encontrada para o identificador informado.'),
      findsOneWidget,
    );
  });

  testWidgets('falha de conexão mostra aviso e "Tentar novamente" recarrega', (tester) async {
    var chamadas = 0;
    final client = MockClient((_) async {
      chamadas++;
      if (chamadas == 1) throw http.ClientException('sem conexao');
      return http.Response(_corpo(), 200, headers: _json);
    });
    await _abre(tester, client);

    expect(
      find.text('Não foi possível conectar ao servidor. Verifique a conexão e tente novamente.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(chamadas, 2);
    expect(find.text('Última medição'), findsOneWidget);
  });

  testWidgets('profissional vê o formulário de registro, mesmo sem medições', (tester) async {
    final client = MockClient((_) async => http.Response('[]', 200, headers: _json));
    await _abre(tester, client);

    expect(find.text('Registrar novas medidas'), findsOneWidget);
    expect(find.text('Registrar medidas'), findsOneWidget);
  });

  testWidgets('responsável não vê o formulário de registro', (tester) async {
    final client = MockClient((_) async => http.Response(_corpo(), 200, headers: _json));
    await _abre(tester, client, tipo: 'responsavel');

    expect(find.text('Registrar novas medidas'), findsNothing);
    expect(find.text('Última medição'), findsOneWidget);
  });

  testWidgets('registrar uma medida envia o POST e recarrega o histórico', (tester) async {
    var consultas = 0;
    http.Request? postEnviado;
    final client = MockClient((request) async {
      if (request.method == 'POST') {
        postEnviado = request;
        return http.Response(
          jsonEncode({
            'id': '3',
            'dataConsulta': '2026-09-02',
            'idadeMeses': 27,
            'peso': 12.4,
            'altura': 87.5,
            'perimetroCefalico': 47.4,
            'imc': 16.2,
          }),
          201,
          headers: _json,
        );
      }
      consultas++;
      return http.Response(_corpo(), 200, headers: _json);
    });
    await _abre(tester, client);
    expect(consultas, 1);

    final campos = find.descendant(
      of: find.byType(RegistrarCrescimentoCard),
      matching: find.byType(EditableText),
    );
    await tester.enterText(campos.at(0), '12,4');
    await tester.enterText(campos.at(1), '87,5');
    await tester.enterText(campos.at(2), '47,4');
    await tester.ensureVisible(find.text('Registrar medidas'));
    await tester.tap(find.text('Registrar medidas'));
    await tester.pumpAndSettle();

    expect(postEnviado, isNotNull);
    expect(postEnviado!.url.path, '/api/v1/crianca/abc123/crescimento');
    expect(consultas, 2);
    expect(find.text('Medidas registradas com sucesso.'), findsOneWidget);
  });
}