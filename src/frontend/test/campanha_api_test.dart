import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids_web/core/api/api_exception.dart';
import 'package:imunikids_web/features/campanha/campanha_api.dart';


CampanhaApi _api(MockClient client) =>
    CampanhaApi(token: 'jwt-teste', client: client);

// Data fixa (local) usada no envio; o app converte para UTC antes de mandar.
final _dataEnvio = DateTime(2026, 11, 20, 9, 0);

const _respostaOk =
    '{"id":"650000000000000000000001","campanhaVacina":"Multivacinacao - Sarampo",'
    '"faixaEtariaAlvo":"0-2","dataEnvio":"2026-11-20T12:00:00Z","canal":2,'
    '"mensagem":"A caderneta do seu filho indica dose pendente.","status":"Enviado",'
    '"unidadeSaudeNome":"UBS Central","responsaveisNotificadosCount":7}';

void main() {
  group('CampanhaApi', () {
    test('enviarAlerta faz POST com o token e o payload correto', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          'http://localhost:5050/api/v1/campanha/alerta',
        );
        expect(request.headers['Authorization'], 'Bearer jwt-teste');
        expect(request.headers['Content-Type'], contains('application/json'));

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['campanhaVacina'], 'Multivacinacao - Sarampo');
        expect(body['faixaEtariaAlvo'], '0-2');
        expect(body['canal'], 2); // canal enviado como int
        expect(body['mensagem'], 'A caderneta do seu filho indica dose pendente.');
        // dataEnvio é enviada em UTC no formato ISO-8601.
        expect(body['dataEnvio'], _dataEnvio.toUtc().toIso8601String());

        return http.Response(_respostaOk, 201);
      });

      final resposta = await _api(client).enviarAlerta(
        campanhaVacina: 'Multivacinacao - Sarampo',
        faixaEtariaAlvo: '0-2',
        dataEnvio: _dataEnvio,
        canal: 2,
        mensagem: 'A caderneta do seu filho indica dose pendente.',
      );

      expect(resposta.id, '650000000000000000000001');
      expect(resposta.campanhaVacina, 'Multivacinacao - Sarampo');
      expect(resposta.faixaEtariaAlvo, '0-2');
      expect(resposta.dataEnvio, DateTime.utc(2026, 11, 20, 12));
      expect(resposta.canal, 2);
      expect(resposta.status, 'Enviado');
      expect(resposta.unidadeSaudeNome, 'UBS Central');
      expect(resposta.responsaveisNotificadosCount, 7);
    });

    test('enviarAlerta no canal E-mail devolve zero responsaveis notificados',
        () async {
      final client = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['canal'], 1); // 1 = Email
        return http.Response(
          '{"id":"650000000000000000000009","campanhaVacina":"Gripe",'
          '"faixaEtariaAlvo":"","dataEnvio":"2026-11-20T12:00:00Z","canal":1,'
          '"mensagem":"Campanha de gripe disponivel.","status":"Enviado",'
          '"unidadeSaudeNome":"UBS Central","responsaveisNotificadosCount":0}',
          201,
        );
      });

      final resposta = await _api(client).enviarAlerta(
        campanhaVacina: 'Gripe',
        faixaEtariaAlvo: '',
        dataEnvio: _dataEnvio,
        canal: 1,
        mensagem: 'Campanha de gripe disponivel.',
      );

      expect(resposta.canal, 1);
      expect(resposta.responsaveisNotificadosCount, 0);
    });

    test('enviarAlerta 400 lanca ApiException de validacao', () async {
      final client = MockClient((request) async => http.Response(
            '{"errorCode":"DADOS_INVALIDOS","message":"Mensagem deve ter entre 10 e 1000 caracteres."}',
            400,
          ));

      await expectLater(
        _api(client).enviarAlerta(
          campanhaVacina: 'Ab',
          faixaEtariaAlvo: '',
          dataEnvio: _dataEnvio,
          canal: 0,
          mensagem: 'curta',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => e.errorCode, 'errorCode', 'DADOS_INVALIDOS'),
        ),
      );
    });

    test('enviarAlerta 401 lanca ApiException sem autorizacao', () async {
      final client = MockClient((request) async => http.Response(
            '{"errorCode":"TOKEN_EXPIRADO","message":"O token expirou."}',
            401,
          ));

      await expectLater(
        _api(client).enviarAlerta(
          campanhaVacina: 'Multivacinacao',
          faixaEtariaAlvo: '',
          dataEnvio: _dataEnvio,
          canal: 0,
          mensagem: 'Mensagem valida com mais de dez caracteres.',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.errorCode, 'errorCode', 'TOKEN_EXPIRADO'),
        ),
      );
    });

    test('enviarAlerta 403 (role incorreta) lanca ApiException', () async {
      final client = MockClient((request) async => http.Response('', 403));

      await expectLater(
        _api(client).enviarAlerta(
          campanhaVacina: 'Multivacinacao',
          faixaEtariaAlvo: '',
          dataEnvio: _dataEnvio,
          canal: 0,
          mensagem: 'Mensagem valida com mais de dez caracteres.',
        ),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 403)),
      );
    });
  });
}
