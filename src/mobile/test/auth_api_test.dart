import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids/core/api/api_exception.dart';
import 'package:imunikids/core/api/auth_api.dart';

void main() {
  group('AuthApi.cadastro', () {
    test('HTTP 201 desserializa o contrato de CadastroResponsavelResponse', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          'http://localhost:5050/api/v1/auth/responsavel/cadastro',
        );
        expect(
          request.body,
          '{"nomeCompleto":"Ana Souza","cpf":"12345678901","parentesco":"Mãe",'
          '"email":"a@b.com","telefone":"61999998888","senha":"123456"}',
        );
        return http.Response(
          '{"id":"abc","nomeCompleto":"Ana Souza","cpf":"12345678901",'
          '"parentesco":"Mãe","email":"a@b.com","telefone":"61999998888",'
          '"criadoEm":"2026-11-15T10:00:00.000Z"}',
          201,
        );
      });

      final cadastro =
          await AuthApi(
            baseUrl: 'http://localhost:5050',
            client: client,
          ).cadastro(
            nomeCompleto: 'Ana Souza',
            cpf: '12345678901',
            parentesco: 'Mãe',
            email: 'a@b.com',
            telefone: '61999998888',
            senha: '123456',
          );

      expect(cadastro.id, 'abc');
      expect(cadastro.nomeCompleto, 'Ana Souza');
      expect(cadastro.email, 'a@b.com');
      expect(cadastro.criadoEm.year, 2026);
    });

    test(
      'HTTP 409 lança ApiException com o código e a mensagem do backend',
      () async {
        final client = MockClient(
          (request) async => http.Response(
            '{"errorCode":"EMAIL_JA_CADASTRADO","message":"Ja existe uma conta cadastrada com este e-mail. Utilize o login."}',
            409,
          ),
        );

        await expectLater(
          AuthApi(baseUrl: 'http://localhost:5050', client: client).cadastro(
            nomeCompleto: 'Ana Souza',
            cpf: '12345678901',
            parentesco: 'Mãe',
            email: 'a@b.com',
            telefone: '61999998888',
            senha: '123456',
          ),
          throwsA(
            isA<ApiException>()
                .having((e) => e.statusCode, 'statusCode', 409)
                .having((e) => e.errorCode, 'errorCode', 'EMAIL_JA_CADASTRADO')
                .having(
                  (e) => e.message,
                  'message',
                  'Ja existe uma conta cadastrada com este e-mail. Utilize o login.',
                ),
          ),
        );
      },
    );

    test('HTTP 400 sem corpo usa a mensagem padrão', () async {
      final client = MockClient((request) async => http.Response('', 400));

      await expectLater(
        AuthApi(baseUrl: 'http://localhost:5050', client: client).cadastro(
          nomeCompleto: '',
          cpf: '',
          parentesco: '',
          email: '',
          telefone: '',
          senha: '',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having(
                (e) => e.message,
                'message',
                'Dados inválidos. Revise os campos e tente novamente.',
              ),
        ),
      );
    });
  });

  group('AuthApi.login', () {
    test('HTTP 200 desserializa o contrato de LoginResponse', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          'http://localhost:5050/api/v1/auth/responsavel/login',
        );
        expect(request.body, '{"email":"a@b.com","senha":"123456"}');
        return http.Response(
          '{"token":"jwt","tipoUsuario":"Responsavel","expiraEm":"2026-10-21T18:30:00.000Z"}',
          200,
        );
      });

      final response = await AuthApi(
        baseUrl: 'http://localhost:5050',
        client: client,
      ).login(email: 'a@b.com', senha: '123456');

      expect(response.token, 'jwt');
      expect(response.tipoUsuario, 'Responsavel');
      expect(response.expiraEm.year, 2026);
    });

    test('HTTP 401 lança ApiException com o código do backend', () async {
      final client = MockClient(
        (request) async => http.Response(
          '{"errorCode":"CREDENCIAIS_INVALIDAS","message":"E-mail ou senha incorretos."}',
          401,
        ),
      );

      await expectLater(
        AuthApi(
          baseUrl: 'http://localhost:5050',
          client: client,
        ).login(email: 'a@b.com', senha: 'errada'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.errorCode, 'errorCode', 'CREDENCIAIS_INVALIDAS')
              .having(
                (e) => e.message,
                'message',
                'E-mail ou senha incorretos.',
              ),
        ),
      );
    });

    test('HTTP 400 lança ApiException com fallback de mensagem', () async {
      final client = MockClient((request) async => http.Response('', 400));

      await expectLater(
        AuthApi(
          baseUrl: 'http://localhost:5050',
          client: client,
        ).login(email: '', senha: ''),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having(
                (e) => e.message,
                'message',
                'Informe o e-mail e a senha.',
              ),
        ),
      );
    });
  });
}
