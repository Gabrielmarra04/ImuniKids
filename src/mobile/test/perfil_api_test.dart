import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids/core/api/api_exception.dart';
import 'package:imunikids/core/api/perfil_api.dart';
import 'package:imunikids/core/models/perfil_models.dart';

const _base = 'http://localhost:5149';

const _perfilJson =
    '{"id":"650000000000000000000001","nomeCompleto":"Maria Silva","cpf":"22334455628",'
    '"parentesco":"Mãe","email":"responsavel@imunikids.com","telefone":"11987654321",'
    '"criadoEm":"2026-11-01T10:00:00Z"}';

http.Response _json(String body, int status) =>
    http.Response.bytes(utf8.encode(body), status, headers: {'content-type': 'application/json; charset=utf-8'});

void main() {
  group('PerfilApi.obter (RF-117)', () {
    test('GET com Bearer token desserializa o perfil', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), '$_base/api/v1/responsavel/perfil');
        expect(request.headers['Authorization'], 'Bearer jwt-teste');
        return _json(_perfilJson, 200);
      });

      final perfil = await PerfilApi(baseUrl: _base, client: client).obter(token: 'jwt-teste');

      expect(perfil.nomeCompleto, 'Maria Silva');
      expect(perfil.email, 'responsavel@imunikids.com');
      expect(perfil.parentesco, 'Mãe');
      expect(perfil.cpfFormatado, '223.344.556-28');
      expect(perfil.telefoneFormatado, '(11) 98765-4321');
    });

    test('HTTP 401 lança ApiException de sessão expirada', () async {
      final client = MockClient((_) async =>
          _json('{"errorCode":"TOKEN_EXPIRADO","message":"O token expirou."}', 401));

      await expectLater(
        PerfilApi(baseUrl: _base, client: client).obter(token: 'velho'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.errorCode, 'errorCode', 'TOKEN_EXPIRADO')
              .having((e) => e.message, 'message', 'Sua sessão expirou. Faça login novamente.'),
        ),
      );
    });

    test('HTTP 404 sem corpo lança ApiException com mensagem amigável', () async {
      final client = MockClient((_) async => http.Response('', 404));

      await expectLater(
        PerfilApi(baseUrl: _base, client: client).obter(token: 't'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 404)
              .having((e) => e.message, 'message', 'Conta de responsável não encontrada.'),
        ),
      );
    });
  });

  group('PerfilApi.atualizar (RF-117)', () {
    test('PUT envia somente nome, e-mail e telefone e devolve o perfil salvo', () async {
      final client = MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.toString(), '$_base/api/v1/responsavel/perfil');
        expect(request.headers['Authorization'], 'Bearer jwt-teste');
        expect(jsonDecode(request.body), {
          'nomeCompleto': 'Maria Souza',
          'email': 'maria@email.com',
          'telefone': '31988887777',
        });
        return _json(
          _perfilJson
              .replaceFirst('Maria Silva', 'Maria Souza')
              .replaceFirst('responsavel@imunikids.com', 'maria@email.com')
              .replaceFirst('11987654321', '31988887777'),
          200,
        );
      });

      final perfil = await PerfilApi(baseUrl: _base, client: client).atualizar(
        token: 'jwt-teste',
        nomeCompleto: 'Maria Souza',
        email: 'maria@email.com',
        telefone: '31988887777',
      );

      expect(perfil.nomeCompleto, 'Maria Souza');
      expect(perfil.email, 'maria@email.com');
      expect(perfil.telefoneFormatado, '(31) 98888-7777');
    });

    test('HTTP 409 lança EMAIL_JA_CADASTRADO', () async {
      final client = MockClient((_) async =>
          _json('{"errorCode":"EMAIL_JA_CADASTRADO","message":"Ja existe outra conta."}', 409));

      await expectLater(
        PerfilApi(baseUrl: _base, client: client).atualizar(token: 't', nomeCompleto: 'Maria', email: 'x@y.com', telefone: '11987654321'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 409)
              .having((e) => e.errorCode, 'errorCode', 'EMAIL_JA_CADASTRADO')
              .having((e) => e.message, 'message', 'Este e-mail já está em uso por outra conta.'),
        ),
      );
    });

    test('HTTP 400 lança DADOS_INVALIDOS', () async {
      final client = MockClient((_) async =>
          _json('{"errorCode":"DADOS_INVALIDOS","message":"Informe o nome."}', 400));

      await expectLater(
        PerfilApi(baseUrl: _base, client: client).atualizar(token: 't', nomeCompleto: 'Al', email: 'x', telefone: '1'),
        throwsA(isA<ApiException>().having((e) => e.errorCode, 'errorCode', 'DADOS_INVALIDOS')),
      );
    });
  });

  group('PerfilResponsavel', () {
    test('formatação tolera valores fora do padrão', () {
      const perfil = PerfilResponsavel(
        id: '1',
        nomeCompleto: 'Ana',
        cpf: '123',
        parentesco: 'Mãe',
        email: 'a@b.com',
        telefone: '3133334444',
      );

      expect(perfil.cpfFormatado, '123');
      expect(perfil.telefoneFormatado, '(31) 3333-4444');
    });
  });

  group('PerfilApi.alterarSenha', () {
    test('PUT /perfil/senha com Bearer token; HTTP 204 conclui', () async {
      final client = MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.toString(), '$_base/api/v1/responsavel/perfil/senha');
        expect(request.headers['Authorization'], 'Bearer jwt-teste');
        expect(jsonDecode(request.body), {'senhaAtual': 'antiga1', 'novaSenha': 'nova123'});
        return http.Response('', 204);
      });

      await expectLater(
        PerfilApi(baseUrl: _base, client: client)
            .alterarSenha(token: 'jwt-teste', senhaAtual: 'antiga1', novaSenha: 'nova123'),
        completes,
      );
    });

    test('HTTP 400 SENHA_ATUAL_INCORRETA lança mensagem específica', () async {
      final client = MockClient((_) async =>
          _json('{"errorCode":"SENHA_ATUAL_INCORRETA","message":"A senha atual esta incorreta."}', 400));

      await expectLater(
        PerfilApi(baseUrl: _base, client: client)
            .alterarSenha(token: 'jwt-teste', senhaAtual: 'errada', novaSenha: 'nova123'),
        throwsA(isA<ApiException>()
            .having((e) => e.errorCode, 'errorCode', 'SENHA_ATUAL_INCORRETA')
            .having((e) => e.message, 'message', 'A senha atual está incorreta.')),
      );
    });

    test('HTTP 401 lança ApiException de sessão expirada', () async {
      final client = MockClient((_) async => _json('{"errorCode":"TOKEN_EXPIRADO"}', 401));

      await expectLater(
        PerfilApi(baseUrl: _base, client: client)
            .alterarSenha(token: 'velho', senhaAtual: 'antiga1', novaSenha: 'nova123'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401)),
      );
    });
  });
}
