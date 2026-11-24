import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids/core/api/api_exception.dart';
import 'package:imunikids/core/api/recuperar_senha_api.dart';

void main() {
  group('RecuperarSenhaApi', () {
    test('deve recuperar senha com sucesso (HTTP 204)', () async {
      late http.Request request;

      final client = MockClient((req) async {
        request = req;

        return http.Response('', 204);
      });

      final api = RecuperarSenhaApi(
        baseUrl: 'http://localhost:5000',
        client: client,
      );

      await expectLater(
        api.recuperarSenha(email: 'teste@email.com', novaSenha: 'NovaSenha123'),
        completes,
      );

      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/auth/responsavel/recuperar-senha');

      expect(request.headers['content-type'], 'application/json');

      final body = jsonDecode(request.body);

      expect(body['email'], 'teste@email.com');
      expect(body['novaSenha'], 'NovaSenha123');

      api.close();
    });

    test(
      'deve lançar ApiException quando os dados forem inválidos (400)',
      () async {
        final client = MockClient((req) async {
          return http.Response(
            jsonEncode({
              'errorCode': 'DADOS_INVALIDOS',
              'message': 'Dados inválidos.',
            }),
            400,
          );
        });

        final api = RecuperarSenhaApi(
          baseUrl: 'http://localhost:5000',
          client: client,
        );

        await expectLater(
          api.recuperarSenha(email: 'email-invalido', novaSenha: '123'),
          throwsA(
            isA<ApiException>()
                .having((e) => e.statusCode, 'statusCode', 400)
                .having((e) => e.errorCode, 'errorCode', 'DADOS_INVALIDOS')
                .having((e) => e.message, 'message', 'Dados inválidos.'),
          ),
        );

        api.close();
      },
    );

    test(
      'deve lançar ApiException quando o e-mail não for encontrado (404)',
      () async {
        final client = MockClient((req) async {
          return http.Response(
            jsonEncode({
              'errorCode': 'CONTA_NAO_ENCONTRADA',
              'message': 'Conta não encontrada.',
            }),
            404,
          );
        });

        final api = RecuperarSenhaApi(
          baseUrl: 'http://localhost:5000',
          client: client,
        );

        await expectLater(
          api.recuperarSenha(
            email: 'naoexiste@email.com',
            novaSenha: 'NovaSenha123',
          ),
          throwsA(
            isA<ApiException>()
                .having((e) => e.statusCode, 'statusCode', 404)
                .having((e) => e.errorCode, 'errorCode', 'CONTA_NAO_ENCONTRADA')
                .having((e) => e.message, 'message', 'Conta não encontrada.'),
          ),
        );

        api.close();
      },
    );

    test('deve tratar status HTTP inesperado', () async {
      final client = MockClient((req) async {
        return http.Response('Erro interno', 500);
      });

      final api = RecuperarSenhaApi(
        baseUrl: 'http://localhost:5000',
        client: client,
      );

      await expectLater(
        api.recuperarSenha(email: 'teste@email.com', novaSenha: 'NovaSenha123'),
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

      api.close();
    });
  });
}
