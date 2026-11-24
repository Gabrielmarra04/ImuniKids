import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids_web/core/api/autorizacao_api.dart';
import 'package:imunikids_web/core/api/crianca_api.dart';
import 'package:imunikids_web/core/api/vacinacao_api.dart';
import 'package:imunikids_web/core/models/profissional_models.dart';
import 'package:imunikids_web/features/acesso_crianca/acesso_crianca_screen.dart';

const _criancaId = '650000000000000000000001';
const _autorizacaoId = '650000000000000000000002';

String _busca(String autorizacao) =>
    '{"id":"$_criancaId","nomeCompleto":"Helena Carvalho","dataNascimento":"2024-05-10",'
    '"responsaveis":[{"nome":"Ana Carvalho"}],"autorizacao":$autorizacao}';

const _vacinas =
    '[{"id":"650000000000000000000010","vacina":"BCG","dataAplicacao":"2026-09-28",'
    '"lote":"ABC123","dose":"Unica","profissional":{"id":"650000000000000000000003","nome":"Rodrigo Figueiredo"}}]';

String _autorizacao(String status, {DateTime? dataExpiracao}) {
  final agora = DateTime.now().toUtc();
  final expiracao = dataExpiracao == null
      ? 'null'
      : '"${dataExpiracao.toUtc().toIso8601String()}"';
  return '{"id":"$_autorizacaoId","criancaId":"$_criancaId","profissionalId":"650000000000000000000003",'
      '"status":"$status","dataSolicitacao":"${agora.toIso8601String()}",'
      '"prazoResposta":"${agora.add(const Duration(hours: 2)).toIso8601String()}",'
      '"dataResposta":null,"dataExpiracao":$expiracao}';
}

const _detalhe =
    '{"id":"$_criancaId","nomeCompleto":"Helena Carvalho","cpf":"12345678909",'
    '"dataNascimento":"2024-05-10","sexo":"feminino","alergia":"Amendoim",'
    '"responsaveis":[{"nome":"Ana Carvalho"}]}';

