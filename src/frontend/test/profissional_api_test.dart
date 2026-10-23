import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids_web/core/api/api_exception.dart';
import 'package:imunikids_web/core/api/profissional_api.dart';

void main() {
  group('ProfissionalApi', () {
    test('consulta-cns 200 desserializa nome e vínculos', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), 'http://localhost:5050/api/v1/auth/profissional/consulta-cns');
        expect(request.body, '{"cns":"700406463990141"}');
        return http.Response(
          '{"nome":"VINICIUS","cns":"700406463990141","consultadoEm":"2026-10-23T12:00:00Z",'
          '"vinculos":[{"cnes":"4153391","estabelecimento":"SMART MED","municipio":"RIBEIRAO PRETO",'
          '"uf":"SP","papel":"medico","ativo":true}]}',
          200,
        );
      });

      final response = await ProfissionalApi(client: client).consultarCns('700406463990141');

      expect(response.nome, 'VINICIUS');
      expect(response.vinculos, hasLength(1));
      expect(response.vinculos.single.cnes, '4153391');
      expect(response.vinculos.single.ativo, isTrue);
    });

    test('consulta-cns 400 lança ApiException com CNS_INVALIDO', () async {
      final client = MockClient((request) async =>
          http.Response('{"errorCode":"CNS_INVALIDO","message":"O CNS deve conter 15 digitos."}', 400));

      await expectLater(
        ProfissionalApi(client: client).consultarCns('111111111111111'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => e.errorCode, 'errorCode', 'CNS_INVALIDO'),
        ),
      );
    });

    test('login 401 lança ApiException com CREDENCIAIS_INVALIDAS', () async {
      final client = MockClient((request) async =>
          http.Response('{"errorCode":"CREDENCIAIS_INVALIDAS","message":"CNS ou senha incorretos."}', 401));

      await expectLater(
        ProfissionalApi(client: client).login(
          cns: '700406463990141',
          cnes: '4153391',
          senha: 'errada',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.errorCode, 'errorCode', 'CREDENCIAIS_INVALIDAS'),
        ),
      );
    });
  });
}
