import 'package:material_ui/material_ui.dart';

import '../../core/session/app_session.dart';
import 'login_screen.dart';

Future<void> encerrarSessao(NavigatorState navigator) async {
  await AppSession.clear();
  await navigator.pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    (_) => false,
  );
}
