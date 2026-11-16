import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids/core/api/api_exception.dart';
import 'package:imunikids/core/api/home_api.dart';

const _url = 'http://localhost:5050';

http.Response _json(Object body, int status) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  group('HomeApi', () {
    test('GET na rota da home com o token e lê o nome do responsável', () async {
      final api = HomeApi(
        baseUrl: _url,
        token: 'jwt-teste',
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.toString(), '$_url/api/v1/responsavel/home');
          expect(request.headers['Authorization'], 'Bearer jwt-teste');
          return _json({
            'responsavel': {'id': 'r1', 'nome': 'Maria Souza Editada'},
            'notificacoesNaoLidas': 2,
            'criancas': <Object>[],
          }, 200);
        }),
      );

      final home = await api.obter();

      expect(home.responsavelId, 'r1');
      expect(home.nomeResponsavel, 'Maria Souza Editada');
      expect(home.primeiroNome, 'Maria');
      expect(home.notificacoesNaoLidas, 2);
    });

    test('nome com acento é decodificado em UTF-8', () async {
      final api = HomeApi(
        baseUrl: _url,
        token: 't',
        client: MockClient((_) async => _json({
          'responsavel': {'id': 'r1', 'nome': 'Ângela Conceição'},
          'notificacoesNaoLidas': 0,
        }, 200)),
      );

      expect((await api.obter()).nomeResponsavel, 'Ângela Conceição');
    });

    test('401 avisa a sessão expirada e lança ApiException', () async {
      var expirou = false;
      final api = HomeApi(
        baseUrl: _url,
        token: 'vencido',
        aoSessaoExpirada: () => expirou = true,
        client: MockClient((_) async => _json({'errorCode': 'TOKEN_EXPIRADO', 'message': 'Token expirado.'}, 401)),
      );

      await expectLater(
        api.obter(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401)),
      );
      expect(expirou, isTrue);
    });

    test('resposta que não é objeto JSON vira ApiException', () async {
      final api = HomeApi(
        baseUrl: _url,
        token: 't',
        client: MockClient((_) async => _json(<Object>[], 200)),
      );

      await expectLater(api.obter(), throwsA(isA<ApiException>()));
    });
  });
}
