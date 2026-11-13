import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids/core/api/api_client.dart';
import 'package:imunikids/core/api/api_exception.dart';

const _url = 'http://localhost:5050';

void main() {
  group('ApiClient', () {
    test('coloca o token no cabeçalho Authorization', () async {
      final client = MockClient((request) async {
        expect(request.url.toString(), '$_url/teste');
        expect(request.headers['Authorization'], 'Bearer abc123');
        return http.Response('{"ok":true}', 200);
      });

      final api = ApiClient(baseUrl: _url, token: 'abc123', client: client);
      final resposta = await api.get('/teste') as Map<String, dynamic>;

      expect(resposta['ok'], isTrue);
    });

    test('sem token, não envia Authorization', () async {
      final client = MockClient((request) async {
        expect(request.headers.containsKey('Authorization'), isFalse);
        return http.Response('{"ok":true}', 200);
      });

      await ApiClient(baseUrl: _url, client: client).get('/teste');
    });

    test('POST envia o corpo em JSON', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.headers['Content-Type'], contains('application/json'));
        expect(request.body, '{"vacina":"BCG"}');
        return http.Response('{"id":"1"}', 201);
      });

      await ApiClient(baseUrl: _url, client: client).post('/teste', {'vacina': 'BCG'});
    });

    test('204 devolve nulo sem erro', () async {
      final client = MockClient((request) async => http.Response('', 204));

      final resposta = await ApiClient(baseUrl: _url, client: client).delete('/teste');

      expect(resposta, isNull);
    });

    test('401 com token chama aoSessaoExpirada e lança ApiException', () async {
      var avisou = false;
      final client = MockClient(
        (request) async => http.Response(
          '{"errorCode":"TOKEN_INVALIDO","message":"Sessão vencida."}',
          401,
        ),
      );

      final api = ApiClient(
        baseUrl: _url,
        token: 'vencido',
        client: client,
        aoSessaoExpirada: () => avisou = true,
      );

      await expectLater(
        api.get('/teste'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401)),
      );
      expect(avisou, isTrue);
    });

    test('401 sem token não chama aoSessaoExpirada', () async {
      var avisou = false;
      final client = MockClient(
        (request) async => http.Response(
          '{"errorCode":"CREDENCIAIS_INVALIDAS","message":"E-mail ou senha incorretos."}',
          401,
        ),
      );

      final api = ApiClient(
        baseUrl: _url,
        client: client,
        aoSessaoExpirada: () => avisou = true,
      );

      await expectLater(api.post('/login'), throwsA(isA<ApiException>()));
      expect(avisou, isFalse);
    });

    test('403 vira ApiException com errorCode e mensagem do servidor', () async {
      final client = MockClient(
        (request) async => http.Response(
          '{"errorCode":"ACESSO_NEGADO","message":"Sem permissão."}',
          403,
        ),
      );

      await expectLater(
        ApiClient(baseUrl: _url, token: 'abc', client: client).get('/teste'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having((e) => e.errorCode, 'errorCode', 'ACESSO_NEGADO')
              .having((e) => e.message, 'message', 'Sem permissão.'),
        ),
      );
    });

    test('200 que não é JSON vira "Resposta inesperada do servidor."', () async {
      final client = MockClient(
        (request) async => http.Response('<html>pagina</html>', 200),
      );

      await expectLater(
        ApiClient(baseUrl: _url, client: client).get('/teste'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Resposta inesperada do servidor.',
          ),
        ),
      );
    });
  });
}