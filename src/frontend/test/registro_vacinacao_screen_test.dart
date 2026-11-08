import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids_web/core/api/crianca_api.dart';
import 'package:imunikids_web/core/api/vacinacao_api.dart';
import 'package:imunikids_web/core/models/profissional_models.dart';
import 'package:imunikids_web/features/vacinacao/registro_vacinacao_screen.dart';

const _criancaId = '650000000000000000000001';

String _dois(int n) => n.toString().padLeft(2, '0');

String _dataIso(DateTime d) => '${d.year}-${_dois(d.month)}-${_dois(d.day)}';

// criança com 2 anos: a BCG (ao nascer) já está em atraso
String _detalhe() {
  final hoje = DateTime.now();
  final nascimento = DateTime(hoje.year - 2, hoje.month, 1);
  return '{"id":"$_criancaId","nomeCompleto":"Helena Carvalho",'
      '"cpf":"12345678909","dataNascimento":"${_dataIso(nascimento)}",'
      '"sexo":"feminino","alergia":null,"responsaveis":[{"nome":"Ana Carvalho"}]}';
}

const _json = {'content-type': 'application/json; charset=utf-8'};

String _vacinaAplicada(DateTime data) =>
    '{"id":"v1","vacina":"BCG","dataAplicacao":"${_dataIso(data)}",'
    '"lote":"ABC123","dose":"Dose única","profissional":null}';

