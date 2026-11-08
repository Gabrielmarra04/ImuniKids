import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids_web/core/api/api_exception.dart';
import 'package:imunikids_web/features/marcos_desenvolvimento/marcos_desenvolvimento_api.dart';
import 'package:imunikids_web/features/marcos_desenvolvimento/marcos_desenvolvimento_models.dart';

void main() {
  const criancaId = 'crianca-123';
  const marcoId = 'marco-456';
  const token = 'token-teste';
  const baseUrl = 'https://api-teste.com';

  final avaliacaoJson = {
    'id': marcoId,
    'faixaEtaria': '0 a 6 meses',
    'dataAvaliacao': '2026-11-08',
    'marcos': [
      {'descricao': 'Sustenta a cabeça', 'atingido': true},
    ],
    'observacoes': 'Avaliação de rotina.',
    'profissionalId': 'profissional-789',
  };

  group('MarcosDesenvolvimentoApi', () {
    test('deve listar avaliações e enviar token de autorização', () async {
      late http.Request requisicao;

      final client = MockClient((request) async {
        requisicao = request;

        return http.Response(
          jsonEncode([avaliacaoJson]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = MarcosDesenvolvimentoApi(
        token: token,
        client: client,
        baseUrl: baseUrl,
      );

      final resultado = await api.listar(criancaId);

      expect(requisicao.method, 'GET');
      expect(
        requisicao.url.toString(),
        '$baseUrl/api/v1/crianca/$criancaId/marcos-desenvolvimento',
      );
      expect(requisicao.headers['Authorization'], 'Bearer $token');

      expect(resultado.length, 1);
      expect(resultado.first.id, marcoId);
      expect(resultado.first.faixaEtaria, '0 a 6 meses');

      api.close();
    });

    test(
      'deve registrar uma avaliação e enviar os dados corretamente',
      () async {
        late http.Request requisicao;

        final client = MockClient((request) async {
          requisicao = request;

          return http.Response(
            jsonEncode(avaliacaoJson),
            201,
            headers: {'content-type': 'application/json'},
          );
        });

        final api = MarcosDesenvolvimentoApi(
          token: token,
          client: client,
          baseUrl: baseUrl,
        );

        final resultado = await api.registrar(
          criancaId: criancaId,
          faixaEtaria: '0 a 6 meses',
          dataAvaliacao: DateTime(2026, 11, 8),
          marcos: const [
            MarcoAvaliadoModel(descricao: 'Sustenta a cabeça', atingido: true),
          ],
          observacoes: 'Avaliação de rotina.',
        );

        final body = jsonDecode(requisicao.body) as Map<String, dynamic>;

        expect(requisicao.method, 'POST');
        expect(
          requisicao.url.toString(),
          '$baseUrl/api/v1/crianca/$criancaId/marcos-desenvolvimento',
        );
        expect(requisicao.headers['Authorization'], 'Bearer $token');
        expect(requisicao.headers['Content-Type'], 'application/json');

        expect(body['faixaEtaria'], '0 a 6 meses');
        expect(body['dataAvaliacao'], '2026-11-08');
        expect(body['observacoes'], 'Avaliação de rotina.');
        expect(body['marcos'][0]['descricao'], 'Sustenta a cabeça');
        expect(body['marcos'][0]['atingido'], true);

        expect(resultado.id, marcoId);

        api.close();
      },
    );

    test('deve atualizar uma avaliação existente', () async {
      late http.Request requisicao;

      final client = MockClient((request) async {
        requisicao = request;

        return http.Response(
          jsonEncode(avaliacaoJson),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = MarcosDesenvolvimentoApi(
        token: token,
        client: client,
        baseUrl: baseUrl,
      );

      final resultado = await api.atualizar(
        criancaId: criancaId,
        marcoId: marcoId,
        faixaEtaria: '6 a 12 meses',
        dataAvaliacao: DateTime(2026, 11, 8),
        marcos: const [
          MarcoAvaliadoModel(descricao: 'Engatinha', atingido: true),
        ],
        observacoes: 'Dados atualizados.',
      );

      final body = jsonDecode(requisicao.body) as Map<String, dynamic>;

      expect(requisicao.method, 'PATCH');
      expect(
        requisicao.url.toString(),
        '$baseUrl/api/v1/crianca/$criancaId/marcos-desenvolvimento/$marcoId',
      );
      expect(requisicao.headers['Authorization'], 'Bearer $token');

      expect(body['faixaEtaria'], '6 a 12 meses');
      expect(body['dataAvaliacao'], '2026-11-08');
      expect(body['observacoes'], 'Dados atualizados.');
      expect(body['marcos'][0]['descricao'], 'Engatinha');

      expect(resultado.id, marcoId);

      api.close();
    });

    test('deve excluir uma avaliação', () async {
      late http.Request requisicao;

      final client = MockClient((request) async {
        requisicao = request;

        return http.Response('', 204);
      });

      final api = MarcosDesenvolvimentoApi(
        token: token,
        client: client,
        baseUrl: baseUrl,
      );

      await api.excluir(criancaId: criancaId, marcoId: marcoId);

      expect(requisicao.method, 'DELETE');
      expect(
        requisicao.url.toString(),
        '$baseUrl/api/v1/crianca/$criancaId/marcos-desenvolvimento/$marcoId',
      );
      expect(requisicao.headers['Authorization'], 'Bearer $token');

      api.close();
    });

    test(
      'deve lançar ApiException quando o servidor retorna erro HTTP',
      () async {
        final client = MockClient((request) async {
          return http.Response(
            jsonEncode({
              'message': 'Acesso não autorizado.',
              'errorCode': 'UNAUTHORIZED',
            }),
            403,
            headers: {'content-type': 'application/json'},
          );
        });

        final api = MarcosDesenvolvimentoApi(
          token: token,
          client: client,
          baseUrl: baseUrl,
        );

        expect(() => api.listar(criancaId), throwsA(isA<ApiException>()));

        api.close();
      },
    );
  });
}
