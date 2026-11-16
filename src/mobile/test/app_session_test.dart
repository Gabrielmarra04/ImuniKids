import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'package:imunikids/core/models/login_models.dart';
import 'package:imunikids/core/session/app_session.dart';

LoginResponse _sessaoFutura() => LoginResponse(
  token: 'jwt-teste',
  tipoUsuario: 'responsavel',
  expiraEm: DateTime.now().add(const Duration(hours: 1)),
);

void main() {
  setUp(() {
    // Armazenamento em memória por teste (sem tocar o storage real).
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  });

  group('AppSession', () {
    test('save + load ida e volta da sessão', () async {
      final original = _sessaoFutura();

      await AppSession.save(original);
      final carregada = await AppSession.load();

      expect(carregada?.token, original.token);
      expect(carregada?.tipoUsuario, original.tipoUsuario);
      // O roundtrip ISO 8601 preserva o instante (no máximo, perde
      // submicrossegundos — então nunca pode ficar DEPOIS do original).
      expect(carregada!.expiraEm.isAfter(original.expiraEm), isFalse);
    });

    test('load devolve null e limpa quando a sessão expirou', () async {
      final expirada = LoginResponse(
        token: 'jwt',
        tipoUsuario: 'responsavel',
        expiraEm: DateTime.now().subtract(const Duration(minutes: 1)),
      );
      await AppSession.save(expirada);

      expect(await AppSession.load(), isNull);
    });

    test('load devolve null quando não há registro corrompível', () async {
      expect(await AppSession.load(), isNull);
    });

    test('clear apaga a sessão', () async {
      await AppSession.save(_sessaoFutura());
      await AppSession.clear();

      expect(await AppSession.load(), isNull);
    });

    test('load devolve null e limpa quando expiraEm é inválido', () async {
      final prefs = SharedPreferencesAsyncPlatform.instance!;
      const options = SharedPreferencesOptions();
      await prefs.setString('session.token', 'jwt', options);
      await prefs.setString('session.tipoUsuario', 'responsavel', options);
      await prefs.setString('session.expiraEm', 'nao-e-uma-data', options);

      expect(await AppSession.load(), isNull);
    });

    test('salvarServidor guarda a URL e o logout (clear) a preserva', () async {
      expect(await AppSession.carregarServidor(), isNull);

      await AppSession.salvarServidor('http://10.0.2.2:5149');
      await AppSession.save(_sessaoFutura());
      await AppSession.clear();

      expect(await AppSession.load(), isNull);
      expect(await AppSession.carregarServidor(), 'http://10.0.2.2:5149');
    });
  });
}
