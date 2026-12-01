import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids/core/api/api_exception.dart';
import 'package:imunikids/core/api/recuperar_senha_api.dart';

const _base = 'http://localhost:5000';

http.Response _erro(String errorCode, int status) => http.Response(
  jsonEncode({'errorCode': errorCode, 'message': 'mensagem do backend'}),
  status,
);

void main() {
  group('RecuperarSenhaApi.solicitarCodigo', () {
    test('POST com o e-mail e HTTP 202 conclui sem erro', () async {
      late http.Request request;
      final client = MockClient((req) async {
        request = req;
        return http.Response('', 202);
      });
      final api = RecuperarSenhaApi(baseUrl: _base, client: client);

      await expectLater(
        api.solicitarCodigo(email: 'teste@email.com'),
        completes,
      );

      expect(request.method, 'POST');
      expect(
        request.url.path,
        '/api/v1/auth/responsavel/recuperar-senha/solicitar',
      );
      expect(request.headers['content-type'], startsWith('application/json'));
      expect(jsonDecode(request.body), {'email': 'teste@email.com'});
      api.close();
    });

    test('HTTP 400 lança ApiException de e-mail inválido', () async {
      final api = RecuperarSenhaApi(
        baseUrl: _base,
        client: MockClient((_) async => _erro('DADOS_INVALIDOS', 400)),
      );

      await expectLater(
        api.solicitarCodigo(email: 'invalido'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => e.errorCode, 'errorCode', 'DADOS_INVALIDOS')
              .having((e) => e.message, 'message', 'Informe um e-mail válido.'),
        ),
      );
    });

    test('HTTP 429 lança ApiException de limite de tentativas', () async {
      final api = RecuperarSenhaApi(
        baseUrl: _base,
        client: MockClient(
          (_) async => _erro('LIMITE_DE_TENTATIVAS_EXCEDIDO', 429),
        ),
      );

      await expectLater(
        api.solicitarCodigo(email: 'teste@email.com'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 429)
              .having(
                (e) => e.message,
                'message',
                contains('Aguarde um minuto'),
              ),
        ),
      );
    });
  });

  group('RecuperarSenhaApi.confirmar', () {
    test('POST com e-mail, código e nova senha; HTTP 204 conclui', () async {
      late http.Request request;
      final client = MockClient((req) async {
        request = req;
        return http.Response('', 204);
      });
      final api = RecuperarSenhaApi(baseUrl: _base, client: client);

      await expectLater(
        api.confirmar(
          email: 'teste@email.com',
          codigo: '123456',
          novaSenha: 'NovaSenha123',
        ),
        completes,
      );

      expect(
        request.url.path,
        '/api/v1/auth/responsavel/recuperar-senha/confirmar',
      );
      expect(jsonDecode(request.body), {
        'email': 'teste@email.com',
        'codigo': '123456',
        'novaSenha': 'NovaSenha123',
      });
    });

    test(
      'HTTP 400 CODIGO_INVALIDO lança mensagem de código inválido',
      () async {
        final api = RecuperarSenhaApi(
          baseUrl: _base,
          client: MockClient((_) async => _erro('CODIGO_INVALIDO', 400)),
        );

        await expectLater(
          api.confirmar(
            email: 'teste@email.com',
            codigo: '000000',
            novaSenha: 'NovaSenha123',
          ),
          throwsA(
            isA<ApiException>()
                .having((e) => e.errorCode, 'errorCode', 'CODIGO_INVALIDO')
                .having(
                  (e) => e.message,
                  'message',
                  contains('Código inválido'),
                ),
          ),
        );
      },
    );

    test('status inesperado vira ApiException genérica', () async {
      final api = RecuperarSenhaApi(
        baseUrl: _base,
        client: MockClient((_) async => http.Response('Erro interno', 500)),
      );

      await expectLater(
        api.confirmar(
          email: 'teste@email.com',
          codigo: '123456',
          novaSenha: 'NovaSenha123',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 500)
              .having(
                (e) => e.message,
                'message',
                'Erro inesperado do servidor (HTTP 500).',
              ),
        ),
      );
    });
  });
}
