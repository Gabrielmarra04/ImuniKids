import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids/core/api/marcos_desenvolvimento_api.dart';
import 'package:imunikids/core/api/api_exception.dart';

void main() {
  group('MarcosDesenvolvimentoApi', () {
    test('deve listar os marcos de desenvolvimento', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/crianca/123/marcos-desenvolvimento');

        return http.Response(
          jsonEncode([
            {
              'id': '1',
              'faixaEtaria': '0 a 6 meses',
              'dataAvaliacao': '2026-11-23T10:00:00',
              'marcos': [
                {'descricao': 'Sustenta a cabeça', 'atingido': true},
              ],
              'observacoes': 'Desenvolvimento adequado',
            },
          ]),
          200,
        );
      });

      final api = MarcosDesenvolvimentoApi(
        baseUrl: 'http://localhost',
        token: 'token-teste',
        client: client,
      );

      final resultado = await api.listar('123');

      expect(resultado.length, 1);
      expect(resultado.first.faixaEtaria, '0 a 6 meses');
      expect(resultado.first.marcos.length, 1);
      expect(resultado.first.marcos.first.descricao, 'Sustenta a cabeça');
      expect(resultado.first.marcos.first.atingido, true);
      expect(resultado.first.observacoes, 'Desenvolvimento adequado');

      api.close();
    });

    test('deve retornar lista vazia quando não houver avaliações', () async {
      final client = MockClient((request) async {
        return http.Response(jsonEncode([]), 200);
      });

      final api = MarcosDesenvolvimentoApi(
        baseUrl: 'http://localhost',
        token: 'token-teste',
        client: client,
      );

      final resultado = await api.listar('123');

      expect(resultado, isEmpty);

      api.close();
    });

    test('deve lançar ApiException quando a resposta for inválida', () async {
      final client = MockClient((request) async {
        return http.Response(jsonEncode({'erro': 'resposta inválida'}), 200);
      });

      final api = MarcosDesenvolvimentoApi(
        baseUrl: 'http://localhost',
        token: 'token-teste',
        client: client,
      );

      expect(() => api.listar('123'), throwsA(isA<ApiException>()));

      api.close();
    });
  });
}
