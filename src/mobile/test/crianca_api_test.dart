import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:imunikids/core/api/crianca_api.dart';
import 'package:imunikids/core/models/crianca_models.dart';

const _servidor = 'http://localhost:5149';

http.Response _json(Object corpo, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(corpo)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

const _dados = DadosCriancaForm(
  nomeCompleto: 'Helena Carvalho',
  dataNascimento: '2024-05-10',
  sexo: 'feminino',
  cpf: '12345678909',
  alergia: 'Lactose',
);

Map<String, Object?> _resposta({String nome = 'Helena Carvalho'}) => {
  'id': 'c1',
  'nomeCompleto': nome,
  'dataNascimento': '2024-05-10',
  'sexo': 'feminino',
  'cpf': '12345678909',
  'alergia': 'Lactose',
  'responsaveis': ['r1'],
};

void main() {
  test('criar envia POST /crianca/cadastro com o token', () async {
    final requisicoes = <http.Request>[];
    final api = CriancaApi(
      baseUrl: _servidor,
      token: 'jwt-teste',
      client: MockClient((request) async {
        requisicoes.add(request);
        return _json(_resposta());
      }),
    );

    final crianca = await api.criar(_dados);

    final request = requisicoes.single;
    expect(request.method, 'POST');
    expect(request.url.toString(), '$_servidor/api/v1/crianca/cadastro');
    expect(request.headers['Authorization'], 'Bearer jwt-teste');
    expect(jsonDecode(request.body), {
      'nomeCompleto': 'Helena Carvalho',
      'dataNascimento': '2024-05-10',
      'sexo': 'feminino',
      'cpf': '12345678909',
      'alergia': 'Lactose',
    });
    expect(crianca.id, 'c1');
    expect(crianca.nomeCompleto, 'Helena Carvalho');
    api.close();
  });

  test('atualizar envia PUT /crianca/{id}', () async {
    final requisicoes = <http.Request>[];
    final api = CriancaApi(
      baseUrl: _servidor,
      token: 'jwt-teste',
      client: MockClient((request) async {
        requisicoes.add(request);
        return _json(_resposta(nome: 'Helena Souza'));
      }),
    );

    final crianca = await api.atualizar('c1', _dados);

    expect(requisicoes.single.method, 'PUT');
    expect(requisicoes.single.url.toString(), '$_servidor/api/v1/crianca/c1');
    expect(crianca.nomeCompleto, 'Helena Souza');
    api.close();
  });

  test('obter carrega o detalhe da criança', () async {
    final api = CriancaApi(
      baseUrl: _servidor,
      token: 'jwt-teste',
      client: MockClient((request) async => _json(_resposta())),
    );

    final crianca = await api.obter('c1');

    expect(crianca.cpf, '12345678909');
    expect(crianca.sexo, 'feminino');
    expect(crianca.alergia, 'Lactose');
    api.close();
  });

  test('listar lê todas as crianças do responsável', () async {
    final requisicoes = <http.Request>[];
    final api = CriancaApi(
      baseUrl: _servidor,
      token: 'jwt-teste',
      client: MockClient((request) async {
        requisicoes.add(request);
        return _json([_resposta(), _resposta(nome: 'Luiz Souza')]);
      }),
    );

    final criancas = await api.listar();

    expect(requisicoes.single.method, 'GET');
    expect(requisicoes.single.url.toString(), '$_servidor/api/v1/crianca');
    expect(criancas.map((c) => c.nomeCompleto), [
      'Helena Carvalho',
      'Luiz Souza',
    ]);
    api.close();
  });
}
