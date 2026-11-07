import 'package:material_ui/material_ui.dart';

import '../../core/api/vacinacao_api.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/profissional_models.dart';
import '../../core/widgets/imuni_card.dart';
import '../anexos/anexos_screen.dart';
import '../crescimento/crescimento_screen.dart';
import '../marcos_desenvolvimento/marcos_desenvolvimento_screen.dart';
import '../vacinacao/historico_vacinas_card.dart';
import '../vacinacao/registro_vacinacao_screen.dart';

/// Dados de saúde de uma criança com acesso liberado pelo responsável:
class DadosSaudeCrianca extends StatelessWidget {
  const DadosSaudeCrianca({
    super.key,
    required this.login,
    required this.criancaId,
    required this.nomeCrianca,
    required this.vacinacaoApi,
    required this.aoSessaoExpirada,
    required this.aoPerderAcesso,
    this.acessoAte,
  });

  final LoginResponse login;
  final String criancaId;
  final String nomeCrianca;
  final DateTime? acessoAte;
  final VacinacaoApi vacinacaoApi;
  final Future<void> Function() aoSessaoExpirada;

  final VoidCallback aoPerderAcesso;

  void _abrir(BuildContext context, Widget tela) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => tela));

  @override
  Widget build(BuildContext context) {
    final fim = acessoAte;
    final detalhe = fim == null
        ? 'Acesso liberado'
        : 'Acesso liberado até ${dataHoraAcesso(fim)}';

    return Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ImuniCard(
          titulo: 'Dados de saúde',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _AtalhoDados(
                icone: Icons.show_chart,
                titulo: 'Crescimento',
                descricao: 'Peso, altura, IMC e perímetro cefálico',
                aoAbrir: () => _abrir(
                  context,
                  CrescimentoScreen(
                    login: login,
                    criancaId: criancaId,
                    nomeCrianca: nomeCrianca,
                    detalheCrianca: detalhe,
                    autorizado: true,
                  ),
                ),
              ),
              _AtalhoDados(
                icone: Icons.child_care,
                titulo: 'Marcos de desenvolvimento',
                descricao: 'Consultar e registrar avaliações',
                aoAbrir: () => _abrir(
                  context,
                  MarcosDesenvolvimentoScreen(
                    login: login,
                    criancaId: criancaId,
                    nomeCrianca: nomeCrianca,
                  ),
                ),
              ),
              _AtalhoDados(
                icone: Icons.attach_file,
                titulo: 'Anexos',
                descricao: 'Exames, laudos e outros documentos',
                aoAbrir: () => _abrir(
                  context,
                  AnexosScreen(
                    login: login,
                    criancaId: criancaId,
                    nomeCrianca: nomeCrianca,
                  ),
                ),
              ),
              // atalho de registro de vacinação (RF-103)
              _AtalhoDados(
                icone: Icons.vaccines,
                titulo: 'Registrar vacinação',
                descricao: 'Aplicar dose e atualizar o calendário vacinal',
                aoAbrir: () => _abrir(
                  context,
                  RegistroVacinacaoScreen(
                    login: login,
                    criancaId: criancaId,
                    nomeCrianca: nomeCrianca,
                  ),
                ),
              ),
            ],
          ),
        ),
        HistoricoVacinasCard(
          criancaId: criancaId,
          api: vacinacaoApi,
          aoSessaoExpirada: aoSessaoExpirada,
          aoPerderAcesso: aoPerderAcesso,
        ),
      ],
    );
  }
}

class _AtalhoDados extends StatelessWidget {
  const _AtalhoDados({
    required this.icone,
    required this.titulo,
    required this.descricao,
    required this.aoAbrir,
  });

  final IconData icone;
  final String titulo;
  final String descricao;
  final VoidCallback aoAbrir;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Material(
        color: ImuniColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: ImuniColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoAbrir,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              spacing: 12,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: ImuniColors.primary,
                  foregroundColor: ImuniColors.primaryForeground,
                  child: Icon(icone, size: 20),
                ),
                Expanded(
                  child: Column(
                    spacing: 2,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: ImuniColors.primaryDark,
                        ),
                      ),
                      Text(
                        descricao,
                        style: const TextStyle(
                          fontSize: 13,
                          color: ImuniColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: ImuniColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _doisDigitos(int valor) => valor.toString().padLeft(2, '0');

/// "HH:MM" se for hoje; senão "DD/MM às HH:MM".
String dataHoraAcesso(DateTime instante) {
  final local = instante.toLocal();
  final agora = DateTime.now();
  final hora = '${_doisDigitos(local.hour)}:${_doisDigitos(local.minute)}';
  final hoje =
      local.year == agora.year &&
      local.month == agora.month &&
      local.day == agora.day;
  return hoje
      ? hora
      : '${_doisDigitos(local.day)}/${_doisDigitos(local.month)} às $hora';
}