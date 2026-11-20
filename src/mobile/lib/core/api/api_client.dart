import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

// cliente HTTP do app: coloca o token e trata os erros
class ApiClient {
  ApiClient({
    required this.baseUrl,
    this.token,
    this.aoSessaoExpirada,
    http.Client? client,
    this.tempoLimite = const Duration(seconds: 30),
  }) : _client = client ?? http.Client();

  // endereço do servidor (vem do ApiConfig.discoverBaseUrl)
  final String baseUrl;
  final String? token;
  final void Function()? aoSessaoExpirada;
  final Duration tempoLimite;
  final http.Client _client;

  Future<Object?> get(String path) => _enviar('GET', path);

  Future<Object?> post(String path, [Map<String, Object?>? corpo]) =>
      _enviar('POST', path, corpo);

  Future<Object?> put(String path, [Map<String, Object?>? corpo]) =>
      _enviar('PUT', path, corpo);

  Future<Object?> patch(String path, [Map<String, Object?>? corpo]) =>
      _enviar('PATCH', path, corpo);

  Future<Object?> delete(String path) => _enviar('DELETE', path);

  Future<Object?> _enviar(
    String metodo,
    String path, [
    Map<String, Object?>? corpo,
  ]) async {
    final request = http.Request(metodo, Uri.parse('$baseUrl$path'));

    // coloca o token (o login não tem)
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (corpo != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(corpo);
    }

    final response = await http.Response.fromStream(
      await _client.send(request).timeout(tempoLimite),
    );

    Object? body;
    try {
      body = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      body = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      // 204: deu certo, sem corpo
      if (response.statusCode == 204) return null;
      if (body == null) {
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Resposta inesperada do servidor.',
        );
      }
      return body;
    }

    // 401 com token: sessão vencida
    if (response.statusCode == 401 && token != null) {
      aoSessaoExpirada?.call();
    }

    final erro = body is Map<String, dynamic> ? body : null;
    throw ApiException(
      statusCode: response.statusCode,
      errorCode: erro?['errorCode'] as String?,
      message:
          erro?['message'] as String? ??
          erro?['title'] as String? ??
          'Erro inesperado do servidor (HTTP ${response.statusCode}).',
    );
  }

  void close() => _client.close();
}
