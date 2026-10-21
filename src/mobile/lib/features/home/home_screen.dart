import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/brand_colors.dart';
import '../../core/models/login_models.dart';
import '../../core/session/app_session.dart';
import '../login/login_screen.dart';

/// RF-116 (esqueleto): tela inicial do aplicativo do **responsável**.
///
/// Painel logado. Nesta fase o conteúdo é vazio por decisão de escopo
/// ("por partes"): nas próximas iterações a tela receberá as crianças
/// vinculadas, carteira, histórico de vacinas, notificações e perfil.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.login});

  /// Sessão que abriu o painel (vinda do login ou do armazenamento local).
  final LoginResponse login;

  Future<void> _deslogar(BuildContext context) async {
    // Captura o navigator ANTES do await: após AppSession.clear() a tela
    // pode ter sido desmontada — usar o navigator capturado evita usar
    // um BuildContext inválido (use_build_context_synchronously).
    final navigator = Navigator.of(context);
    await AppSession.clear();
    await navigator.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: FHeader(
        title: const Text('ImuniKids'),
        style: .delta(titleTextStyle: const .delta(color: ImuniColors.primary)),
        suffixes: [
          FHeaderAction(
            icon: const Icon(FLucideIcons.logOut),
            onPress: () => _deslogar(context),
          ),
        ],
      ),
      child: SafeArea(
        child: Center(
          child: Column(
            spacing: 8,
            mainAxisSize: .min,
            children: [
              Text(
                'Tela inicial',
                style: context.theme.typography.display.xl.copyWith(
                  color: context.theme.colors.primary,
                  fontWeight: .w600,
                ),
              ),
              Text(
                'Sessão: ${login.tipoUsuario} • expira em '
                '${login.expiraEm.hour}:${login.expiraEm.minute.toString().padLeft(2, '0')}',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
