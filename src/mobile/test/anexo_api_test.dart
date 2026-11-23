import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids/core/api/api_exception.dart';
import 'package:imunikids/core/api/anexo_api.dart';
import 'package:imunikids/core/models/anexo_models.dart';

const _servidor = 'http://localhost:5149';

http.Response _json(Object corpo, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(corpo)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, Object?> _anexo({
  String id = '1',
  String nomeArquivo = 'documento.pdf',
}) => {
  'id': id,
  'nomeArquivo': nomeArquivo,
  'descricaoAnexo': 'Documento da criança',
  'tipoConteudo': 'application/pdf',
  'tamanhoBytes': 1024,
  'enviadoPor': 'Responsável',
  'dataUpload': '2026-11-23T10:00:00',
};

AnexoApi _api(
  Future<http.Response> Function(http.Request) handler, {
  List<http.Request>? requisicoes,
  void Function()? aoSessaoExpirada,
}) => AnexoApi(
  baseUrl: _servidor,
  token: 'jwt-teste',
  aoSessaoExpirada: aoSessaoExpirada,
  client: MockClient((request) {
    requisicoes?.add(request);
    return handler(request);
  }),
);

void main() {
  // ==========================================================
  // LISTAR ANEXOS
  // ==========================================================

  group('AnexoApi - listar', () {
    test('retorna anexos corretamente', () async {
      final api = _api((_) async => _json([_anexo()]));

      final anexos = await api.listar('crianca123');

      expect(anexos, hasLength(1));
      expect(anexos.single.id, '1');
      expect(anexos.single.nomeArquivo, 'documento.pdf');
      expect(anexos.single.tipoConteudo, 'application/pdf');
      expect(anexos.single.tamanhoBytes, 1024);
      expect(anexos.single.descricaoAnexo, 'Documento da criança');

      api.close();
    });

    test('usa GET, rota correta e token JWT', () async {
      final requisicoes = <http.Request>[];

      final api = _api(
        (_) async => _json([_anexo()]),
        requisicoes: requisicoes,
      );

      await api.listar('crianca123');

      expect(requisicoes.single.method, 'GET');
      expect(
        requisicoes.single.url.toString(),
        '$_servidor/api/v1/crianca/crianca123/anexos',
      );
      expect(requisicoes.single.headers['Authorization'], 'Bearer jwt-teste');

      api.close();
    });

    test('lista vazia retorna lista vazia', () async {
      final api = _api((_) async => _json(<Object>[]));

      final anexos = await api.listar('crianca123');

      expect(anexos, isEmpty);

      api.close();
    });
  });

  // ==========================================================
  // ENVIAR ANEXO
  // ==========================================================

  group('AnexoApi - enviar', () {
    test('envia arquivo e retorna anexo criado', () async {
      final api = _api((_) async => _json(_anexo()));

      final anexo = await api.enviar(
        'crianca123',
        bytes: [1, 2, 3],
        nomeArquivo: 'documento.pdf',
        tipoConteudo: 'application/pdf',
        descricaoAnexo: 'Documento da criança',
      );

      expect(anexo.id, '1');
      expect(anexo.nomeArquivo, 'documento.pdf');
      expect(anexo.tipoConteudo, 'application/pdf');

      api.close();
    });

    test('envia POST multipart com arquivo, descrição e token', () async {
      final requisicoes = <http.Request>[];

      final api = _api((_) async => _json(_anexo()), requisicoes: requisicoes);

      await api.enviar(
        'crianca123',
        bytes: [1, 2, 3],
        nomeArquivo: 'documento.pdf',
        tipoConteudo: 'application/pdf',
        descricaoAnexo: 'Documento da criança',
      );

      final request = requisicoes.single;

      expect(request.method, 'POST');
      expect(
        request.url.toString(),
        '$_servidor/api/v1/crianca/crianca123/anexos',
      );
      expect(request.headers['Authorization'], 'Bearer jwt-teste');
      expect(request.headers['content-type'], contains('multipart/form-data'));
      expect(request.body, contains('documento.pdf'));
      expect(request.body, contains('Documento da criança'));

      api.close();
    });
  });

  // ==========================================================
  // EDITAR ANEXO
  // ==========================================================

  group('AnexoApi - atualizar', () {
    test('atualiza nome e retorna anexo atualizado', () async {
      final api = _api(
        (_) async => _json(_anexo(nomeArquivo: 'novo_nome.pdf')),
      );

      final anexo = await api.atualizar(
        'crianca123',
        'anexo123',
        nomeArquivo: 'novo_nome.pdf',
        descricaoAnexo: 'Nova descrição',
      );

      expect(anexo.nomeArquivo, 'novo_nome.pdf');

      api.close();
    });

    test('usa PATCH com rota, token e dados corretos', () async {
      final requisicoes = <http.Request>[];

      final api = _api(
        (_) async => _json(_anexo(nomeArquivo: 'novo_nome.pdf')),
        requisicoes: requisicoes,
      );

      await api.atualizar(
        'crianca123',
        'anexo123',
        nomeArquivo: 'novo_nome.pdf',
        descricaoAnexo: 'Nova descrição',
      );

      final request = requisicoes.single;

      expect(request.method, 'PATCH');
      expect(
        request.url.toString(),
        '$_servidor/api/v1/crianca/crianca123/anexos/anexo123',
      );
      expect(request.headers['Authorization'], 'Bearer jwt-teste');
      expect(request.headers['content-type'], 'application/json');

      final corpo = jsonDecode(request.body) as Map<String, dynamic>;

      expect(corpo['nomeArquivo'], 'novo_nome.pdf');
      expect(corpo['descricaoAnexo'], 'Nova descrição');

      api.close();
    });
  });

  // ==========================================================
  // EXCLUIR ANEXO
  // ==========================================================

  group('AnexoApi - remover', () {
    test('envia DELETE na rota correta com token', () async {
      final requisicoes = <http.Request>[];

      final api = _api(
        (_) async => http.Response('', 204),
        requisicoes: requisicoes,
      );

      await api.remover('crianca123', 'anexo123');

      expect(requisicoes.single.method, 'DELETE');
      expect(
        requisicoes.single.url.toString(),
        '$_servidor/api/v1/crianca/crianca123/anexos/anexo123',
      );
      expect(requisicoes.single.headers['Authorization'], 'Bearer jwt-teste');

      api.close();
    });
  });

  // ==========================================================
  // BAIXAR ANEXO
  // ==========================================================

  group('AnexoApi - baixar', () {
    test('retorna bytes do arquivo', () async {
      final api = _api((_) async => http.Response.bytes([1, 2, 3, 4], 200));

      final resposta = await api.baixar('crianca123', 'anexo123');

      expect(resposta.statusCode, 200);
      expect(resposta.bodyBytes, [1, 2, 3, 4]);

      api.close();
    });

    test('usa GET, rota correta e token JWT', () async {
      final requisicoes = <http.Request>[];

      final api = _api(
        (_) async => http.Response.bytes([1, 2, 3], 200),
        requisicoes: requisicoes,
      );

      await api.baixar('crianca123', 'anexo123');

      expect(requisicoes.single.method, 'GET');
      expect(
        requisicoes.single.url.toString(),
        '$_servidor/api/v1/crianca/crianca123/anexos/anexo123/download',
      );
      expect(requisicoes.single.headers['Authorization'], 'Bearer jwt-teste');

      api.close();
    });
  });

  // ==========================================================
  // TRATAMENTO DE ERROS
  // ==========================================================

  group('AnexoApi - erros', () {
    test('403 retorna ApiException', () async {
      final api = _api(
        (_) async => _json({
          'errorCode': 'ACESSO_NEGADO',
          'message': 'Sem permissão.',
        }, 403),
      );

      await expectLater(
        api.listar('crianca123'),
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

      await expectLater(api.listar('crianca123'), throwsA(isA<ApiException>()));

      expect(sessaoExpirada, isTrue);

      api.close();
    });

    test('resposta inválida ao listar lança ApiException', () async {
      final api = _api((_) async => _json({'x': 1}));

      await expectLater(api.listar('crianca123'), throwsA(isA<ApiException>()));

      api.close();
    });
  });

  // ==========================================================
  // MODELO ANEXO
  // ==========================================================

  group('Anexo - modelo', () {
    test('converte JSON corretamente', () {
      final anexo = Anexo.fromJson(_anexo());

      expect(anexo.id, '1');
      expect(anexo.nomeArquivo, 'documento.pdf');
      expect(anexo.descricaoAnexo, 'Documento da criança');
      expect(anexo.tipoConteudo, 'application/pdf');
      expect(anexo.tamanhoBytes, 1024);
      expect(anexo.enviadoPor, 'Responsável');
      expect(anexo.dataUpload, isNotNull);
    });

    test('formata tamanho do arquivo', () {
      final anexoBytes = Anexo(
        id: '1',
        nomeArquivo: 'arquivo.txt',
        tipoConteudo: 'text/plain',
        tamanhoBytes: 500,
        enviadoPor: 'Responsável',
      );

      final anexoKb = Anexo(
        id: '2',
        nomeArquivo: 'arquivo.pdf',
        tipoConteudo: 'application/pdf',
        tamanhoBytes: 2048,
        enviadoPor: 'Responsável',
      );

      final anexoMb = Anexo(
        id: '3',
        nomeArquivo: 'imagem.png',
        tipoConteudo: 'image/png',
        tamanhoBytes: 1048576,
        enviadoPor: 'Responsável',
      );

      expect(anexoBytes.tamanhoFormatado, '500 B');
      expect(anexoKb.tamanhoFormatado, '2.0 KB');
      expect(anexoMb.tamanhoFormatado, '1.0 MB');
    });
  });
}
