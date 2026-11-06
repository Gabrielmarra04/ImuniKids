import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids_web/core/api/api_exception.dart';
import 'package:imunikids_web/core/api/vacinacao_api.dart';
import 'dart:convert';

const _criancaId = '650000000000000000000001';

VacinacaoApi _api(MockClient client) => VacinacaoApi(token: 'jwt-teste', client: client);

void main() {
  group('VacinacaoApi (RF-104)', () {
    test('GET na rota da criança com o token e desserializa as doses', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(
          request.url.toString(),
          'http://localhost:5050/api/v1/crianca/$_criancaId/vacinacao',
        );
        expect(request.headers['Authorization'], 'Bearer jwt-teste');
        return http.Response(
          '[{"id":"v2","vacina":"Hepatite B","dataAplicacao":"2026-09-28","lote":"XYZ456","dose":"1a dose",'
          '"profissional":{"id":"p1","nome":"Rodrigo Figueiredo"}},'
          '{"id":"v1","vacina":"BCG","dataAplicacao":"2026-09-02","lote":"ABC123","dose":"Unica",'
          '"profissional":null}]',
          200,
        );
      });

      final vacinas = await _api(client).listar(_criancaId);

      expect(vacinas, hasLength(2));
      expect(vacinas[0].vacina, 'Hepatite B');
      expect(vacinas[0].dataAplicacao, DateTime(2026, 9, 28));
      expect(vacinas[0].lote, 'XYZ456');
      expect(vacinas[0].dose, '1a dose');
      expect(vacinas[0].profissionalNome, 'Rodrigo Figueiredo');
      // Dose registrada sem profissional.
      expect(vacinas[1].profissionalNome, isNull);
    });

    test('profissional sem nome gravado vira nome nulo', () async {
      final client = MockClient(
        (_) async => http.Response(
          '[{"id":"v1","vacina":"BCG","dataAplicacao":"2026-09-02","lote":"ABC123","dose":"Unica",'
          '"profissional":{"id":"p1","nome":null}}]',
          200,
        ),
      );

      final vacinas = await _api(client).listar(_criancaId);

      expect(vacinas.single.profissionalNome, isNull);
    });

    test('criança sem vacinas devolve lista vazia', () async {
      final client = MockClient((_) async => http.Response('[]', 200));

      expect(await _api(client).listar(_criancaId), isEmpty);
    });

    test('403 lança ApiException com AUTORIZACAO_EXPIRADA', () async {
      final client = MockClient(
        (_) async => http.Response(
          '{"errorCode":"AUTORIZACAO_EXPIRADA","message":"A sua autorizacao expirou."}',
          403,
        ),
      );

      expect(
        _api(client).listar(_criancaId),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having((e) => e.errorCode, 'errorCode', 'AUTORIZACAO_EXPIRADA'),
        ),
      );
    });

    test('401 lança ApiException com TOKEN_EXPIRADO', () async {
      final client = MockClient(
        (_) async => http.Response(
          '{"errorCode":"TOKEN_EXPIRADO","message":"Token expirado."}',
          401,
        ),
      );

      expect(
        _api(client).listar(_criancaId),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.errorCode, 'errorCode', 'TOKEN_EXPIRADO'),
        ),
      );
    });
  });

    group('VacinacaoApi.registrar (RF-103)', () {
    test('POST na rota da criança com token e corpo certos', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          'http://localhost:5050/api/v1/crianca/$_criancaId/vacinacao',
        );
        expect(request.headers['Authorization'], 'Bearer jwt-teste');
        expect(jsonDecode(request.body), {
          'vacina': 'BCG',
          'dataAplicacao': '2026-09-02',
          'lote': 'ABC123',
          'dose': 'Dose única',
        });
        return http.Response(
          '{"id":"v1","vacina":"BCG","dataAplicacao":"2026-09-02","lote":"ABC123",'
          '"dose":"Dose única","profissional":{"id":"p1","nome":"Marina Silva"}}',
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final vacinacao = await _api(client).registrar(
        _criancaId,
        vacina: 'BCG',
        dataAplicacao: DateTime(2026, 9, 2),
        lote: 'ABC123',
        dose: 'Dose única',
      );

      expect(vacinacao.id, 'v1');
      expect(vacinacao.vacina, 'BCG');
      expect(vacinacao.profissionalNome, 'Marina Silva');
    });

    test('403 lança ApiException ACESSO_NEGADO', () async {
      final client = MockClient(
        (_) async => http.Response(
          '{"errorCode":"ACESSO_NEGADO","message":"Sem acesso."}',
          403,
          headers: {'content-type': 'application/json'},
        ),
      );

      expect(
        _api(client).registrar(
          _criancaId,
          vacina: 'BCG',
          dataAplicacao: DateTime(2026, 9, 2),
          lote: 'ABC123',
          dose: 'Dose única',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having((e) => e.errorCode, 'errorCode', 'ACESSO_NEGADO'),
        ),
      );
    });

    test('404 lança ApiException CRIANCA_NAO_ENCONTRADA', () async {
      final client = MockClient(
        (_) async => http.Response(
          '{"errorCode":"CRIANCA_NAO_ENCONTRADA","message":"Não encontrada."}',
          404,
          headers: {'content-type': 'application/json'},
        ),
      );

      expect(
        _api(client).registrar(
          _criancaId,
          vacina: 'BCG',
          dataAplicacao: DateTime(2026, 9, 2),
          lote: 'ABC123',
          dose: 'Dose única',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 404)
              .having((e) => e.errorCode, 'errorCode', 'CRIANCA_NAO_ENCONTRADA'),
        ),
      );
    });
  });
}
