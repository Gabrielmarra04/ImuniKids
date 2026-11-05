import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids_web/core/api/autorizacao_api.dart';
import 'package:imunikids_web/core/models/profissional_models.dart';
import 'package:imunikids_web/features/acesso_crianca/acesso_crianca_screen.dart';

const _criancaId = '650000000000000000000001';
const _autorizacaoId = '650000000000000000000002';

String _busca(String autorizacao) =>
    '{"id":"$_criancaId","nomeCompleto":"Helena Carvalho","dataNascimento":"2024-05-10",'
    '"responsaveis":[{"nome":"Ana Carvalho"}],"autorizacao":$autorizacao}';

String _autorizacao(String status, {DateTime? dataExpiracao}) {
  final agora = DateTime.now().toUtc();
  final expiracao = dataExpiracao == null ? 'null' : '"${dataExpiracao.toUtc().toIso8601String()}"';
  return '{"id":"$_autorizacaoId","criancaId":"$_criancaId","profissionalId":"650000000000000000000003",'
      '"status":"$status","dataSolicitacao":"${agora.toIso8601String()}",'
      '"prazoResposta":"${agora.add(const Duration(hours: 2)).toIso8601String()}",'
      '"dataResposta":null,"dataExpiracao":$expiracao}';
}

Future<void> _abrir(WidgetTester tester, MockClient client) async {
  await tester.pumpWidget(
    MaterialApp(
      supportedLocales: FLocalizations.supportedLocales,
      localizationsDelegates: const [...FLocalizations.localizationsDelegates],
      theme: FTheme.neutral.light.desktop.toApproximateMaterialTheme(),
      builder: (context, child) => FTheme(
        data: FTheme.neutral.light.desktop,
        child: FToaster(child: FTooltipGroup(child: child!)),
      ),
      home: AcessoCriancaScreen(
        login: LoginResponse(
          token: 'jwt-teste',
          tipoUsuario: 'profissional',
          expiraEm: DateTime.now().add(const Duration(hours: 1)),
        ),
        cpf: '12345678909',
        api: AutorizacaoApi(token: 'jwt-teste', client: client),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// Desmonta a tela para cancelar os timers de acompanhamento.
Future<void> _fechar(WidgetTester tester) => tester.pumpWidget(const SizedBox());

void main() {
  testWidgets('Sem solicitação: pede acesso, acompanha o pedido e mostra a aprovação', (tester) async {
    var consultas = 0;
    final client = MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/crianca/busca')) return http.Response(_busca('null'), 200);
      if (request.method == 'POST' && path.endsWith('/autorizacao')) {
        return http.Response(_autorizacao('pendente'), 201);
      }
      consultas++;
      return http.Response(
        _autorizacao('aprovado', dataExpiracao: DateTime.now().add(const Duration(hours: 2))),
        200,
      );
    });

    await _abrir(tester, client);

    expect(find.text('Helena Carvalho'), findsOneWidget);
    expect(find.text('Responsável: Ana Carvalho'), findsOneWidget);
    expect(find.text('Solicitar acesso'), findsOneWidget);

    await tester.tap(find.text('Solicitar acesso'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Aguardando resposta'), findsOneWidget);
    expect(find.text('Aguardando a resposta do responsável…'), findsOneWidget);
    expect(find.text('Solicitar acesso'), findsNothing);
    expect(consultas, 0);

    // O responsável aprova no aplicativo; a próxima consulta (5 s) traz o novo status.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();

    expect(consultas, 1);
    expect(find.text('Aprovado'), findsOneWidget);
    expect(find.textContaining('Acesso liberado até'), findsOneWidget);
    expect(find.text('Prontuário'), findsOneWidget);

    // Aprovado: o acompanhamento para.
    await tester.pump(const Duration(seconds: 15));
    expect(consultas, 1);

    await _fechar(tester);
  });

  testWidgets('Pedido negado oferece uma nova solicitação', (tester) async {
    final client = MockClient(
      (request) async => http.Response(
        _busca('{"id":"$_autorizacaoId","status":"negado","dataExpiracao":null}'),
        200,
      ),
    );

    await _abrir(tester, client);

    expect(find.text('Negado'), findsOneWidget);
    expect(find.text('O responsável negou o acesso. Você pode fazer uma nova solicitação.'), findsOneWidget);
    expect(find.text('Solicitar novamente'), findsOneWidget);

    await _fechar(tester);
  });

  testWidgets('CPF sem criança cadastrada mostra o aviso da busca', (tester) async {
    final client = MockClient(
      (request) async => http.Response(
        '{"errorCode":"CRIANCA_NAO_ENCONTRADA","message":"Crianca nao encontrada."}',
        404,
      ),
    );

    await _abrir(tester, client);

    expect(find.text('Nenhuma criança cadastrada com este CPF.'), findsOneWidget);
    expect(find.text('Solicitar acesso'), findsNothing);

    await _fechar(tester);
  });
}
