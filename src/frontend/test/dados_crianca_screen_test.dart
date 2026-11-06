import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids_web/core/api/crianca_api.dart';
import 'package:imunikids_web/core/api/vacinacao_api.dart';
import 'package:imunikids_web/core/models/profissional_models.dart';
import 'package:imunikids_web/features/crianca/dados_crianca_screen.dart';

const _criancaId = '650000000000000000000001';

const _vacinas =
    '[{"id":"650000000000000000000010","vacina":"BCG","dataAplicacao":"2026-09-28",'
    '"lote":"ABC123","dose":"Unica","profissional":{"id":"650000000000000000000003","nome":"Rodrigo Figueiredo"}}]';

String _detalhe({String alergia = 'null'}) =>
    '{"id":"$_criancaId","nomeCompleto":"Helena Carvalho","cpf":"12345678909",'
    '"dataNascimento":"2024-05-10","sexo":"feminino","alergia":$alergia,'
    '"responsaveis":[{"nome":"Ana Carvalho"}]}';

Future<int Function()> _abrir(
  WidgetTester tester, {
  required DateTime? acessoAte,
  http.Response Function()? resposta,
  String? detalhe,
}) async {
  var consultas = 0;
  final client = MockClient((request) async {
    consultas++;
    return resposta?.call() ?? http.Response(_vacinas, 200);
  });
  final criancaClient = MockClient(
    (request) async => http.Response(detalhe ?? _detalhe(), 200),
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
      home: DadosCriancaScreen(
        login: LoginResponse(
          token: 'jwt-teste',
          tipoUsuario: 'profissional',
          expiraEm: DateTime.now().add(const Duration(hours: 8)),
        ),
        criancaId: _criancaId,
        nomeCrianca: 'Helena Carvalho',
        acessoAte: acessoAte,
        vacinacaoApi: VacinacaoApi(token: 'jwt-teste', client: client),
        criancaApi: CriancaApi(token: 'jwt-teste', client: criancaClient),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return () => consultas;
}

/// Desmonta a tela para cancelar o timer do fim do acesso.
Future<void> _fechar(WidgetTester tester) => tester.pumpWidget(const SizedBox());

void main() {
  testWidgets('Com acesso liberado mostra vacinas e os atalhos de crescimento, marcos e anexos', (tester) async {
    await _abrir(tester, acessoAte: DateTime.now().add(const Duration(hours: 2)));

    expect(find.text('Helena Carvalho'), findsOneWidget);
    expect(find.textContaining('Acesso liberado pelo responsável até'), findsOneWidget);
    expect(find.text('Dados de saúde'), findsOneWidget);
    expect(find.text('Crescimento'), findsOneWidget);
    expect(find.text('Marcos de desenvolvimento'), findsOneWidget);
    expect(find.text('Anexos'), findsOneWidget);
    expect(find.text('Histórico de vacinas'), findsOneWidget);
    expect(find.text('BCG'), findsOneWidget);
    expect(find.text('Acesso encerrado'), findsNothing);

    await _fechar(tester);
  });

  testWidgets('Cartão com o nome mostra responsável, CPF, nascimento, sexo e alergias', (tester) async {
    await _abrir(
      tester,
      acessoAte: DateTime.now().add(const Duration(hours: 2)),
      detalhe: _detalhe(alergia: '"Lactose"'),
    );

    expect(find.text('Responsável'), findsOneWidget);
    expect(find.text('Ana Carvalho'), findsOneWidget);
    expect(find.text('CPF'), findsOneWidget);
    expect(find.text('123.456.789-09'), findsOneWidget);
    expect(find.text('Data de nascimento'), findsOneWidget);
    expect(find.textContaining('10/05/2024'), findsOneWidget);
    expect(find.text('Sexo'), findsOneWidget);
    expect(find.text('Feminino'), findsOneWidget);
    expect(find.text('Alergias: Lactose', findRichText: true), findsOneWidget);

    await _fechar(tester);
  });

  testWidgets('Sem alergia registrada, o cartão não mostra alergias', (tester) async {
    await _abrir(tester, acessoAte: DateTime.now().add(const Duration(hours: 2)));

    expect(find.text('123.456.789-09'), findsOneWidget);
    expect(find.textContaining('Alergias', findRichText: true), findsNothing);

    await _fechar(tester);
  });

  testWidgets('Quando a liberação vence, os dados da criança ficam bloqueados', (tester) async {
    await _abrir(tester, acessoAte: DateTime.now().add(const Duration(minutes: 1)));
    expect(find.text('Crescimento'), findsOneWidget);

    await tester.pump(const Duration(minutes: 1, seconds: 1));
    await tester.pump();

    expect(find.text('Acesso encerrado'), findsOneWidget);
    expect(find.text('Expirado'), findsOneWidget);
    expect(find.text('123.456.789-09'), findsNothing);
    expect(find.text('Crescimento'), findsNothing);
    expect(find.text('Anexos'), findsNothing);
    expect(find.text('Histórico de vacinas'), findsNothing);

    await _fechar(tester);
  });

  testWidgets('Liberação já vencida abre bloqueada e não consulta a API', (tester) async {
    final consultas = await _abrir(
      tester,
      acessoAte: DateTime.now().subtract(const Duration(minutes: 5)),
    );

    expect(find.text('Acesso encerrado'), findsOneWidget);
    expect(find.text('Dados de saúde'), findsNothing);
    expect(consultas(), 0);

    await _fechar(tester);
  });

  testWidgets('Se a API recusar o acesso (403), a tela bloqueia os dados', (tester) async {
    await _abrir(
      tester,
      acessoAte: DateTime.now().add(const Duration(hours: 2)),
      resposta: () => http.Response(
        '{"errorCode":"AUTORIZACAO_EXPIRADA","message":"expirou"}',
        403,
      ),
    );
    await tester.pump();

    expect(find.text('Acesso encerrado'), findsOneWidget);
    expect(find.text('Crescimento'), findsNothing);

    await _fechar(tester);
  });
}
