import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:imunikids_web/core/api/crescimento_api.dart';
import 'package:imunikids_web/features/crescimento/registrar_crescimento_card.dart';
import 'package:material_ui/material_ui.dart';

const _json = {'content-type': 'application/json; charset=utf-8'};

final _tema = FThemeData(
  colors: FTheme.neutral.light.desktop.colors,
  typography: FTheme.neutral.light.desktop.typography,
  touch: false,
);

String _dois(int n) => n.toString().padLeft(2, '0');

String _hoje() {
  final d = DateTime.now();
  return '${d.year}-${_dois(d.month)}-${_dois(d.day)}';
}

http.Response _criado() => http.Response(
  jsonEncode({
    'id': '3',
    'dataConsulta': _hoje(),
    'idadeMeses': 27,
    'peso': 12.4,
    'altura': 87.5,
    'perimetroCefalico': 47.4,
    'imc': 16.2,
  }),
  201,
  headers: _json,
);

// Devolve quantas vezes o formulário avisou que registrou.
Future<int Function()> _abre(WidgetTester tester, MockClient client) async {
  tester.view.physicalSize = const Size(1400, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  var registros = 0;
  await tester.pumpWidget(
    MaterialApp(
      supportedLocales: FLocalizations.supportedLocales,
      localizationsDelegates: const [...FLocalizations.localizationsDelegates],
      builder: (context, child) => FTheme(data: _tema, child: child!),
      home: Scaffold(
        body: SingleChildScrollView(
          child: RegistrarCrescimentoCard(
            api: CrescimentoApi(client: client, baseUrl: 'http://teste'),
            token: 'token-teste',
            criancaId: 'abc123',
            aoRegistrar: () => registros++,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return () => registros;
}

Future<void> _preencheESalva(
  WidgetTester tester, {
  String peso = '12,4',
  String altura = '87,5',
  String perimetro = '47,4',
}) async {
  await tester.enterText(find.byType(EditableText).at(0), peso);
  await tester.enterText(find.byType(EditableText).at(1), altura);
  await tester.enterText(find.byType(EditableText).at(2), perimetro);
  await tester.tap(find.text('Registrar medidas'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('envia o POST com token e corpo certos e avisa que registrou', (
    tester,
  ) async {
    late http.Request enviada;
    final client = MockClient((request) async {
      enviada = request;
      return _criado();
    });
    final registros = await _abre(tester, client);

    await _preencheESalva(tester);

    expect(enviada.method, 'POST');
    expect(enviada.url.path, '/api/v1/crianca/abc123/crescimento');
    expect(enviada.headers['Authorization'], 'Bearer token-teste');
    expect(enviada.headers['Content-Type'], contains('application/json'));
    expect(jsonDecode(enviada.body), {
      'dataConsulta': _hoje(),
      'peso': 12.4,
      'altura': 87.5,
      'perimetroCefalico': 47.4,
    });
    expect(registros(), 1);
    expect(find.text('Medidas registradas com sucesso.'), findsOneWidget);
  });

  testWidgets('aceita ponto como separador decimal', (tester) async {
    late http.Request enviada;
    final client = MockClient((request) async {
      enviada = request;
      return _criado();
    });
    await _abre(tester, client);

    await _preencheESalva(
      tester,
      peso: '12.4',
      altura: '87.5',
      perimetro: '47.4',
    );

    expect((jsonDecode(enviada.body) as Map)['peso'], 12.4);
  });

  testWidgets('campos vazios mostram aviso e não chamam a API', (tester) async {
    var chamadas = 0;
    final client = MockClient((_) async {
      chamadas++;
      return _criado();
    });
    final registros = await _abre(tester, client);

    await tester.tap(find.text('Registrar medidas'));
    await tester.pumpAndSettle();

    expect(find.text('Informe um peso entre 0,3 e 200 kg.'), findsOneWidget);
    expect(chamadas, 0);
    expect(registros(), 0);
  });

  testWidgets('altura fora do limite mostra aviso e não chama a API', (
    tester,
  ) async {
    var chamadas = 0;
    final client = MockClient((_) async {
      chamadas++;
      return _criado();
    });
    await _abre(tester, client);

    await _preencheESalva(tester, altura: '300');

    expect(find.text('Informe uma altura entre 20 e 220 cm.'), findsOneWidget);
    expect(chamadas, 0);
  });

  testWidgets(
    '403 autorização expirada mostra a mensagem e não avisa que registrou',
    (tester) async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({'errorCode': 'AUTORIZACAO_EXPIRADA', 'message': 'x'}),
          403,
          headers: _json,
        ),
      );
      final registros = await _abre(tester, client);

      await _preencheESalva(tester);

      expect(
        find.text('A autorização de acesso a esta criança expirou.'),
        findsOneWidget,
      );
      expect(registros(), 0);
    },
  );

  testWidgets(
    '403 sem código (token de responsável) mostra que só o profissional registra',
    (tester) async {
      final client = MockClient((_) async => http.Response('', 403));
      await _abre(tester, client);

      await _preencheESalva(tester);

      expect(
        find.text('Somente o profissional de saúde pode registrar medidas.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('400 DADOS_INVALIDOS mostra a mensagem do servidor', (
    tester,
  ) async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'errorCode': 'DADOS_INVALIDOS',
          'message': 'A data da consulta nao pode ser anterior ao nascimento da crianca.',
        }),
        400,
        headers: _json,
      ),
    );
    await _abre(tester, client);

    await _preencheESalva(tester);

    expect(
      find.text(
        'A data da consulta nao pode ser anterior ao nascimento da crianca.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('400 de validação padrão mostra o primeiro erro do campo', (
    tester,
  ) async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'title': 'One or more validation errors occurred.',
          'errors': {
            'Peso': ['O peso deve estar entre 0,3 e 200 kg.'],
          },
        }),
        400,
        headers: _json,
      ),
    );
    await _abre(tester, client);

    await _preencheESalva(tester);

    expect(find.text('O peso deve estar entre 0,3 e 200 kg.'), findsOneWidget);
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

    await _preencheESalva(tester);

    expect(
      find.text(
        'Nenhuma criança foi encontrada para o identificador informado.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('falha de conexão mostra aviso', (tester) async {
    final client = MockClient(
      (_) async => throw http.ClientException('sem conexao'),
    );
    final registros = await _abre(tester, client);

    await _preencheESalva(tester);

    expect(
      find.text(
        'Não foi possível conectar ao servidor. Verifique a conexão e tente novamente.',
      ),
      findsOneWidget,
    );
    expect(registros(), 0);
  });
}
