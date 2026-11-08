import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids_web/core/api/autorizacao_api.dart';
import 'package:imunikids_web/core/config/brand_colors.dart';
import 'package:imunikids_web/core/models/profissional_models.dart';
import 'package:imunikids_web/features/crianca/dados_crianca_screen.dart';
import 'package:imunikids_web/features/painel/painel_screen.dart';

String _item(String nome, String status, {DateTime? dataExpiracao}) {
  final agora = DateTime.now().toUtc();
  final expiracao = dataExpiracao == null ? 'null' : '"${dataExpiracao.toUtc().toIso8601String()}"';
  return '{"id":"id-$nome","criancaId":"crianca-$nome","nomeCrianca":"$nome","status":"$status",'
      '"dataSolicitacao":"${agora.toIso8601String()}",'
      '"prazoResposta":"${agora.add(const Duration(hours: 2)).toIso8601String()}",'
      '"dataResposta":null,"dataExpiracao":$expiracao}';
}

Future<void> _abrir(WidgetTester tester, MockClient client) async {
  // Tela de teste mais alta: o card "Resumo de hoje" empurra a lista para baixo.
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      supportedLocales: FLocalizations.supportedLocales,
      localizationsDelegates: const [...FLocalizations.localizationsDelegates],
      theme: FTheme.neutral.light.desktop.toApproximateMaterialTheme(),
      builder: (context, child) => FTheme(
        data: FTheme.neutral.light.desktop,
        child: FToaster(child: FTooltipGroup(child: child!)),
      ),
      home: PainelScreen(
        login: LoginResponse(
          token: 'jwt-teste',
          tipoUsuario: 'profissional',
          expiraEm: DateTime.now().add(const Duration(hours: 1)),
        ),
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
  testWidgets('Painel mostra a situação de cada criança com os quatro status e filtra', (tester) async {
    final duasHoras = DateTime.now().add(const Duration(hours: 2));
    final client = MockClient(
      (request) async => http.Response(
        '[${_item('Helena', 'pendente')},${_item('Pedro', 'aprovado', dataExpiracao: duasHoras)},'
        '${_item('Laura', 'negado')},${_item('Davi', 'expirado')}]',
        200,
      ),
    );

    await _abrir(tester, client);

    expect(find.text('Solicitações de acesso'), findsOneWidget);
    // O card "Em construção" não faz mais parte do painel.
    expect(find.text('Em construção'), findsNothing);

    // O rótulo do botão de alertas fica branco (primaryForeground) sobre a marca.
    final rotuloDoBotao = tester.element(find.text('Gerar alerta de campanha'));
    expect(
      DefaultTextStyle.of(rotuloDoBotao).style.color,
      ImuniColors.primaryForeground,
    );

    for (final nome in ['Helena', 'Pedro', 'Laura', 'Davi']) {
      expect(find.text(nome), findsOneWidget);
    }
    for (final selo in ['Aguardando resposta', 'Aprovado', 'Negado', 'Expirado']) {
      expect(find.text(selo), findsOneWidget);
    }
    expect(find.text('Todas (4)'), findsOneWidget);
    expect(find.text('Negado (1)'), findsOneWidget);

    await tester.tap(find.text('Negado (1)'));
    await tester.pump();

    expect(find.text('Laura'), findsOneWidget);
    expect(find.text('Helena'), findsNothing);
    expect(find.text('Pedro'), findsNothing);

    await _fechar(tester);
  });

  testWidgets('Lista com mais de 5 solicitações é paginada de 5 em 5', (tester) async {
    final itens = [
      for (var i = 1; i <= 6; i++) _item('Criança $i', 'negado'),
      _item('Criança 7', 'aprovado', dataExpiracao: DateTime.now().add(const Duration(hours: 2))),
    ];
    await _abrir(tester, MockClient((request) async => http.Response('[${itens.join(',')}]', 200)));

    for (var i = 1; i <= 5; i++) {
      expect(find.text('Criança $i'), findsOneWidget);
    }
    expect(find.text('Criança 6'), findsNothing);
    expect(find.text('Página 1 de 2'), findsOneWidget);
    expect(find.text('1–5 de 7'), findsOneWidget);

    // Os controles podem ficar abaixo da área visível da tela de teste.
    await tester.ensureVisible(find.byTooltip('Próxima página'));
    await tester.pump();
    await tester.tap(find.byTooltip('Próxima página'));
    await tester.pump();

    expect(find.text('Criança 1'), findsNothing);
    expect(find.text('Criança 6'), findsOneWidget);
    expect(find.text('Criança 7'), findsOneWidget);
    expect(find.text('Página 2 de 2'), findsOneWidget);
    expect(find.text('6–7 de 7'), findsOneWidget);

    // Trocar o filtro volta para a primeira página; com 6 negadas ainda há 2 páginas.
    // A barra de abas fica no topo do card, fora da área visível após a rolagem.
    await tester.ensureVisible(find.text('Negado (6)'));
    await tester.pump();
    await tester.tap(find.text('Negado (6)'));
    await tester.pump();

    expect(find.text('Criança 1'), findsOneWidget);
    expect(find.text('Página 1 de 2'), findsOneWidget);

    // Com até 5 itens não há paginação.
    await tester.ensureVisible(find.text('Aprovado (1)'));
    await tester.pump();
    await tester.tap(find.text('Aprovado (1)'));
    await tester.pump();

    expect(find.text('Criança 7'), findsOneWidget);
    expect(find.byTooltip('Próxima página'), findsNothing);

    await _fechar(tester);
  });

  testWidgets('Pedido pendente é acompanhado até o responsável responder', (tester) async {
    var consultas = 0;
    final client = MockClient((request) async {
      consultas++;
      final status = consultas == 1 ? 'pendente' : 'aprovado';
      final expiracao = consultas == 1 ? null : DateTime.now().add(const Duration(hours: 2));
      return http.Response('[${_item('Helena', status, dataExpiracao: expiracao)}]', 200);
    });

    await _abrir(tester, client);
    expect(find.text('Aguardando resposta'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump();

    expect(consultas, 2);
    expect(find.text('Aprovado'), findsOneWidget);
    expect(find.textContaining('Acesso liberado até'), findsOneWidget);

    // Sem pendentes, a lista não é mais consultada a cada 5 s.
    await tester.pump(const Duration(seconds: 15));
    expect(consultas, 2);

    await _fechar(tester);
  });

  testWidgets('Com acesso aprovado, o nome da criança chama para o clique e abre os dados de saúde', (tester) async {
    final duasHoras = DateTime.now().add(const Duration(hours: 2));
    final client = MockClient(
      (request) async => http.Response(
        '[${_item('Pedro', 'aprovado', dataExpiracao: duasHoras)},${_item('Laura', 'negado')}]',
        200,
      ),
    );

    await _abrir(tester, client);

    expect(find.text('Ver dados de saúde'), findsOneWidget);
    expect(find.byTooltip('Abrir os dados de saúde de Pedro'), findsOneWidget);
    expect(find.byTooltip('Abrir os dados de saúde de Laura'), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);

    await tester.tap(find.text('Pedro'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(DadosCriancaScreen), findsOneWidget);
    expect(find.text('Dados de saúde'), findsOneWidget);
    expect(find.text('Marcos de desenvolvimento'), findsOneWidget);

    await _fechar(tester);
  });

  testWidgets('Sem acesso aprovado, o nome da criança não abre os dados', (tester) async {
    final client = MockClient(
      (request) async => http.Response('[${_item('Helena', 'pendente')},${_item('Davi', 'expirado')}]', 200),
    );

    await _abrir(tester, client);

    expect(find.text('Ver dados de saúde'), findsNothing);

    await tester.tap(find.text('Helena'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(DadosCriancaScreen), findsNothing);

    await _fechar(tester);
  });

  testWidgets('Sem solicitações mostra como começar', (tester) async {
    await _abrir(tester, MockClient((request) async => http.Response('[]', 200)));

    expect(
      find.text('Nenhuma solicitação de acesso ainda. Busque uma criança pelo CPF no campo acima para solicitar.'),
      findsOneWidget,
    );

    await _fechar(tester);
  });
}