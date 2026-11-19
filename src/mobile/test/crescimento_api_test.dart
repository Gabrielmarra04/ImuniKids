import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids/core/api/api_exception.dart';
import 'package:imunikids/core/api/crescimento_api.dart';

const _servidor = 'http://localhost:5149';

http.Response _json(Object corpo, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(corpo)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, Object?> _item(String id, String data, int meses, double peso) => {
  'id': id,
  'dataConsulta': data,
  'idadeMeses': meses,
  'peso': peso,
  'altura': 80.0,
  'perimetroCefalico': 46.0,
  'imc': null,
};

CrescimentoApi _api(Future<http.Response> Function(http.Request) handler, {List<http.Request>? requisicoes}) =>
    CrescimentoApi(
      baseUrl: _servidor,
      token: 'jwt-teste',
      client: MockClient((request) {
        requisicoes?.add(request);
        return handler(request);
      }),
    );

void main() {
  test('GET na rota da criança com o token do responsável', () async {
    final requisicoes = <http.Request>[];
    final api = _api((_) async => _json([_item('1', '2026-05-10', 24, 12.4)]), requisicoes: requisicoes);

    final itens = await api.listar('abc123');

    expect(requisicoes.single.method, 'GET');
    expect(requisicoes.single.url.toString(), '$_servidor/api/v1/crianca/abc123/crescimento');
    expect(requisicoes.single.headers['Authorization'], 'Bearer jwt-teste');
    expect(itens.single.peso, 12.4);
    expect(itens.single.imc, isNull);
  });

  test('devolve da medição mais antiga para a mais recente', () async {
    // o back-end responde do mais recente ao mais antigo
    final api = _api(
      (_) async => _json([
        _item('3', '2026-05-10', 24, 12.4),
        _item('2', '2025-11-10', 18, 11.0),
        _item('1', '2025-05-10', 12, 9.6),
      ]),
    );

    final itens = await api.listar('abc123');

    expect(itens.map((i) => i.id), ['1', '2', '3']);
  });

  test('na mesma data mantém a ordem recebida', () async {
    final api = _api(
      (_) async => _json([
        _item('a', '2026-11-16', 30, 13.0),
        _item('b', '2026-11-16', 30, 13.4),
        _item('c', '2026-11-16', 30, 13.8),
      ]),
    );

    final itens = await api.listar('abc123');

    expect(itens.map((i) => i.id), ['a', 'b', 'c']);
  });

  test('lista vazia vira lista vazia', () async {
    final api = _api((_) async => _json(<Object>[]));

    expect(await api.listar('abc123'), isEmpty);
  });

  test('403 vira ApiException com o código do back-end', () async {
    final api = _api(
      (_) async => _json({'errorCode': 'ACESSO_NEGADO', 'message': 'Sem permissao.'}, 403),
    );

    await expectLater(
      api.listar('abc123'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 403)
            .having((e) => e.errorCode, 'errorCode', 'ACESSO_NEGADO'),
      ),
    );
  });

  test('resposta que não é lista vira erro', () async {
    final api = _api((_) async => _json({'x': 1}));

    await expectLater(api.listar('abc123'), throwsA(isA<ApiException>()));
  });
}
