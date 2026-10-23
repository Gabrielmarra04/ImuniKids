import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:imunikids_web/core/models/profissional_models.dart';
import 'package:imunikids_web/core/session/app_session.dart';

LoginResponse _sessaoFutura() => LoginResponse(
  token: 'jwt-teste',
  tipoUsuario: 'profissional',
  expiraEm: DateTime.now().add(const Duration(hours: 1)),
);

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  });

  group('AppSession', () {
    test('save + load ida e volta da sessão', () async {
      final original = _sessaoFutura();

      await AppSession.save(original);
      final carregada = await AppSession.load();

      expect(carregada?.token, original.token);
      expect(carregada?.tipoUsuario, original.tipoUsuario);
      expect(carregada!.expiraEm.isAfter(original.expiraEm), isFalse);
    });

    test('load devolve null quando a sessão expirou', () async {
      await AppSession.save(
        LoginResponse(
          token: 'jwt',
          tipoUsuario: 'profissional',
          expiraEm: DateTime.now().subtract(const Duration(minutes: 1)),
        ),
      );

      expect(await AppSession.load(), isNull);
    });

    test('clear apaga a sessão', () async {
      await AppSession.save(_sessaoFutura());
      await AppSession.clear();

      expect(await AppSession.load(), isNull);
    });

    test('load devolve null sem registro', () async {
      expect(await AppSession.load(), isNull);
    });
  });
}