Future<void> _abrir(WidgetTester tester, MockClient client) async {
  final criancaClient = MockClient(
    (request) async => http.Response(_detalhe, 200),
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
      home: AcessoCriancaScreen(
        login: LoginResponse(
          token: 'jwt-teste',
          tipoUsuario: 'profissional',
          expiraEm: DateTime.now().add(const Duration(hours: 1)),
        ),
        cpf: '12345678909',
        api: AutorizacaoApi(token: 'jwt-teste', client: client),
        vacinacaoApi: VacinacaoApi(token: 'jwt-teste', client: client),
        criancaApi: CriancaApi(token: 'jwt-teste', client: criancaClient),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// Desmonta a tela para cancelar os timers de acompanhamento.
Future<void> _fechar(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox());

void main() {
  testWidgets(
    'Sem solicitação: pede acesso, acompanha o pedido e mostra a aprovação',
    (tester) async {
      var consultas = 0;
      final client = MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/crianca/busca')) {
          return http.Response(_busca('null'), 200);
        }
        if (path.endsWith('/vacinacao')) return http.Response(_vacinas, 200);
        if (request.method == 'POST' && path.endsWith('/autorizacao')) {
          return http.Response(_autorizacao('pendente'), 201);
        }
        consultas++;
        return http.Response(
          _autorizacao(
            'aprovado',
            dataExpiracao: DateTime.now().add(const Duration(hours: 2)),
          ),
          200,
        );
      });

      await _abrir(tester, client);

      expect(find.text('Helena Carvalho'), findsOneWidget);
      expect(find.text('Responsável: Ana Carvalho'), findsOneWidget);
      expect(find.text('Solicitar acesso'), findsOneWidget);
      expect(find.text('123.456.789-09'), findsNothing);
      expect(find.textContaining('Alergias', findRichText: true), findsNothing);

      await tester.tap(find.text('Solicitar acesso'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Aguardando resposta'), findsOneWidget);
      expect(
        find.text('Aguardando a resposta do responsável…'),
        findsOneWidget,
      );
      expect(find.text('Solicitar acesso'), findsNothing);
      expect(consultas, 0);

      // O responsável aprova no aplicativo; a próxima consulta (5 s) traz o novo status.
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();

      expect(consultas, 1);
      expect(find.text('Aprovado'), findsOneWidget);
      expect(find.textContaining('Acesso liberado até'), findsOneWidget);

      // RF-104: com o acesso aprovado, o histórico de vacinas aparece.
      await tester.pump();
      expect(find.text('Histórico de vacinas'), findsOneWidget);
      expect(find.text('BCG'), findsOneWidget);
      expect(find.text('28/09/2026'), findsOneWidget);

      expect(find.text('Ana Carvalho'), findsOneWidget);
      expect(find.text('123.456.789-09'), findsOneWidget);
      expect(find.text('Feminino'), findsOneWidget);
      expect(
        find.text('Alergias: Amendoim', findRichText: true),
        findsOneWidget,
      );

      // Aprovado: o acompanhamento para.
      await tester.pump(const Duration(seconds: 15));
      expect(consultas, 1);

      await _fechar(tester);
    },
  );

  testWidgets(
    'Esperando a resposta: quando o responsável aprova, a própria tela mostra o status e os dados de saúde',
    (tester) async {
      var consultas = 0;
      final client = MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/crianca/busca')) {
          return http.Response(
            _busca(
              '{"id":"$_autorizacaoId","status":"pendente","dataExpiracao":null}',
            ),
            200,
          );
        }
        if (path.endsWith('/vacinacao')) return http.Response(_vacinas, 200);
        consultas++;
        return consultas == 1
            ? http.Response(_autorizacao('pendente'), 200)
            : http.Response(
                _autorizacao(
                  'aprovado',
                  dataExpiracao: DateTime.now().add(const Duration(hours: 8)),
                ),
                200,
              );
      });

      await _abrir(tester, client);

      expect(find.text('Aguardando resposta'), findsOneWidget);
      expect(find.text('Dados de saúde'), findsNothing);
      expect(find.text('Crescimento'), findsNothing);

      // Sem sair da tela: a próxima consulta (5 s) traz a aprovação.
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      await tester.pump();

      expect(find.text('Aprovado'), findsOneWidget);
      expect(find.textContaining('Acesso liberado até'), findsOneWidget);
      expect(find.text('Acesso liberado'), findsOneWidget);
      expect(find.text('Dados de saúde'), findsOneWidget);
      expect(find.text('Crescimento'), findsOneWidget);
      expect(find.text('Marcos de desenvolvimento'), findsOneWidget);
      expect(find.text('Anexos'), findsOneWidget);
      expect(find.text('Histórico de vacinas'), findsOneWidget);
      expect(find.text('BCG'), findsOneWidget);

      // Aprovado: o acompanhamento para.
      await tester.pump(const Duration(seconds: 15));
      expect(consultas, 2);

      await _fechar(tester);
    },
  );

  testWidgets('Sem acesso aprovado o histórico de vacinas não é consultado', (
    tester,
  ) async {
    var consultasVacinas = 0;
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/vacinacao')) consultasVacinas++;
      return http.Response(_busca('null'), 200);
    });

    await _abrir(tester, client);

    expect(find.text('Solicitar acesso'), findsOneWidget);
    expect(find.text('Histórico de vacinas'), findsNothing);
    expect(consultasVacinas, 0);

    await _fechar(tester);
  });

  testWidgets(
    'Aprovação vencida no backend: esconde o histórico e oferece nova solicitação',
    (tester) async {
      var buscas = 0;
      final client = MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/vacinacao')) {
          return http.Response(
            '{"errorCode":"AUTORIZACAO_EXPIRADA","message":"A sua autorizacao expirou."}',
            403,
          );
        }
        buscas++;
        // 1ª busca: ainda aprovado. 2ª (após o 403): já expirado.
        final status = buscas == 1 ? 'aprovado' : 'expirado';
        final fim = DateTime.now()
            .toUtc()
            .add(const Duration(hours: 1))
            .toIso8601String();
        return http.Response(
          _busca(
            '{"id":"$_autorizacaoId","status":"$status","dataExpiracao":"$fim"}',
          ),
          200,
        );
      });

      await _abrir(tester, client);
      await tester.pump();
      await tester.pump();

      expect(buscas, 2);
      expect(find.text('Expirado'), findsOneWidget);
      expect(find.text('Histórico de vacinas'), findsNothing);
      expect(find.text('Solicitar novamente'), findsOneWidget);

      await _fechar(tester);
    },
  );

  testWidgets('Pedido negado oferece uma nova solicitação', (tester) async {
    final client = MockClient(
      (request) async => http.Response(
        _busca(
          '{"id":"$_autorizacaoId","status":"negado","dataExpiracao":null}',
        ),
        200,
      ),
    );

    await _abrir(tester, client);

    expect(find.text('Negado'), findsOneWidget);
    expect(
      find.text(
        'O responsável negou o acesso. Você pode fazer uma nova solicitação.',
      ),
      findsOneWidget,
    );
    expect(find.text('Solicitar novamente'), findsOneWidget);

    await _fechar(tester);
  });

  testWidgets('CPF sem criança cadastrada mostra o aviso da busca', (
    tester,
  ) async {
    final client = MockClient(
      (request) async => http.Response(
        '{"errorCode":"CRIANCA_NAO_ENCONTRADA","message":"Crianca nao encontrada."}',
        404,
      ),
    );

    await _abrir(tester, client);

    expect(
      find.text('Nenhuma criança cadastrada com este CPF.'),
      findsOneWidget,
    );
    expect(find.text('Solicitar acesso'), findsNothing);

    await _fechar(tester);
  });
}
