import 'package:http/http.dart' as http;

import '../models/notificacao_models.dart';
import 'api_client.dart';

/// Notificações do responsável (RF-106) e resposta a pedidos de acesso (RF-111).
class NotificacaoApi {
  NotificacaoApi({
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

  static const String notificacoesPath = '/api/v1/responsavel/notificacoes';

  /// Lista as notificações do responsável.
  Future<List<Notificacao>> listar({bool? somenteNaoLidas}) async {
    final query = somenteNaoLidas == true ? '?somenteNaoLidas=true' : '';
    final corpo = await _api.get('$notificacoesPath$query');
    if (corpo is! List) return const [];
    return [
      for (final n in corpo)
        if (n is Map<String, dynamic>) Notificacao.fromJson(n),
    ];
  }

  /// Marca uma notificação como lida.
  Future<void> marcarLida(String id) async {
    await _api.patch('$notificacoesPath/$id/lida');
  }

  /// Acha a solicitação de acesso PENDENTE de uma criança, para poder responder.
  /// Retorna null se não houver pendente (ex.: já expirou ou foi respondida).
  Future<AutorizacaoPendente?> autorizacaoPendenteDaCrianca({
    required String responsavelId,
    required String criancaId,
  }) async {
    final corpo = await _api.get(
      '/api/v1/responsavel/$responsavelId/autorizacao?status=pendente',
    );
    if (corpo is! List) return null;
    for (final item in corpo) {
      if (item is Map<String, dynamic>) {
        final aut = AutorizacaoPendente.fromJson(item);
        if (aut.criancaId == criancaId) return aut;
      }
    }
    return null;
  }

  /// Responde uma solicitação de acesso: aprovar ou negar.
  Future<void> responderAutorizacao({
    required String criancaId,
    required String autorizacaoId,
    required bool aprovar,
  }) async {
    await _api.patch(
      '/api/v1/crianca/$criancaId/autorizacao/$autorizacaoId',
      {'status': aprovar ? 'aprovado' : 'negado'},
    );
  }

  void close() => _api.close();
}
