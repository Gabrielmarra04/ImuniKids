import 'package:shared_preferences/shared_preferences.dart';

import '../models/login_models.dart';

/// Sessão do responsável persistida localmente (RF-102).
///
/// Usa [SharedPreferencesAsync] — API recomendada oficialmente pelo plugin
/// (a `SharedPreferences` legada está caminho de deprecção).
///
/// Segurança (RNF-203): a senha **nunca** é persistida — apenas o JWT, o
/// papel e a expiração. Nota para produção: avaliar `flutter_secure_storage`
/// (Keystore/Keychain) para o token; nesta fase de desenvolvimento, prefs
/// locais são suficientes e ficam restritas ao diretório do app.
class AppSession {
  AppSession._();

  static const String _tokenKey = 'session.token';
  static const String _tipoKey = 'session.tipoUsuario';
  static const String _expiraKey = 'session.expiraEm';

  /// Reconstrói a sessão salva. Devolve `null` quando não há sessão, quando
  /// o registro está corrompido (parse inválido) ou quando já expirou —
  /// nos dois últimos casos o registro é limpo.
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

    final login = LoginResponse(
      token: token,
      tipoUsuario: tipo,
      expiraEm: expiraEm,
    );
    if (!valida(login)) {
      await clear();
      return null;
    }
    return login;
  }

  /// Sessão válida = token presente e ainda dentro da validade.
  static bool valida(LoginResponse login) =>
      login.token.isNotEmpty && DateTime.now().isBefore(login.expiraEm);

  /// Persiste a sessão após um login bem-sucedido.
  static Future<void> save(LoginResponse login) async {
    final prefs = SharedPreferencesAsync();
    await prefs.setString(_tokenKey, login.token);
    await prefs.setString(_tipoKey, login.tipoUsuario);
    await prefs.setString(_expiraKey, login.expiraEm.toIso8601String());
  }

  /// Limpa a sessão (logout ou registro inválido).
  static Future<void> clear() async {
    final prefs = SharedPreferencesAsync();
    await prefs.remove(_tokenKey);
    await prefs.remove(_tipoKey);
    await prefs.remove(_expiraKey);
  }

  static const String _servidorKey = 'session.servidor';

  static Future<void> salvarServidor(String url) async {
    await SharedPreferencesAsync().setString(_servidorKey, url);
  }

  static Future<String?> carregarServidor() =>
      SharedPreferencesAsync().getString(_servidorKey);
}
