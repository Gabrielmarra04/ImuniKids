import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids/core/api/api_exception.dart';
import 'package:imunikids/core/api/historico_api.dart';
import 'package:imunikids/features/historico/historico_comum.dart';

const _servidor = 'http://localhost:5149';

http.Response _json(Object corpo, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(corpo)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, Object?> consultaCompleta() => {
  'data': '2026-08-14',
  'liberadoEm': '2026-08-14T12:42:00Z',
  'idadeMeses': 60,
  'profissional': {'id': 'p1', 'nome': 'Ana Ribeiro'},
  'cnes': '2105160',
  'estabelecimento': 'UBS Centro',
  'vacinas': [
    {'id': 'v1', 'vacina': 'DTP', 'dose': '2º reforço', 'lote': 'DTP2507A'},
    {'id': 'v2', 'vacina': 'Varicela', 'dose': '2ª dose', 'lote': 'VAR2506D'},
  ],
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
      'nomeArquivo': 'receita.pdf',
      'descricaoAnexo': null,
      'tipoConteudo': 'application/pdf',
      'tamanhoBytes': 219136,
    },
  ],
};

void main() {
  test('Busca o histórico da criança com o token', () async {
    late http.Request pedido;
    final api = HistoricoApi(
      baseUrl: _servidor,
      token: 'jwt-teste',
      client: MockClient((request) async {
        pedido = request;
        return _json([consultaCompleta()]);
      }),
    );

    final consultas = await api.listar('abc123');

    expect(pedido.method, 'GET');
    expect(pedido.url.toString(), '$_servidor/api/v1/crianca/abc123/historico');
    expect(pedido.headers['Authorization'], 'Bearer jwt-teste');

    final consulta = consultas.single;
    expect(consulta.data, DateTime(2026, 8, 14));
    // 12:42 em UTC = 09:42 em Brasília, qualquer que seja o fuso do aparelho
    expect(consulta.liberadoEm, DateTime(2026, 8, 14, 9, 42));
    expect(tituloDaConsulta(consulta), '14 de agosto de 2026 às 09:42');
    expect(consulta.profissionalNome, 'Ana Ribeiro');
    expect(consulta.cnes, '2105160');
    expect(consulta.estabelecimento, 'UBS Centro');
    expect(consulta.vacinas.map((v) => v.vacina), ['DTP', 'Varicela']);
    expect(consulta.crescimento!.peso, 18.4);
    expect(consulta.marcos.single.naoAtingidos, ['Escreve o próprio nome']);
    expect(consulta.anexos.single.nomeArquivo, 'receita.pdf');
    expect(consulta.resumo, '2 vacinas · crescimento · marcos · 1 anexo');
  });

  test('Consulta de registro antigo vem sem horário e sem unidade', () async {
    final api = HistoricoApi(
      baseUrl: _servidor,
      token: 'jwt-teste',
      client: MockClient(
        (_) async => _json([
          {
            'data': '2025-09-05',
            'liberadoEm': null,
            'idadeMeses': 49,
            'profissional': {'id': 'p1', 'nome': null},
            'cnes': null,
            'estabelecimento': null,
            'vacinas': [
              {'id': 'v1', 'vacina': 'DTP', 'dose': 'Reforço', 'lote': 'L1'},
            ],
            'crescimento': null,
            'marcos': [],
            'anexos': [],
          },
        ]),
      ),
    );

    final consulta = (await api.listar('abc123')).single;

    expect(consulta.liberadoEm, isNull);
    expect(consulta.profissionalNome, isNull);
    expect(consulta.estabelecimento, isNull);
    expect(consulta.crescimento, isNull);
    expect(consulta.resumo, '1 vacina');
    expect(tituloDaConsulta(consulta), '5 de setembro de 2025');
  });

  test('Erro do servidor vira ApiException com o status', () async {
    final api = HistoricoApi(
      baseUrl: _servidor,
      token: 'jwt-teste',
      client: MockClient(
        (_) async => _json({
          'errorCode': 'ACESSO_NEGADO',
          'message': 'Sem permissão.',
        }, 403),
      ),
    );

    await expectLater(
      api.listar('abc123'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 403)),
    );
  });

  group('Formatação', () {
    test('datas, hora e idade', () {
      expect(dataDaLista(DateTime(2026, 8, 14)), '14 AGO 2026');
      expect(dataPorExtenso(DateTime(2026, 5, 2)), '2 de maio de 2026');
      expect(hora(DateTime(2026, 5, 2, 9, 5)), '09:05');
      expect(idadePorExtenso(56), '4 anos e 8 meses');
      expect(idadePorExtenso(12), '1 ano');
      expect(idadePorExtenso(13), '1 ano e 1 mês');
      expect(idadePorExtenso(7), '7 meses');
      expect(mesesDesde(DateTime(2021, 8, 20), DateTime(2026, 11, 24)), 63);
    });

    test('medidas sem casa decimal desnecessária', () {
      expect(medida(18.4), '18,4');
      expect(medida(108), '108');
      expect(medida(103.5), '103,5');
    });
  });
}
