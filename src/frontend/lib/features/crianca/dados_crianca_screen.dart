import 'dart:async';

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/crianca_api.dart';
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
import '../login/encerrar_sessao.dart';
import 'dados_saude_crianca.dart';
import 'identificacao_crianca.dart';

/// Dados de saúde de uma criança cujo acesso o responsável liberou (RF-111).
class DadosCriancaScreen extends StatefulWidget {
  const DadosCriancaScreen({
    super.key,
    required this.login,
    required this.criancaId,
    required this.nomeCrianca,
    this.acessoAte,
    this.vacinacaoApi,
    this.criancaApi,
  });

  final LoginResponse login;
  final String criancaId;
  final String nomeCrianca;

  final DateTime? acessoAte;

  final VacinacaoApi? vacinacaoApi;

  final CriancaApi? criancaApi;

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
  late final CriancaApi _criancaApi;

  String? _acessoEncerrado;

  Timer? _fimDoAcesso;

  @override
  void initState() {
    super.initState();
    _vacinacaoApi =
        widget.vacinacaoApi ?? VacinacaoApi(token: widget.login.token);
    _criancaApi = widget.criancaApi ?? CriancaApi(token: widget.login.token);
    _agendarFimDoAcesso();
  }

  @override
  void dispose() {
    _fimDoAcesso?.cancel();
    _vacinacaoApi.close();
    _criancaApi.close();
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
          else
            DadosSaudeCrianca(
              login: widget.login,
              criancaId: widget.criancaId,
              nomeCrianca: widget.nomeCrianca,
              acessoAte: widget.acessoAte,
              vacinacaoApi: _vacinacaoApi,
              aoSessaoExpirada: _sessaoExpirada,
              aoPerderAcesso: _encerrarAcesso,
            ),
        ],
      ),
    );
  }

  Widget _cabecalho(bool liberado) {
    final fim = widget.acessoAte;
    return ImuniCard(
      titulo: widget.nomeCrianca,
      child: Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Só com o acesso liberado: CPF e alergias são dados do menor.
          if (liberado)
            IdentificacaoCrianca(criancaId: widget.criancaId, api: _criancaApi),
          Wrap(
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
                    ? 'Acesso liberado pelo responsável${fim != null ? ' até ${dataHoraAcesso(fim)}' : ''}.'
                    : 'O acesso liberado pelo responsável terminou.',
                style: const TextStyle(color: ImuniColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
