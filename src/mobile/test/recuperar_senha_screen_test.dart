import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids/core/api/recuperar_senha_api.dart';
import 'package:imunikids/features/recuperar_senha/recuperar_senha_screen.dart';

Widget _app(Widget child) => MaterialApp(
  supportedLocales: FLocalizations.supportedLocales,
  localizationsDelegates: const [...FLocalizations.localizationsDelegates],
  theme: FTheme.neutral.light.touch.toApproximateMaterialTheme(),
  builder: (context, child) => FTheme(
    data: FTheme.neutral.light.touch,
    child: FToaster(child: FTooltipGroup(child: child!)),
  ),
  home: child,
);

class _Abridor extends StatefulWidget {
  const _Abridor({required this.tela});

  final Widget tela;

  @override
  State<_Abridor> createState() => _AbridorState();
}

class _AbridorState extends State<_Abridor> {
  String? devolvido;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text('devolvido: $devolvido'),
      FButton(
        onPress: () async {
          final email = await Navigator.of(context).push<String>(
            MaterialPageRoute<String>(builder: (_) => widget.tela),
          );
          setState(() => devolvido = email);
        },
        child: const Text('Abrir'),
      ),
    ],
  );
}

Future<void> _tocar(WidgetTester tester, Finder alvo) async {
  await tester.ensureVisible(alvo);
  await tester.pumpAndSettle();
  await tester.tap(alvo);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Fluxo completo: envia código, redefine e devolve o e-mail', (
    tester,
  ) async {
    final requisicoes = <http.Request>[];
    final client = MockClient((req) async {
      requisicoes.add(req);
      return req.url.path.endsWith('/solicitar')
          ? http.Response('', 202)
          : http.Response('', 204);
    });

    await tester.pumpWidget(
      _app(
        _Abridor(
          tela: RecuperarSenhaScreen(
            baseUrl: 'http://servidor',
            emailInicial: 'ana@email.com',
            criarApi: (base) =>
                RecuperarSenhaApi(baseUrl: base, client: client),
          ),
        ),
      ),
    );
    await _tocar(tester, find.text('Abrir'));

    // Passo 1: e-mail já vem preenchido com o digitado no login.
    expect(find.text('Esqueceu sua senha?'), findsOneWidget);
    expect(find.text('ana@email.com'), findsOneWidget);
    await _tocar(tester, find.widgetWithText(FButton, 'Enviar código'));

    expect(requisicoes, hasLength(1));
    expect(jsonDecode(requisicoes.single.body), {'email': 'ana@email.com'});

    // Passo 2: código + nova senha.
    expect(find.text('Crie uma nova senha'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).at(0), '123456');
    await tester.enterText(find.byType(EditableText).at(1), 'novaSenha1');
    await tester.enterText(find.byType(EditableText).at(2), 'novaSenha1');
    await _tocar(tester, find.widgetWithText(FButton, 'Redefinir senha'));

    expect(requisicoes, hasLength(2));
    expect(jsonDecode(requisicoes.last.body), {
      'email': 'ana@email.com',
      'codigo': '123456',
      'novaSenha': 'novaSenha1',
    });

    expect(find.text('devolvido: ana@email.com'), findsOneWidget);
  });

  testWidgets('Valida código e confirmação sem chamar o servidor', (
    tester,
  ) async {
    var chamadasConfirmar = 0;
    final client = MockClient((req) async {
      if (req.url.path.endsWith('/confirmar')) chamadasConfirmar++;
      return http.Response('', req.url.path.endsWith('/solicitar') ? 202 : 204);
    });

    await tester.pumpWidget(
      _app(
        RecuperarSenhaScreen(
          baseUrl: 'http://servidor',
          emailInicial: 'ana@email.com',
          criarApi: (base) => RecuperarSenhaApi(baseUrl: base, client: client),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _tocar(tester, find.widgetWithText(FButton, 'Enviar código'));

    await tester.enterText(find.byType(EditableText).at(0), '123');
    await tester.enterText(find.byType(EditableText).at(1), 'novaSenha1');
    await tester.enterText(find.byType(EditableText).at(2), 'outraSenha');
    await _tocar(tester, find.widgetWithText(FButton, 'Redefinir senha'));

    expect(find.text('Informe os 6 dígitos do código.'), findsOneWidget);
    expect(find.text('As senhas não conferem.'), findsOneWidget);
    expect(chamadasConfirmar, 0);
  });

  testWidgets('Código inválido mostra o aviso e continua no passo 2', (
    tester,
  ) async {
    final client = MockClient((req) async {
      if (req.url.path.endsWith('/solicitar')) return http.Response('', 202);
      return http.Response(
        jsonEncode({'errorCode': 'CODIGO_INVALIDO', 'message': 'x'}),
        400,
      );
    });

    await tester.pumpWidget(
      _app(
        RecuperarSenhaScreen(
          baseUrl: 'http://servidor',
          emailInicial: 'ana@email.com',
          criarApi: (base) => RecuperarSenhaApi(baseUrl: base, client: client),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _tocar(tester, find.widgetWithText(FButton, 'Enviar código'));

    await tester.enterText(find.byType(EditableText).at(0), '000000');
    await tester.enterText(find.byType(EditableText).at(1), 'novaSenha1');
    await tester.enterText(find.byType(EditableText).at(2), 'novaSenha1');
    await _tocar(tester, find.widgetWithText(FButton, 'Redefinir senha'));

    expect(find.textContaining('Código inválido ou expirado'), findsOneWidget);
    expect(find.text('Crie uma nova senha'), findsOneWidget);
  });

  testWidgets('Sem servidor avisa e não avança', (tester) async {
    await tester.pumpWidget(
      _app(
        RecuperarSenhaScreen(
          emailInicial: 'ana@email.com',
          serverDiscovery: () async => null,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _tocar(tester, find.widgetWithText(FButton, 'Enviar código'));

    expect(find.textContaining('Servidor não encontrado'), findsOneWidget);
    expect(find.text('Esqueceu sua senha?'), findsOneWidget);
  });
}
