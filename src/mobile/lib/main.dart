import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/session/app_session.dart';
import 'core/models/login_models.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Se existir uma sessão válida persistida, o app abre direto no painel
  // logado; sem sessão (ou expirada), abre na tela de login.
  final LoginResponse? sessao = await AppSession.load();

  runApp(ImuniKidsApp(sessao: sessao));
}
