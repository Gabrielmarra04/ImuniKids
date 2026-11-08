import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids_web/features/anexos/anexos_api.dart';

void main() {
  group('AnexosApi', () {
    test('deve listar os anexos da criança', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/crianca/123/anexos');
        expect(request.headers['Authorization'], 'Bearer token-teste');

        return http.Response(
          jsonEncode([
            {
              'id': '1',
              'nomeArquivo': 'carteirinha.pdf',
              'descricaoAnexo': 'Carteirinha de vacinação',
              'arquivoGridFsId': 'grid1',
              'tipoConteudo': 'application/pdf',
              'tamanhoBytes': 2048,
              'enviadoPor': 'Profissional',
              'dataUpload': '2026-11-08T10:00:00',
            },
          ]),
          200,
        );
      });

      final api = AnexosApi(token: 'token-teste', client: client);

      final anexos = await api.listar('123');

      expect(anexos.length, 1);
      expect(anexos.first.nomeArquivo, 'carteirinha.pdf');
      expect(anexos.first.ehPdf, true);

      api.close();
    });

    test('deve baixar um anexo da criança', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/crianca/123/anexos/456/download');

        return http.Response.bytes(Uint8List.fromList([1, 2, 3, 4]), 200);
      });

      final api = AnexosApi(token: 'token-teste', client: client);

      final arquivo = await api.baixar(criancaId: '123', anexoId: '456');

      expect(arquivo, [1, 2, 3, 4]);

      api.close();
    });

    test('deve excluir um anexo da criança', () async {
      final client = MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(request.url.path, '/api/v1/crianca/123/anexos/456');

        return http.Response('', 204);
      });

      final api = AnexosApi(token: 'token-teste', client: client);

      await expectLater(
        api.excluir(criancaId: '123', anexoId: '456'),
        completes,
      );

      api.close();
    });
  });
}
