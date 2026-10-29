import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/brand_colors.dart';
import '../../core/models/profissional_models.dart';
import '../../core/session/app_session.dart';
import '../../core/widgets/imuni_card.dart';
import '../login/login_screen.dart';

/// Painel inicial do profissional de saúde (esqueleto).
///
/// Exibe os dados da sessão (nome, estabelecimento/CNES e CNS) e permite sair.
class PainelScreen extends StatelessWidget {
  const PainelScreen({super.key, required this.login});

  final LoginResponse login;

  Future<void> _sair(BuildContext context) async {
    final navigator = Navigator.of(context);
    await AppSession.clear();
    await navigator.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final claims = ClaimsProfissional.fromToken(login.token);
    final expiracao = login.expiraEm.toLocal();

    return FScaffold(
      childPad: false,
      header: FHeader(
        title: const Text('ImuniKids'),
        style: .delta(titleTextStyle: const .delta(color: ImuniColors.primary)),
        suffixes: [
          FHeaderAction(
            icon: const Icon(FLucideIcons.logOut),
            onPress: () => _sair(context),
          ),
        ],
      ),
      child: ColoredBox(
        color: ImuniColors.background,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              // Scroll no body: ocupa toda a altura e centraliza quando há espaço.
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        spacing: 12,
                        crossAxisAlignment: .start,
                        children: [
                          ImuniCard(
                            titulo: 'Bem-vindo${claims?.nome != null ? ', ${claims!.nome}' : ''}',
                            child: Column(
                              spacing: 8,
                              crossAxisAlignment: .start,
                              children: [
                                if (claims?.estabelecimento != null)
                                  Text(
                                    [
                                      claims!.estabelecimento,
                                      if (claims.cnes != null) 'CNES ${claims.cnes}',
                                    ].join(' · '),
                                  ),
                                if (claims?.cns != null) Text('CNS ${claims!.cns}'),
                                Text(
                                  'Sessão válida até '
                                  '${expiracao.hour.toString().padLeft(2, '0')}:${expiracao.minute.toString().padLeft(2, '0')}.',
                                ),
                              ],
                            ),
                          ),
                          const ImuniCard(
                            titulo: 'Em construção',
                            child: Text(
                              'As funcionalidades de acompanhamento serão adicionadas nas próximas etapas.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}