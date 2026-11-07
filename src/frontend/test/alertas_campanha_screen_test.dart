import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids_web/core/models/profissional_models.dart';
import 'package:imunikids_web/features/campanha/campanha_api.dart';
import 'package:imunikids_web/features/campanha/alertas_campanha_screen.dart';



const _respostaOk =
    '{"id":"650000000000000000000001","campanhaVacina":"Multivacinacao",'
    '"faixaEtariaAlvo":"","dataEnvio":"2026-11-20T12:00:00Z","canal":0,'
    '"mensagem":"A caderneta indica uma dose pendente.","status":"Enviado",'
    '"unidadeSaudeNome":"UBS Central","responsaveisNotificadosCount":3}';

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
      home: AlertasCampanhaScreen(
        login: LoginResponse(
          token: 'jwt-teste',
          tipoUsuario: 'profissional',
          expiraEm: DateTime.now().add(const Duration(hours: 1)),
        ),
        api: CampanhaApi(token: 'jwt-teste', client: client),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Future<void> _fechar(WidgetTester tester) => tester.pumpWidget(const SizedBox());

void main() {
  testWidgets('Renderiza o formulario com os campos e botoes', (tester) async {
    await _abrir(tester, MockClient((request) async => http.Response(_respostaOk, 201)));

    expect(find.text('Gerar alerta de campanha de vacinação'), findsOneWidget);
    expect(find.text('Campanha / Vacina'), findsOneWidget);
    expect(find.text('Faixa etária alvo'), findsOneWidget);
    expect(find.text('Canal'), findsOneWidget);
    expect(find.text('Mensagem'), findsOneWidget);
    expect(find.text('Enviar alerta'), findsOneWidget);
    expect(find.text('Retornar'), findsOneWidget);

    await _fechar(tester);
  });

  testWidgets('Mostra os rotulos corretos dos canais', (tester) async {
    await _abrir(tester, MockClient((request) async => http.Response(_respostaOk, 201)));

    // Rótulos corrigidos: email = "Somente E-mail", push = "Somente app".
    expect(find.text('App + E-mail'), findsOneWidget);
    expect(find.text('Somente E-mail'), findsOneWidget);
    expect(find.text('Somente app'), findsOneWidget);

    await _fechar(tester);
  });

  testWidgets('Validacao impede envio com campos invalidos', (tester) async {
    var chamou = false;
    await _abrir(
      tester,
      MockClient((request) async {
        chamou = true;
        return http.Response(_respostaOk, 201);
      }),
    );

    // Envia o formulário vazio: os validators devem barrar.
    await tester.tap(find.text('Enviar alerta'));
    await tester.pump();

    expect(find.text('Mínimo 3 caracteres'), findsOneWidget);
    expect(find.text('Mínimo 10 caracteres'), findsOneWidget);
    expect(chamou, isFalse); // a API não foi chamada

    await _fechar(tester);
  });

  testWidgets('Envio com sucesso mostra o toast de confirmacao', (tester) async {
    await _abrir(tester, MockClient((request) async => http.Response(_respostaOk, 201)));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ex.: Multivacinação – Sarampo'),
      'Multivacinacao Sarampo',
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Ex.: A caderneta de vacinação do seu filho(a) indica uma dose pendente.',
      ),
      'A caderneta indica uma dose pendente.',
    );
    await tester.pump();

    await tester.tap(find.text('Enviar alerta'));
    await tester.pump(); // dispara o envio
    await tester.pump(); // processa a resposta + mostra o toast

    expect(find.text('Alerta enviado'), findsOneWidget);
    expect(find.text('Alerta enviado para 3 responsáveis.'), findsOneWidget);


    await _fechar(tester);
  });

  testWidgets('Erro da API exibe a mensagem na tela', (tester) async {
    await _abrir(
      tester,
      MockClient((request) async => http.Response(
            '{"errorCode":"DADOS_INVALIDOS","message":"Mensagem invalida."}',
            400,
          )),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ex.: Multivacinação – Sarampo'),
      'Multivacinacao Sarampo',
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Ex.: A caderneta de vacinação do seu filho(a) indica uma dose pendente.',
      ),
      'Uma mensagem com mais de dez caracteres.',
    );
    await tester.pump();

    await tester.tap(find.text('Enviar alerta'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Mensagem invalida.'), findsOneWidget);

    await _fechar(tester);
  });
}
