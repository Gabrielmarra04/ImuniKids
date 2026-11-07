import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids_web/core/api/vacinacao_api.dart';
import 'package:imunikids_web/features/vacinacao/historico_vacinas_card.dart';

const _criancaId = '650000000000000000000001';

class _Chamadas {
  int sessaoExpirada = 0;
  int perdeuAcesso = 0;
}

Future<_Chamadas> _abrir(WidgetTester tester, MockClient client) async {
  final chamadas = _Chamadas();
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: HistoricoVacinasCard(
            criancaId: _criancaId,
            api: VacinacaoApi(token: 'jwt-teste', client: client),
            aoSessaoExpirada: () async => chamadas.sessaoExpirada++,
            aoPerderAcesso: () => chamadas.perdeuAcesso++,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return chamadas;
}

void main() {
  testWidgets('Lista as doses na ordem da API com data, dose, lote e quem aplicou', (tester) async {
    final client = MockClient(
      (_) async => http.Response(
        '[{"id":"v2","vacina":"Hepatite B","dataAplicacao":"2026-09-28","lote":"XYZ456","dose":"1a dose",'
        '"profissional":{"id":"p1","nome":"Rodrigo Figueiredo"}},'
        '{"id":"v1","vacina":"BCG","dataAplicacao":"2026-09-02","lote":"ABC123","dose":"Unica",'
        '"profissional":null}]',
        200,
      ),
    );

    await _abrir(tester, client);

    expect(find.text('Histórico de vacinas'), findsOneWidget);
    expect(find.textContaining('2 vacinas aplicadas'), findsOneWidget);
    expect(find.text('28/09/2026'), findsOneWidget);
    expect(find.text('02/09/2026'), findsOneWidget);
    expect(find.text('Dose: 1a dose'), findsOneWidget);
    expect(find.text('Lote: ABC123'), findsOneWidget);
    expect(find.text('Aplicada por: Rodrigo Figueiredo'), findsOneWidget);
    expect(find.text('Aplicada por: não informado'), findsOneWidget);

    // A mais recente aparece primeiro.
    final hepatite = tester.getTopLeft(find.text('Hepatite B')).dy;
    final bcg = tester.getTopLeft(find.text('BCG')).dy;
    expect(hepatite, lessThan(bcg));
  });

  testWidgets('Criança sem vacinas mostra aviso de histórico vazio', (tester) async {
    await _abrir(tester, MockClient((_) async => http.Response('[]', 200)));

    expect(find.text('Nenhuma vacina registrada para esta criança até o momento.'), findsOneWidget);
  });

  testWidgets('Autorização expirada mostra o aviso e avisa a tela', (tester) async {
    final chamadas = await _abrir(
      tester,
      MockClient(
        (_) async => http.Response(
          '{"errorCode":"AUTORIZACAO_EXPIRADA","message":"A sua autorizacao expirou."}',
          403,
        ),
      ),
    );

    expect(find.textContaining('Sua autorização de acesso a esta criança expirou'), findsOneWidget);
    expect(chamadas.perdeuAcesso, 1);
    expect(chamadas.sessaoExpirada, 0);
  });

  testWidgets('Sessão vencida (401) encerra a sessão', (tester) async {
    final chamadas = await _abrir(
      tester,
      MockClient(
        (_) async => http.Response('{"errorCode":"TOKEN_EXPIRADO","message":"Token expirado."}', 401),
      ),
    );

    expect(chamadas.sessaoExpirada, 1);
    expect(chamadas.perdeuAcesso, 0);
  });

  testWidgets('Falha de rede oferece tentar novamente e recarrega', (tester) async {
    var tentativas = 0;
    final client = MockClient((_) async {
      tentativas++;
      if (tentativas == 1) throw http.ClientException('sem rede');
      return http.Response(
        '[{"id":"v1","vacina":"BCG","dataAplicacao":"2026-09-02","lote":"ABC123","dose":"Unica","profissional":null}]',
        200,
      );
    });

    await _abrir(tester, client);

    expect(find.textContaining('Não foi possível carregar o histórico'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));
    await tester.pump();
    await tester.pump();

    expect(tentativas, 2);
    expect(find.text('BCG'), findsOneWidget);
  });
}
