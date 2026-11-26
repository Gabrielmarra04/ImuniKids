import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids/core/api/api_exception.dart';
import 'package:imunikids/core/api/notificacao_api.dart';
import 'package:imunikids/core/models/notificacao_models.dart';

const _servidor = 'http://localhost:5149';

http.Response _json(Object corpo, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(corpo)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, Object?> _notificacao({
  String id = 'n1',
  String criancaId = 'c1',
  int tipo = 1,
  String titulo = 'Campanha Nacional de Vacinação',
  bool lida = false,
}) => {
  'id': id,
  'criancaId': criancaId,
  'nomeCrianca': 'Helena Silva',
  'tipo': tipo,
  'titulo': titulo,
  'mensagem': 'A caderneta do seu filho(a) indica uma dose pendente.',
  'data': '2026-11-08T14:43:21.973Z',
  'lida': lida,
};

Map<String, Object?> _autorizacao({
  String id = 'a1',
  String criancaId = 'c1',
  String status = 'pendente',
}) => {
  'id': id,
  'criancaId': criancaId,
  'nomeCrianca': 'Helena Silva',
  'status': status,
};

NotificacaoApi _api(
  Future<http.Response> Function(http.Request) handler, {
  List<http.Request>? requisicoes,
  void Function()? aoSessaoExpirada,
}) => NotificacaoApi(
  baseUrl: _servidor,
  token: 'jwt-teste',
  aoSessaoExpirada: aoSessaoExpirada,
  client: MockClient((request) {
    requisicoes?.add(request);
    return handler(request);
  }),
);

void main() {
  

  // listar notificações
  group('NotificacaoApi - listar', () {
    test('retorna as notificações corretamente', () async {
      final api = _api(
        (_) async => _json([
          _notificacao(id: 'n1', tipo: 1),
          _notificacao(id: 'n2', tipo: 2, titulo: 'Pedido de acesso aos dados'),
        ]),
      );

      final lista = await api.listar();

      expect(lista, hasLength(2));
      expect(lista.first.id, 'n1');
      expect(lista.first.tipo, TipoNotificacao.campanha);
      expect(lista.last.tipo, TipoNotificacao.autorizacaoAcesso);
      expect(lista.last.nomeCrianca, 'Helena Silva');

      api.close();
    });

    test('usa GET, rota correta e token JWT', () async {
      final requisicoes = <http.Request>[];

      final api = _api(
        (_) async => _json([_notificacao()]),
        requisicoes: requisicoes,
      );

      await api.listar();

      expect(requisicoes.single.method, 'GET');
      expect(
        requisicoes.single.url.toString(),
        '$_servidor/api/v1/responsavel/notificacoes',
      );
      expect(requisicoes.single.headers['Authorization'], 'Bearer jwt-teste');

      api.close();
    });

    test('somenteNaoLidas adiciona o parâmetro na query', () async {
      final requisicoes = <http.Request>[];

      final api = _api(
        (_) async => _json([_notificacao()]),
        requisicoes: requisicoes,
      );

      await api.listar(somenteNaoLidas: true);

      expect(
        requisicoes.single.url.toString(),
        '$_servidor/api/v1/responsavel/notificacoes?somenteNaoLidas=true',
      );

      api.close();
    });

    test('lista vazia retorna lista vazia', () async {
      final api = _api((_) async => _json(<Object>[]));

      final lista = await api.listar();

      expect(lista, isEmpty);

      api.close();
    });

    test('lê o tipo tanto como número quanto como texto', () async {
      final api = _api(
        (_) async => _json([
          _notificacao(id: 'n1', tipo: 0),
          {..._notificacao(id: 'n2'), 'tipo': 'AutorizacaoAcesso'},
        ]),
      );

      final lista = await api.listar();

      expect(lista.first.tipo, TipoNotificacao.vacinaAtrasada);
      expect(lista.last.tipo, TipoNotificacao.autorizacaoAcesso);

      api.close();
    });
  });

  
  // marcar como lida
  group('NotificacaoApi - marcarLida', () {
    test('usa PATCH na rota correta com token', () async {
      final requisicoes = <http.Request>[];

      final api = _api(
        (_) async => http.Response('', 204),
        requisicoes: requisicoes,
      );

      await api.marcarLida('n1');

      expect(requisicoes.single.method, 'PATCH');
      expect(
        requisicoes.single.url.toString(),
        '$_servidor/api/v1/responsavel/notificacoes/n1/lida',
      );
      expect(requisicoes.single.headers['Authorization'], 'Bearer jwt-teste');

      api.close();
    });
  });

  
  // buscar autorização pendente
  group('NotificacaoApi - autorizacaoPendenteDaCrianca', () {
    test('acha a autorização pendente da criança informada', () async {
      final requisicoes = <http.Request>[];

      final api = _api(
        (_) async => _json([
          _autorizacao(id: 'a1', criancaId: 'c1'),
          _autorizacao(id: 'a2', criancaId: 'c2'),
        ]),
        requisicoes: requisicoes,
      );

      final pendente = await api.autorizacaoPendenteDaCrianca(
        responsavelId: 'r1',
        criancaId: 'c1',
      );

      expect(pendente, isNotNull);
      expect(pendente!.id, 'a1');
      expect(pendente.criancaId, 'c1');
      expect(
        requisicoes.single.url.toString(),
        '$_servidor/api/v1/responsavel/r1/autorizacao?status=pendente',
      );

      api.close();
    });

    test('retorna null quando não há pendente para a criança', () async {
      final api = _api(
        (_) async => _json([_autorizacao(id: 'a2', criancaId: 'c2')]),
      );

      final pendente = await api.autorizacaoPendenteDaCrianca(
        responsavelId: 'r1',
        criancaId: 'c1',
      );

      expect(pendente, isNull);

      api.close();
    });

    test('lista vazia retorna null', () async {
      final api = _api((_) async => _json(<Object>[]));

      final pendente = await api.autorizacaoPendenteDaCrianca(
        responsavelId: 'r1',
        criancaId: 'c1',
      );

      expect(pendente, isNull);

      api.close();
    });
  });

  
  // Responder autorização
  group('NotificacaoApi - responderAutorizacao', () {
    test('aprovar envia PATCH com status "aprovado"', () async {
      final requisicoes = <http.Request>[];

      final api = _api(
        (_) async => http.Response('', 204),
        requisicoes: requisicoes,
      );

      await api.responderAutorizacao(
        criancaId: 'c1',
        autorizacaoId: 'a1',
        aprovar: true,
      );

      final request = requisicoes.single;
      expect(request.method, 'PATCH');
      expect(
        request.url.toString(),
        '$_servidor/api/v1/crianca/c1/autorizacao/a1',
      );
      expect(request.headers['Authorization'], 'Bearer jwt-teste');
      final corpo = jsonDecode(request.body) as Map<String, dynamic>;
      expect(corpo['status'], 'aprovado');

      api.close();
    });

    test('negar envia PATCH com status "negado"', () async {
      final requisicoes = <http.Request>[];

      final api = _api(
        (_) async => http.Response('', 204),
        requisicoes: requisicoes,
      );

      await api.responderAutorizacao(
        criancaId: 'c1',
        autorizacaoId: 'a1',
        aprovar: false,
      );

      final corpo = jsonDecode(requisicoes.single.body) as Map<String, dynamic>;
      expect(corpo['status'], 'negado');

      api.close();
    });
  });

 
  // tratamento de erros
  group('NotificacaoApi - erros', () {
    test('403 retorna ApiException', () async {
      final api = _api(
        (_) async => _json({
          'errorCode': 'ACESSO_NEGADO',
          'message': 'Sem permissão.',
        }, 403),
      );

      await expectLater(
        api.listar(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having((e) => e.errorCode, 'errorCode', 'ACESSO_NEGADO'),
        ),
      );

      api.close();
    });

    test('401 aciona callback de sessão expirada', () async {
      var sessaoExpirada = false;

      final api = _api(
        (_) async => _json({
          'errorCode': 'TOKEN_INVALIDO',
          'message': 'Token inválido.',
        }, 401),
        aoSessaoExpirada: () {
          sessaoExpirada = true;
        },
      );

      await expectLater(api.listar(), throwsA(isA<ApiException>()));
      expect(sessaoExpirada, isTrue);

      api.close();
    });
  });

  
  // modelo Notificacao
  group('Notificacao - modelo', () {
    test('converte JSON corretamente', () {
      final n = Notificacao.fromJson(_notificacao(tipo: 2));

      expect(n.id, 'n1');
      expect(n.criancaId, 'c1');
      expect(n.nomeCrianca, 'Helena Silva');
      expect(n.tipo, TipoNotificacao.autorizacaoAcesso);
      expect(n.tipo.ehAutorizacao, isTrue);
      expect(n.lida, isFalse);
    });

    test('tipo desconhecido não quebra', () {
      final n = Notificacao.fromJson({..._notificacao(), 'tipo': 99});
      expect(n.tipo, TipoNotificacao.desconhecido);
    });
  });
}
