import 'dart:async';

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/vacinacao_api.dart';
import '../../core/config/brand_colors.dart';
import '../../core/layout/layout_base.dart';
import '../../core/models/autorizacao_models.dart';
import '../../core/models/profissional_models.dart';
import '../../core/session/app_session.dart';
import '../../core/widgets/imuni_button.dart';
import '../../core/widgets/imuni_card.dart';
import '../../core/widgets/status_autorizacao_badge.dart';
import '../acesso_crianca/acesso_crianca_screen.dart';
import '../anexos/anexos_screen.dart';
import '../crescimento/crescimento_screen.dart';
import '../login/encerrar_sessao.dart';
import '../marcos_desenvolvimento/marcos_desenvolvimento_screen.dart';
import '../vacinacao/historico_vacinas_card.dart';

/// Dados de saúde de uma criança cujo acesso o responsável liberou (RF-111).
class DadosCriancaScreen extends StatefulWidget {
  const DadosCriancaScreen({
    super.key,
    required this.login,
    required this.criancaId,
    required this.nomeCrianca,
    this.acessoAte,
    this.vacinacaoApi,
  });

  final LoginResponse login;
  final String criancaId;
  final String nomeCrianca;

  final DateTime? acessoAte;

  final VacinacaoApi? vacinacaoApi;

  static Future<void> abrir(
    BuildContext context, {
    required LoginResponse login,
    required SolicitacaoDoProfissional solicitacao,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DadosCriancaScreen(
        login: login,
        criancaId: solicitacao.criancaId,
        nomeCrianca: solicitacao.nomeCrianca,
        acessoAte: solicitacao.dataExpiracao,
      ),
    ),
  );

  @override
  State<DadosCriancaScreen> createState() => _DadosCriancaScreenState();
}

class _DadosCriancaScreenState extends State<DadosCriancaScreen> {
  late final VacinacaoApi _vacinacaoApi;

  String? _acessoEncerrado;

  Timer? _fimDoAcesso;

  @override
  void initState() {
    super.initState();
    _vacinacaoApi =
        widget.vacinacaoApi ?? VacinacaoApi(token: widget.login.token);
    _agendarFimDoAcesso();
  }

  @override
  void dispose() {
    _fimDoAcesso?.cancel();
    _vacinacaoApi.close();
    super.dispose();
  }

  void _agendarFimDoAcesso() {
    final fim = widget.acessoAte;
    if (fim == null) return;
    final restante = fim.difference(DateTime.now());
    if (restante <= Duration.zero) {
      _acessoEncerrado = _mensagemExpirado;
      return;
    }
    _fimDoAcesso = Timer(restante, _encerrarAcesso);
  }

  static const _mensagemExpirado =
      'A liberação de acesso a esta criança expirou. '
      'Busque a criança pelo CPF e solicite um novo acesso ao responsável.';

  void _encerrarAcesso() {
    if (!mounted || _acessoEncerrado != null) return;
    _fimDoAcesso?.cancel();
    setState(() => _acessoEncerrado = _mensagemExpirado);
  }

  Future<void> _abrir(Widget tela) async {
    if (_acessoEncerrado != null) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => tela));
  }

  Future<void> _sessaoExpirada() async {
    showFToast(
      context: context,
      icon: const Icon(FLucideIcons.circleAlert),
      title: const Text('Atenção'),
      description: const Text('Sua sessão expirou. Entre novamente.'),
    );
    await _sair();
  }

  Future<void> _sair() async {
    _fimDoAcesso?.cancel();
    await encerrarSessao(Navigator.of(context));
  }

  @override
  Widget build(BuildContext context) {
    final claims = ClaimsProfissional.fromToken(widget.login.token);
    final encerrado = _acessoEncerrado;

    return LayoutBase(
      nomeUsuario: claims?.nome ?? 'Profissional',
      aoBuscar: (cpf) =>
          AcessoCriancaScreen.abrir(context, login: widget.login, cpf: cpf),
      aoAbrirPerfil: () {},
      aoSair: _sair,
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Voltar ao painel'),
          ),
          _cabecalho(encerrado == null),
          if (encerrado != null)
            ImuniCard(
              titulo: 'Acesso encerrado',
              child: Column(
                spacing: 12,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(encerrado),
                  ImuniButton(
                    texto: 'Voltar ao painel',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            )
          else ...[
            _atalhos(),
            HistoricoVacinasCard(
              criancaId: widget.criancaId,
              api: _vacinacaoApi,
              aoSessaoExpirada: _sessaoExpirada,
              aoPerderAcesso: _encerrarAcesso,
            ),
          ],
        ],
      ),
    );
  }

  Widget _cabecalho(bool liberado) {
    final fim = widget.acessoAte;
    return ImuniCard(
      titulo: widget.nomeCrianca,
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          StatusAutorizacaoBadge(
            status: liberado
                ? StatusAutorizacao.aprovado
                : StatusAutorizacao.expirado,
          ),
          Text(
            liberado
                ? 'Acesso liberado pelo responsável${fim != null ? ' até ${_dataHora(fim)}' : ''}.'
                : 'O acesso liberado pelo responsável terminou.',
            style: const TextStyle(color: ImuniColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _atalhos() {
    final detalhe = widget.acessoAte == null
        ? 'Acesso liberado'
        : 'Acesso liberado até ${_dataHora(widget.acessoAte!)}';

    return ImuniCard(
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
              CrescimentoScreen(
                login: widget.login,
                criancaId: widget.criancaId,
                nomeCrianca: widget.nomeCrianca,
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
              MarcosDesenvolvimentoScreen(
                login: widget.login,
                criancaId: widget.criancaId,
                nomeCrianca: widget.nomeCrianca,
              ),
            ),
          ),
          _AtalhoDados(
            icone: Icons.attach_file,
            titulo: 'Anexos',
            descricao: 'Exames, laudos e outros documentos',
            aoAbrir: () => _abrir(
              AnexosScreen(
                login: widget.login,
                criancaId: widget.criancaId,
                nomeCrianca: widget.nomeCrianca,
              ),
            ),
          ),
        ],
      ),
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

String _dataHora(DateTime instante) {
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
