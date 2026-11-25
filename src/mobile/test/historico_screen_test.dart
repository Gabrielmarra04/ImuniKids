import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids/core/api/historico_api.dart';
import 'package:imunikids/core/models/historico_models.dart';
import 'package:imunikids/features/historico/historico_detalhe_screen.dart';
import 'package:imunikids/features/historico/historico_screen.dart';

const _servidor = 'http://localhost:5149';

http.Response _json(Object corpo, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(corpo)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

// da mais recente para a mais antiga, como o back-end responde
List<Map<String, Object?>> _dados() => [
  {
    'data': '2026-08-14',
    'liberadoEm': '2026-08-14T12:42:00Z',
    'idadeMeses': 60,
    'profissional': {'id': 'p1', 'nome': 'Ana Ribeiro'},
    'cnes': '2105160',
    'estabelecimento': 'UBS Centro',
    'vacinas': [],
    'crescimento': {
      'id': 'c1',
      'peso': 18.4,
      'altura': 108.0,
      'perimetroCefalico': 50.5,
      'imc': 15.8,
    },
    'marcos': [
      {
        'id': 'm1',
        'faixaEtaria': '5 anos',
        'atingidos': 6,
        'total': 7,
        'naoAtingidos': ['Escreve o próprio nome'],
        'observacoes': 'Reforçar escrita.',
      },
    ],
    'anexos': [
      {
        'id': 'a1',
        'nomeArquivo': 'Relatório.pdf',
        'descricaoAnexo': null,
        'tipoConteudo': 'application/pdf',
        'tamanhoBytes': 219136,
      },
    ],
  },
  {
    'data': '2025-09-05',
    'liberadoEm': null,
    'idadeMeses': 49,
    'profissional': {'id': 'p2', 'nome': 'Paulo Teixeira'},
    'cnes': null,
    'estabelecimento': null,
    'vacinas': [
      {'id': 'v1', 'vacina': 'DTP', 'dose': '2º reforço', 'lote': 'DTP2507A'},
    ],
    'crescimento': null,
    'marcos': [],
    'anexos': [],
  },
];

Future<void> _abrir(
  WidgetTester tester, {
  required Future<http.Response> Function(http.Request) handler,
  SalvarAnexoDaConsulta? salvarAnexo,
  void Function()? aoSessaoExpirada,
}) async {
  tester.view.physicalSize = const Size(1080, 4800);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      supportedLocales: FLocalizations.supportedLocales,
      localizationsDelegates: const [...FLocalizations.localizationsDelegates],
      theme: FTheme.neutral.light.touch.toApproximateMaterialTheme(),
      builder: (context, child) => FTheme(
        data: FTheme.neutral.light.touch,
        child: FToaster(child: FTooltipGroup(child: child!)),
      ),
      // Mesmo container da aba na Home: FScaffold do Forui, sem Material
      // acima (um Scaffold aqui esconderia erros de "No Material widget").
      home: FScaffold(
        child: HistoricoScreen(
          token: 'jwt-teste',
          criancaId: 'abc123',
          nomeCrianca: 'João Pedro Silva',
          resolverServidor: () async => _servidor,
          criarApi: (baseUrl, token) => HistoricoApi(
            baseUrl: baseUrl,
            token: token,
            client: MockClient(handler),
          ),
          salvarAnexo: salvarAnexo,
          aoSessaoExpirada: aoSessaoExpirada,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Lista as consultas com data, profissional e unidade', (
    tester,
  ) async {
    await _abrir(tester, handler: (_) async => _json(_dados()));

    expect(find.text('Histórico'), findsOneWidget);
    expect(find.text('João'), findsOneWidget);

    expect(find.text('14 AGO 2026'), findsOneWidget);
    expect(find.text('Ana Ribeiro'), findsOneWidget);
    expect(find.text('UBS Centro'), findsOneWidget);
    expect(find.text('crescimento · marcos · 1 anexo'), findsOneWidget);

    expect(find.text('05 SET 2025'), findsOneWidget);
    expect(find.text('Paulo Teixeira'), findsOneWidget);
    expect(find.text('Unidade não informada'), findsOneWidget);

    // a mais recente vem primeiro
    expect(
      tester.getTopLeft(find.text('14 AGO 2026')).dy,
      lessThan(tester.getTopLeft(find.text('05 SET 2025')).dy),
    );
  });

  testWidgets('Tocar na consulta abre o resumo com data e horário', (
    tester,
  ) async {
    await _abrir(tester, handler: (_) async => _json(_dados()));

    await tester.tap(find.text('Ana Ribeiro'));
    await tester.pumpAndSettle();

    expect(find.text('14 de agosto de 2026 às 09:42'), findsOneWidget);
    expect(find.text('João tinha 5 anos'), findsOneWidget);
    expect(find.text('Estabelecimento · CNES 2105160'), findsOneWidget);
    expect(find.text('UBS Centro'), findsOneWidget);

    expect(find.text('Crescimento'), findsOneWidget);
    expect(find.text('18,4 kg'), findsOneWidget);
    expect(find.text('108 cm'), findsOneWidget);
    expect(find.text('15,8'), findsOneWidget);
    expect(find.text('5 anos · 6 de 7 marcos atingidos'), findsOneWidget);
    expect(find.text('Não atingido: Escreve o próprio nome'), findsOneWidget);
    expect(find.text('Observação: Reforçar escrita.'), findsOneWidget);
    expect(find.text('Relatório.pdf'), findsOneWidget);
    expect(find.text('PDF · 214 KB'), findsOneWidget);

    // sem vacinas nessa consulta, a seção não aparece
    expect(find.text('Vacinas aplicadas'), findsNothing);

    await tester.tap(find.text('Histórico'));
    await tester.pumpAndSettle();
    expect(find.text('14 AGO 2026'), findsOneWidget);
  });

  testWidgets('Consulta antiga mostra só a data e as vacinas', (tester) async {
    await _abrir(tester, handler: (_) async => _json(_dados()));

    await tester.tap(find.text('Paulo Teixeira'));
    await tester.pumpAndSettle();

    expect(find.text('5 de setembro de 2025'), findsOneWidget);
    expect(find.text('João tinha 4 anos e 1 mês'), findsOneWidget);
    expect(find.text('Estabelecimento'), findsOneWidget);
    expect(find.text('Unidade não informada'), findsOneWidget);
    expect(find.text('Vacinas aplicadas'), findsOneWidget);
    expect(find.text('DTP'), findsOneWidget);
    expect(find.text('2º reforço · Lote DTP2507A'), findsOneWidget);
    expect(find.text('Crescimento'), findsNothing);
    expect(find.text('Anexos'), findsNothing);
  });

  testWidgets('Baixar anexo usa o download e avisa quando salva', (
    tester,
  ) async {
    final baixados = <AnexoDaConsulta>[];
    await _abrir(
      tester,
      handler: (_) async => _json(_dados()),
      salvarAnexo: (anexo) async {
        baixados.add(anexo);
        return true;
      },
    );

    await tester.tap(find.text('Ana Ribeiro'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Baixar anexo'));
    await tester.pumpAndSettle();

    expect(baixados.single.id, 'a1');
    expect(find.text('Documento salvo com sucesso!'), findsOneWidget);
  });

  testWidgets('Sem consultas mostra o aviso', (tester) async {
    await _abrir(tester, handler: (_) async => _json(<Object>[]));

    expect(find.textContaining('Nenhuma consulta registrada ainda'), findsOneWidget);
  });

  testWidgets('Erro mostra a mensagem e tenta de novo', (tester) async {
    var chamadas = 0;
    await _abrir(
      tester,
      handler: (_) async {
        chamadas++;
        return chamadas == 1
            ? _json({'errorCode': 'ACESSO_NEGADO', 'message': 'x'}, 403)
            : _json(_dados());
      },
    );

    expect(find.text('Você não tem acesso aos dados desta criança.'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Ana Ribeiro'), findsOneWidget);
  });

  testWidgets('Sessão expirada chama o aviso', (tester) async {
    var avisado = false;
    await _abrir(
      tester,
      handler: (_) async => _json({'message': 'expirou'}, 401),
      aoSessaoExpirada: () => avisado = true,
    );

    expect(avisado, isTrue);
  });
}
