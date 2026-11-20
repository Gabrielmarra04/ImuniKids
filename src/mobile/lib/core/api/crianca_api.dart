import 'package:http/http.dart' as http;

import '../models/crianca_models.dart';
import 'api_client.dart';
import 'api_exception.dart';

/// Cadastro, edição e consulta das crianças do responsável autenticado
/// (RF-102). As rotas exigem o JWT de `responsavel`.
class CriancaApi {
  CriancaApi({
    required String baseUrl,
    required String token,
    http.Client? client,
    void Function()? aoSessaoExpirada,
  }) : _api = ApiClient(
         baseUrl: baseUrl,
         token: token,
         client: client,
         aoSessaoExpirada: aoSessaoExpirada,
         tempoLimite: const Duration(seconds: 15),
       );

  final ApiClient _api;

  static const String listaPath = '/api/v1/crianca';
  static const String cadastroPath = '/api/v1/crianca/cadastro';

  /// `POST /api/v1/crianca/cadastro`.
  Future<CriancaDetalhe> criar(DadosCriancaForm dados) async {
    final corpo = await _api.post(cadastroPath, dados.toJson());
    return _detalhe(corpo);
  }

  /// `PUT /api/v1/crianca/{criancaId}`.
  Future<CriancaDetalhe> atualizar(
    String criancaId,
    DadosCriancaForm dados,
  ) async {
    final corpo = await _api.put('$listaPath/$criancaId', dados.toJson());
    return _detalhe(corpo);
  }

  /// `GET /api/v1/crianca/{criancaId}` (identificação completa).
  Future<CriancaDetalhe> obter(String criancaId) async {
    final corpo = await _api.get('$listaPath/$criancaId');
    return _detalhe(corpo);
  }

  /// `GET /api/v1/crianca`: todas as crianças do responsável do token.
  Future<List<CriancaDetalhe>> listar() async {
    final corpo = await _api.get(listaPath);
    if (corpo is! List) {
      throw const ApiException(
        statusCode: 200,
        message: 'Resposta inesperada do servidor.',
      );
    }

    return corpo
        .whereType<Map<String, dynamic>>()
        .map(CriancaDetalhe.fromJson)
        .toList(growable: false);
  }

  static CriancaDetalhe _detalhe(Object? corpo) {
    if (corpo is! Map<String, dynamic>) {
      throw const ApiException(
        statusCode: 200,
        message: 'Resposta inesperada do servidor.',
      );
    }
    return CriancaDetalhe.fromJson(corpo);
  }

  void close() => _api.close();
}
