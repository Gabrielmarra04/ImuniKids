import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids/core/api/api_exception.dart';
import 'package:imunikids/core/api/vacinacao_api.dart';

const _criancaId = '650000000000000000000001';
const _url = 'http://localhost:5050';

VacinacaoApi _api(MockClient client) =>
    VacinacaoApi(baseUrl: _url, token: 'jwt-teste', client: client);

void main() {
  group('VacinacaoApi.listar', () {
    test('GET na rota da criança com o token e desserializa as doses', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), '$_url/api/v1/crianca/$_criancaId/vacinacao');
        expect(request.headers['Authorization'], 'Bearer jwt-teste');
        return http.Response(
          '[{"id":"v2","vacina":"Hepatite B","dataAplicacao":"2026-09-28","lote":"XYZ456","dose":"1a dose",'
          '"profissional":{"id":"p1","nome":"Felipe Liquer"}},'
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
      expect(vacinas[0].profissionalNome, 'Felipe Liquer');
      expect(vacinas[1].profissionalNome, isNull);
    });

    test('criança sem vacinas devolve lista vazia', () async {
      final client = MockClient((_) async => http.Response('[]', 200));

      expect(await _api(client).listar(_criancaId), isEmpty);
    });

    test('resposta que não é lista vira "Resposta inesperada"', () async {
      final client = MockClient((_) async => http.Response('{"a":1}', 200));

      expect(
        _api(client).listar(_criancaId),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Resposta inesperada do servidor.',
          ),
        ),
      );
    });

    test('403 lança ApiException com o errorCode do servidor', () async {
      final client = MockClient(
        (_) async => http.Response(
          '{"errorCode":"ACESSO_NEGADO","message":"Sem acesso."}',
          403,
        ),
      );

      expect(
        _api(client).listar(_criancaId),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having((e) => e.errorCode, 'errorCode', 'ACESSO_NEGADO'),
        ),
      );
    });

    test('401 chama aoSessaoExpirada', () async {
      var avisou = false;
      final client = MockClient(
        (_) async => http.Response(
          '{"errorCode":"TOKEN_EXPIRADO","message":"Token expirado."}',
          401,
        ),
      );
      final api = VacinacaoApi(
        baseUrl: _url,
        token: 'jwt-teste',
        client: client,
        aoSessaoExpirada: () => avisou = true,
      );

      await expectLater(api.listar(_criancaId), throwsA(isA<ApiException>()));
      expect(avisou, isTrue);
    });
  });
}