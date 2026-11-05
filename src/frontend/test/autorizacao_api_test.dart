import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids_web/core/api/api_exception.dart';
import 'package:imunikids_web/core/api/autorizacao_api.dart';
import 'package:imunikids_web/core/models/autorizacao_models.dart';

const _criancaId = '650000000000000000000001';
const _autorizacaoId = '650000000000000000000002';

const _autorizacaoPendente =
    '{"id":"$_autorizacaoId","criancaId":"$_criancaId","profissionalId":"650000000000000000000003",'
    '"status":"pendente","dataSolicitacao":"2026-09-28T14:00:00Z","prazoResposta":"2026-09-28T16:00:00Z",'
    '"dataResposta":null,"dataExpiracao":null}';

AutorizacaoApi _api(MockClient client) => AutorizacaoApi(token: 'jwt-teste', client: client);

void main() {
  group('AutorizacaoApi', () {
    test('busca envia o CPF no corpo com o token e desserializa a criança', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), 'http://localhost:5050/api/v1/crianca/busca');
        expect(request.headers['Authorization'], 'Bearer jwt-teste');
        expect(request.body, '{"cpf":"12345678909"}');
        return http.Response(
          '{"id":"$_criancaId","nomeCompleto":"Helena Carvalho","dataNascimento":"2024-05-10",'
          '"responsaveis":[{"nome":"Ana Carvalho"}],'
          '"autorizacao":{"id":"$_autorizacaoId","status":"aprovado","dataExpiracao":"2026-09-28T16:03:10Z"}}',
          200,
        );
      });

      final crianca = await _api(client).buscarCrianca('12345678909');

      expect(crianca.id, _criancaId);
      expect(crianca.nomeCompleto, 'Helena Carvalho');
      expect(crianca.dataNascimento, DateTime(2024, 5, 10));
      expect(crianca.responsaveis, ['Ana Carvalho']);
      expect(crianca.autorizacao?.status, StatusAutorizacao.aprovado);
      expect(crianca.autorizacao?.dataExpiracao, DateTime.utc(2026, 9, 28, 16, 3, 10));
    });

    test('busca sem solicitação anterior traz autorizacao nula', () async {
      final client = MockClient((request) async => http.Response(
        '{"id":"$_criancaId","nomeCompleto":"Helena Carvalho","dataNascimento":"2024-05-10",'
        '"responsaveis":[],"autorizacao":null}',
        200,
      ));

      final crianca = await _api(client).buscarCrianca('12345678909');

      expect(crianca.autorizacao, isNull);
    });

    test('busca 429 lança ApiException com LIMITE_DE_BUSCAS_EXCEDIDO', () async {
      final client = MockClient((request) async => http.Response(
        '{"errorCode":"LIMITE_DE_BUSCAS_EXCEDIDO","message":"Muitas buscas em pouco tempo."}',
        429,
        headers: {'retry-after': '42'},
      ));

      await expectLater(
        _api(client).buscarCrianca('12345678909'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 429)
              .having((e) => e.errorCode, 'errorCode', 'LIMITE_DE_BUSCAS_EXCEDIDO'),
        ),
      );
    });

    test('solicitar faz POST sem corpo e desserializa o pedido pendente', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          'http://localhost:5050/api/v1/crianca/$_criancaId/autorizacao',
        );
        expect(request.headers['Authorization'], 'Bearer jwt-teste');
        expect(request.body, isEmpty);
        return http.Response(_autorizacaoPendente, 201);
      });

      final autorizacao = await _api(client).solicitar(_criancaId);

      expect(autorizacao.id, _autorizacaoId);
      expect(autorizacao.status, StatusAutorizacao.pendente);
      expect(autorizacao.prazoResposta, DateTime.utc(2026, 9, 28, 16));
      expect(autorizacao.dataResposta, isNull);
      expect(autorizacao.dataExpiracao, isNull);
    });

    test('solicitar 409 lança ApiException com SOLICITACAO_PENDENTE', () async {
      final client = MockClient((request) async => http.Response(
        '{"errorCode":"SOLICITACAO_PENDENTE","message":"Ja existe uma solicitacao pendente para esta crianca."}',
        409,
      ));

      await expectLater(
        _api(client).solicitar(_criancaId),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 409)
              .having((e) => e.errorCode, 'errorCode', 'SOLICITACAO_PENDENTE'),
        ),
      );
    });

    test('consultar faz GET na solicitação e lê o status calculado', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(
          request.url.toString(),
          'http://localhost:5050/api/v1/crianca/$_criancaId/autorizacao/$_autorizacaoId',
        );
        expect(request.headers['Authorization'], 'Bearer jwt-teste');
        return http.Response(
          _autorizacaoPendente
              .replaceFirst('"pendente"', '"aprovado"')
              .replaceFirst('"dataResposta":null', '"dataResposta":"2026-09-28T14:03:10Z"')
              .replaceFirst('"dataExpiracao":null', '"dataExpiracao":"2026-09-28T16:03:10Z"'),
          200,
        );
      });

      final autorizacao = await _api(client).consultar(_criancaId, _autorizacaoId);

      expect(autorizacao.status, StatusAutorizacao.aprovado);
      expect(autorizacao.dataExpiracao, DateTime.utc(2026, 9, 28, 16, 3, 10));
    });

    test('listar solicitações faz GET com o token e lê os quatro status', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), 'http://localhost:5050/api/v1/profissional/autorizacao');
        expect(request.headers['Authorization'], 'Bearer jwt-teste');
        String item(String id, String status) =>
            '{"id":"$id","criancaId":"$_criancaId","nomeCrianca":"Helena Carvalho","status":"$status",'
            '"dataSolicitacao":"2026-09-28T14:00:00Z","prazoResposta":"2026-09-28T16:00:00Z",'
            '"dataResposta":null,"dataExpiracao":null}';
        return http.Response(
          '[${item('a1', 'pendente')},${item('a2', 'aprovado')},${item('a3', 'negado')},${item('a4', 'expirado')}]',
          200,
        );
      });

      final lista = await _api(client).listarSolicitacoes();

      expect(lista.map((s) => s.status), StatusAutorizacao.values);
      expect(lista.first.nomeCrianca, 'Helena Carvalho');
      expect(lista.first.prazoResposta, DateTime.utc(2026, 9, 28, 16));
    });

    test('listar solicitações sem pedidos devolve lista vazia', () async {
      final client = MockClient((request) async => http.Response('[]', 200));

      expect(await _api(client).listarSolicitacoes(), isEmpty);
    });

    test('token expirado lança ApiException 401 com TOKEN_EXPIRADO', () async {
      final client = MockClient((request) async => http.Response(
        '{"errorCode":"TOKEN_EXPIRADO","message":"O token expirou."}',
        401,
      ));

      await expectLater(
        _api(client).consultar(_criancaId, _autorizacaoId),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.errorCode, 'errorCode', 'TOKEN_EXPIRADO'),
        ),
      );
    });
  });
}
