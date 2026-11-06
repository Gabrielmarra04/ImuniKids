import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/crianca_models.dart';
import 'api_client.dart';

/// Identificação da criança (CPF, nascimento, sexo, alergia e responsáveis).
class CriancaApi {
  CriancaApi({required String token, http.Client? client, String? baseUrl})
    : _api = ApiClient(token: token, client: client, baseUrl: baseUrl);

  final ApiClient _api;

  Future<CriancaDetalhe> obter(String criancaId) async {
    final corpo = await _api.get(ApiConfig.criancaPath(criancaId));
    return CriancaDetalhe.fromJson(corpo as Map<String, dynamic>);
  }

  void close() => _api.close();
}
