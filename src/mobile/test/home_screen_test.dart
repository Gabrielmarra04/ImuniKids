import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids/core/api/crescimento_api.dart';
import 'package:imunikids/core/api/home_api.dart';
import 'package:imunikids/core/models/login_models.dart';
import 'package:imunikids/features/home/home_screen.dart';

const _servidor = 'http://localhost:5149';

String _data(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

// criança nascida há [anos] anos
Map<String, Object?> _crianca(String id, String nome, {int anos = 5}) {
  final hoje = DateTime.now();
  return {
    'id': id,
    'nomeCompleto': nome,
    'dataNascimento': _data(DateTime(hoje.year - anos, hoje.month, 1)),
    'statusVacinal': 'Em dia',
  };
}

http.Response _home(
  String nome, {
  int naoLidas = 0,
  List<Map<String, Object?>> criancas = const [],
}) => http.Response.bytes(
  utf8.encode(jsonEncode({
    'responsavel': {'id': 'r1', 'nome': nome},
    'notificacoesNaoLidas': naoLidas,
    'criancas': criancas,
  })),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Monta a Home com o tema do app, sem rede: servidor, HTTP e perfil injetados.
Future<List<http.Request>> _abrir(
  WidgetTester tester, {
  required Future<http.Response> Function(http.Request) handler,
  Widget Function(String token)? perfil,
  List<http.Request>? crescimento,
}) async {
  tester.view.physicalSize = const Size(1200, 2400);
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
        // medições vazias: o teste da Home não depende do gráfico
        criarCrescimentoApi: (baseUrl, token) => CrescimentoApi(
          baseUrl: baseUrl,
          token: token,
          client: MockClient((request) async {
            crescimento?.add(request);
            return http.Response('[]', 200, headers: {'content-type': 'application/json'});
          }),
        ),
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

    await tester.tap(find.bySemanticsLabel('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meu perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FButton, 'Salvar e voltar'));
    await tester.pumpAndSettle();

    expect(requisicoes, hasLength(2));
    expect(requisicoes.every((r) => r.headers['Authorization'] == 'Bearer jwt-teste'), isTrue);
    expect(find.text('Olá, Joana!'), findsOneWidget);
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

  testWidgets('O menu da barra de cima tem "Meu perfil" e "Sair"', (tester) async {
    await _abrir(tester, handler: (_) async => _home('Maria Silva'));

    expect(find.text('Meu perfil'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Menu'));
    await tester.pumpAndSettle();

    expect(find.text('Meu perfil'), findsOneWidget);
    expect(find.text('Sair'), findsOneWidget);
  });

  testWidgets('Barra de baixo tem as quatro abas e as sem tela mostram "Em breve"', (tester) async {
    await _abrir(tester, handler: (_) async => _home('Maria Silva'));

    for (final aba in ['Início', 'Carteira', 'Histórico', 'Anexos']) {
      expect(find.text(aba), findsOneWidget);
    }

    await tester.tap(find.text('Carteira'));
    await tester.pumpAndSettle();

    expect(find.text('Em breve'), findsOneWidget);
    expect(find.text('Olá, Maria!'), findsOneWidget);

    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();

    expect(find.text('Em breve'), findsNothing);
  });

  testWidgets('Mostra um card por criança, com nome e idade, e seleciona a primeira', (tester) async {
    final crescimento = <http.Request>[];
    await _abrir(
      tester,
      handler: (_) async => _home(
        'Maria Silva',
        criancas: [_crianca('c1', 'Sophia Ramos', anos: 5), _crianca('c2', 'Luiz Souza', anos: 7)],
      ),
      crescimento: crescimento,
    );

    expect(find.text('Sophia, 5a'), findsOneWidget);
    expect(find.text('Luiz, 7a'), findsOneWidget);
    expect(find.bySemanticsLabel('Cadastrar criança'), findsOneWidget);
    // o cartão de crescimento é o da primeira criança
    expect(crescimento.single.url.toString(), '$_servidor/api/v1/crianca/c1/crescimento');
  });

  testWidgets('Tocar em outra criança troca o cartão de crescimento', (tester) async {
    final crescimento = <http.Request>[];
    await _abrir(
      tester,
      handler: (_) async => _home(
        'Maria Silva',
        criancas: [_crianca('c1', 'Sophia Ramos'), _crianca('c2', 'Luiz Souza', anos: 7)],
      ),
      crescimento: crescimento,
    );

    await tester.tap(find.text('Luiz, 7a'));
    await tester.pumpAndSettle();

    expect(crescimento.last.url.toString(), '$_servidor/api/v1/crianca/c2/crescimento');
  });

  testWidgets('Bebê com menos de um ano mostra a idade em meses', (tester) async {
    final hoje = DateTime.now();
    final nascimento = DateTime(hoje.year, hoje.month - 3, 1);
    await _abrir(
      tester,
      handler: (_) async => _home(
        'Maria Silva',
        criancas: [
          {'id': 'c1', 'nomeCompleto': 'Bia Lima', 'dataNascimento': _data(nascimento)},
        ],
      ),
    );

    expect(find.text('Bia, 3m'), findsOneWidget);
  });

  testWidgets('Sem crianças mostra só o card "+" e o cartão de crescimento vazio', (tester) async {
    final crescimento = <http.Request>[];
    await _abrir(tester, handler: (_) async => _home('Maria Silva'), crescimento: crescimento);

    expect(find.bySemanticsLabel('Cadastrar criança'), findsOneWidget);
    expect(find.text('Crescimento'), findsOneWidget);
    expect(
      find.text(
        'Cadastre uma criança para acompanhar o crescimento. As medidas '
        'são registradas pelo profissional de saúde na consulta.',
      ),
      findsOneWidget,
    );
    expect(find.text('Detalhes do crescimento'), findsNothing);
    expect(crescimento, isEmpty);
  });

  testWidgets('O card "+" sem a tela pronta mostra o aviso "em breve"', (tester) async {
    await _abrir(tester, handler: (_) async => _home('Maria Silva'));

    await tester.tap(find.bySemanticsLabel('Cadastrar criança'));
    await tester.pump();

    expect(find.text('Cadastro de criança em breve'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });
}