// Abre a tela com a API simulada. Devolve a lista de requisições feitas.
Future<List<http.Request>> _abrir(
  WidgetTester tester, {
  http.Response Function(http.Request request)? vacinacao,
  http.Response Function()? crianca,
}) async {
  tester.view.physicalSize = const Size(1400, 2200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final requisicoes = <http.Request>[];
  final clientVacinas = MockClient((request) async {
    requisicoes.add(request);
    return vacinacao?.call(request) ??
        http.Response('[]', 200, headers: _json);
  });
  final clientCrianca = MockClient(
    (request) async => crianca?.call() ?? http.Response(_detalhe(), 200),
  );

  await tester.pumpWidget(
    MaterialApp(
      supportedLocales: FLocalizations.supportedLocales,
      localizationsDelegates: const [...FLocalizations.localizationsDelegates],
      theme: FTheme.neutral.light.desktop.toApproximateMaterialTheme(),
      builder: (context, child) => FTheme(
        data: FTheme.neutral.light.desktop,
        child: FToaster(child: FTooltipGroup(child: child!)),
      ),
      home: RegistroVacinacaoScreen(
        login: LoginResponse(
          token: 'jwt-teste',
          tipoUsuario: 'profissional',
          expiraEm: DateTime.now().add(const Duration(hours: 8)),
        ),
        criancaId: _criancaId,
        nomeCrianca: 'Helena Carvalho',
        api: VacinacaoApi(token: 'jwt-teste', client: clientVacinas),
        criancaApi: CriancaApi(token: 'jwt-teste', client: clientCrianca),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  await tester.pump();
  return requisicoes;
}

// Desmonta a tela para cancelar os timers dos toasts.
Future<void> _fechar(WidgetTester tester) => tester.pumpWidget(const SizedBox());

Future<void> _preencheLote(WidgetTester tester, String lote) async {
  // Vacina e Dose também usam campo de texto; o Lote é o último do formulário
  final campo = find.byType(EditableText).last;
  await tester.enterText(campo, lote);
  await tester.pump();
}

Future<void> _salvar(WidgetTester tester) async {
  await tester.tap(find.text('Salvar registro'));
  await tester.pump(); // dispara o envio
  await tester.pump(); // processa a resposta
  await tester.pump();
}

void main() {
  testWidgets('Mostra a criança, o nascimento e a dose em atraso do calendário', (
    tester,
  ) async {
    final requisicoes = await _abrir(tester);

    expect(find.text('Helena Carvalho'), findsOneWidget);
    expect(find.textContaining('Nascimento:'), findsOneWidget);
    expect(find.text('Nova aplicação'), findsOneWidget);
    expect(find.text('Calendário vacinal'), findsOneWidget);
    expect(find.text('BCG'), findsOneWidget);
    expect(find.text('Em atraso'), findsWidgets);
    // o histórico é pedido com o token da sessão
    expect(requisicoes.first.method, 'GET');
    expect(
      requisicoes.first.url.path,
      '/api/v1/crianca/$_criancaId/vacinacao',
    );
    expect(requisicoes.first.headers['Authorization'], 'Bearer jwt-teste');

    await _fechar(tester);
  });

  testWidgets('Sem a data de nascimento avisa que não dá para calcular as próximas doses', (
    tester,
  ) async {
    await _abrir(tester, crianca: () => http.Response('', 500));

    expect(
      find.text(
        'Não foi possível obter a data de nascimento, por isso não dá para calcular as próximas doses.',
      ),
      findsOneWidget,
    );
    expect(find.text('Em atraso'), findsNothing);

    await _fechar(tester);
  });

  testWidgets('Tocar na dose em atraso e salvar envia o POST com o corpo certo', (
    tester,
  ) async {
    var registrado = false;
    final hoje = DateTime.now();
    final requisicoes = await _abrir(
      tester,
      vacinacao: (request) {
        if (request.method == 'POST') {
          registrado = true;
          return http.Response(
            _vacinaAplicada(hoje),
            201,
            headers: _json,
          );
        }
        return http.Response(
          registrado ? '[${_vacinaAplicada(hoje)}]' : '[]',
          200,
          headers: _json,
        );
      },
    );

    // toca na linha da BCG: preenche vacina e dose no formulário
    await tester.tap(find.text('BCG').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await _preencheLote(tester, 'ABC123');
    await _salvar(tester);

    final post = requisicoes.firstWhere((r) => r.method == 'POST');
    expect(post.url.path, '/api/v1/crianca/$_criancaId/vacinacao');
    expect(post.headers['Authorization'], 'Bearer jwt-teste');
    expect(jsonDecode(post.body), {
      'vacina': 'BCG',
      'dataAplicacao': _dataIso(hoje),
      'lote': 'ABC123',
      'dose': 'Dose única',
    });
    expect(find.text('Vacina registrada com sucesso.'), findsOneWidget);
    // depois de registrar, o calendário é recarregado e a dose aparece aplicada
    expect(find.textContaining('Aplicada em'), findsOneWidget);

    await _fechar(tester);
  });

  testWidgets('Salvar sem escolher vacina e dose avisa e não chama o POST', (
    tester,
  ) async {
    final requisicoes = await _abrir(tester);

    await _salvar(tester);

    expect(find.text('Escolha a vacina e a dose.'), findsOneWidget);
    expect(requisicoes.where((r) => r.method == 'POST'), isEmpty);

    await _fechar(tester);
  });

  testWidgets('Salvar sem lote avisa e não chama o POST', (tester) async {
    final requisicoes = await _abrir(tester);

    await tester.tap(find.text('BCG').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _salvar(tester);

    expect(find.text('Informe o lote.'), findsOneWidget);
    expect(requisicoes.where((r) => r.method == 'POST'), isEmpty);

    await _fechar(tester);
  });

  testWidgets('Erro ao carregar o calendário mostra o aviso e Tentar novamente recarrega', (
    tester,
  ) async {
    var falhar = true;
    final requisicoes = await _abrir(
      tester,
      vacinacao: (request) => falhar
          ? http.Response(
              jsonEncode({'errorCode': 'ERRO', 'message': 'Falha no servidor.'}),
              500,
              headers: _json,
            )
          : http.Response('[]', 200, headers: _json),
    );

    expect(find.text('Falha no servidor.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);

    falhar = false;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.text('Falha no servidor.'), findsNothing);
    expect(find.text('Calendário vacinal'), findsOneWidget);
    expect(requisicoes.where((r) => r.method == 'GET').length, greaterThan(1));

    await _fechar(tester);
  });
}