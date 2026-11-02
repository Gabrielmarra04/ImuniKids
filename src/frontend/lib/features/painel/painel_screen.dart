import 'package:material_ui/material_ui.dart';

import '../../core/layout/layout_base.dart';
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

    return LayoutBase(
      nomeUsuario: claims?.nome ?? 'Profissional',
      // busca e perfil: as telas ainda não existem
      aoBuscar: (_) {},
      aoAbrirPerfil: () {},
      aoSair: () => _sair(context),
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ImuniCard(
            titulo: 'Bem-vindo${claims?.nome != null ? ', ${claims!.nome}' : ''}',
            child: Column(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.start,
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
    );
  }
}