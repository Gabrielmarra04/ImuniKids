import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/profissional_models.dart';

/// Sessão do profissional persistida no navegador (localStorage via
/// `shared_preferences`).
///
/// Segurança (RNF-203): apenas o JWT e a expiração são persistidos — a senha
/// nunca é armazenada.
class AppSession {
  AppSession._();

  static const String _tokenKey = 'session.profissional.token';
  static const String _tipoKey = 'session.profissional.tipoUsuario';
  static const String _expiraKey = 'session.profissional.expiraEm';

  /// Reconstrói a sessão salva. Devolve `null` se não existir, estiver
  /// corrompida ou expirada.
  static Future<LoginResponse?> load() async {
    final prefs = SharedPreferencesAsync();
    final token = await prefs.getString(_tokenKey);
    final tipo = await prefs.getString(_tipoKey);
    final expira = await prefs.getString(_expiraKey);

    if (token == null || tipo == null || expira == null) return null;

    final DateTime expiraEm;
    try {
      expiraEm = DateTime.parse(expira);
    } on FormatException {
      await clear();
      return null;
    }

    final login = LoginResponse(token: token, tipoUsuario: tipo, expiraEm: expiraEm);
    if (!valida(login)) {
      await clear();
      return null;
    }
    return login;
  }

  static bool valida(LoginResponse login) =>
      login.token.isNotEmpty && DateTime.now().isBefore(login.expiraEm);

  static Future<void> save(LoginResponse login) async {
    final prefs = SharedPreferencesAsync();
    await prefs.setString(_tokenKey, login.token);
    await prefs.setString(_tipoKey, login.tipoUsuario);
    await prefs.setString(_expiraKey, login.expiraEm.toIso8601String());
  }

  static Future<void> clear() async {
    final prefs = SharedPreferencesAsync();
    await prefs.remove(_tokenKey);
    await prefs.remove(_tipoKey);
    await prefs.remove(_expiraKey);
  }
}

/// Claims relevantes do JWT do profissional (emitidos em `AuthService.cs`).
class ClaimsProfissional {
  const ClaimsProfissional({this.nome, this.cns, this.cnes, this.estabelecimento, this.exp});

  final String? nome;
  final String? cns;
  final String? cnes;
  final String? estabelecimento;
  final int? exp;

  /// Decodifica o payload do JWT (sem validar assinatura — o backend já
  /// validou no login).
  static ClaimsProfissional? fromToken(String token) {
    try {
      final payload = token.split('.')[1];
      if (payload.isEmpty) return null;

      final normalized = base64Url.normalize(payload);
      final json = jsonDecode(utf8.decode(base64Url.decode(normalized))) as Map<String, dynamic>;

      return ClaimsProfissional(
        nome: json['nome'] as String?,
        cns: json['cns'] as String?,
        cnes: json['cnes'] as String?,
        estabelecimento: json['estabelecimento'] as String?,
        exp: json['exp'] as int?,
      );
    } catch (_) {
      return null;
    }
  }
}
