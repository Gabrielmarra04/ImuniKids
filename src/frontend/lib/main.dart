import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/models/profissional_models.dart';
import 'core/session/app_session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Sessão válida persistida → painel; caso contrário, login.
  final LoginResponse? sessao = await AppSession.load();

  runApp(ImuniKidsWebApp(sessao: sessao));
}
