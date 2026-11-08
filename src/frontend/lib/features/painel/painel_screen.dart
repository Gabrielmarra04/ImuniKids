import 'dart:async';

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/autorizacao_api.dart';
import '../../core/config/brand_colors.dart';
import '../../core/layout/layout_base.dart';
import '../../core/models/autorizacao_models.dart';
import '../../core/models/profissional_models.dart';
import '../../core/session/app_session.dart';
import '../../core/widgets/imuni_button.dart';
import '../../core/widgets/imuni_card.dart';
import '../../core/widgets/status_autorizacao_badge.dart';
import '../acesso_crianca/acesso_crianca_screen.dart';
import '../crianca/dados_crianca_screen.dart';
import '../login/encerrar_sessao.dart';
import '../campanha/alertas_campanha_screen.dart';
import 'indicadores_painel.dart';

/// Painel inicial do profissional de saúde.
class PainelScreen extends StatefulWidget {
  const PainelScreen({
    super.key,
    required this.login,
    this.api,
    this.intervaloConsulta = const Duration(seconds: 5),
  });

  final LoginResponse login;

  final AutorizacaoApi? api;
  final Duration intervaloConsulta;

  @override
  State<PainelScreen> createState() => _PainelScreenState();
}

class _PainelScreenState extends State<PainelScreen> {
  late final AutorizacaoApi _api;

  bool _carregando = true;
  String? _erro;
  List<SolicitacaoDoProfissional> _solicitacoes = const [];

  static const int _porPagina = 5;
  int _pagina = 0;

  bool _consultando = false;

  Timer? _acompanhamento;

  Timer? _fimDoAcesso;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? AutorizacaoApi(token: widget.login.token);
    _carregar();
  }

  @override
  void dispose() {
    _pararTimers();
    _api.close();
    super.dispose();
  }

  Future<void> _carregar() async {
    if (_consultando) return;
    _consultando = true;
    try {
      final solicitacoes = await _api.listarSolicitacoes();
      if (!mounted) return;
      setState(() {
        _solicitacoes = solicitacoes;
        _erro = null;
      });
      _agendar();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await _sair();
        return;
      }
      _pararTimers();
      setState(() => _erro = e.message);
    } catch (_) {
      if (!mounted) return;
      // Com acompanhamento ligado, tenta de novo no próximo ciclo.
      if (_acompanhamento == null) {
        setState(
          () => _erro = 'Não foi possível carregar as solicitações de acesso.',
        );
      }
    } finally {
      _consultando = false;
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _tentarNovamente() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    await _carregar();
  }

  void _agendar() {
    final temPendente = _solicitacoes.any(
      (s) => s.status == StatusAutorizacao.pendente,
    );
    if (temPendente) {
      _acompanhamento ??= Timer.periodic(
        widget.intervaloConsulta,
        (_) => _carregar(),
      );
    } else {
      _acompanhamento?.cancel();
      _acompanhamento = null;
    }

    _fimDoAcesso?.cancel();
    _fimDoAcesso = null;
    final fins = _solicitacoes
        .where(
          (s) =>
              s.status == StatusAutorizacao.aprovado && s.dataExpiracao != null,
        )
        .map((s) => s.dataExpiracao!)
        .toList();
    if (fins.isNotEmpty) {
      final primeiro = fins.reduce((a, b) => a.isBefore(b) ? a : b);
      final restante = primeiro.difference(DateTime.now());
      _fimDoAcesso = Timer(
        restante.isNegative
            ? Duration.zero
            : restante + const Duration(seconds: 1),
        _carregar,
      );
    }
  }

  void _pararTimers() {
    _acompanhamento?.cancel();
    _acompanhamento = null;
    _fimDoAcesso?.cancel();
    _fimDoAcesso = null;
  }

  Future<void> _buscar(String cpf) async {
    await AcessoCriancaScreen.abrir(context, login: widget.login, cpf: cpf);
    // Ao voltar, a tela pode ter criado uma solicitação.
    if (mounted) await _carregar();
  }

  Future<void> _abrirDados(SolicitacaoDoProfissional solicitacao) async {
    if (solicitacao.status != StatusAutorizacao.aprovado) return;
    await DadosCriancaScreen.abrir(
      context,
      login: widget.login,
      solicitacao: solicitacao,
    );
    if (mounted) await _carregar();
  }
  
  void _abrirAlertas(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AlertasCampanhaScreen(login: widget.login),
      ),
    );
  }

  Future<void> _sair() async {
    _pararTimers();
    await encerrarSessao(Navigator.of(context));
  }

  @override
  Widget build(BuildContext context) {
    final claims = ClaimsProfissional.fromToken(widget.login.token);
    final expiracao = widget.login.expiraEm.toLocal();

    final dadosDoProfissional = Column(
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
    );

    // O indicador só aparece depois que as solicitações carregaram sem erro.
    final Widget? indicador = (!_carregando && _erro == null)
        ? IndicadoresPainel(indicadores: calcularIndicadores(_solicitacoes))
        : null;

    final boasVindas = ImuniCard(
      titulo: 'Bem-vindo${claims?.nome != null ? ', ${claims!.nome}' : ''}',
      child: LayoutBuilder(
        builder: (context, restricoes) {
          if (indicador == null) return dadosDoProfissional;
          // Em telas estreitas o indicador desce para baixo dos dados.
          if (restricoes.maxWidth < 700) {
            return Column(
              spacing: 16,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [dadosDoProfissional, indicador],
            );
          }
          return Row(
            spacing: 16,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: dadosDoProfissional),
              indicador,
            ],
          );
        },
      ),
    );

    return LayoutBase(
      nomeUsuario: claims?.nome ?? 'Profissional',
      aoBuscar: _buscar,
      aoAbrirPerfil: () {},
      aoSair: _sair,
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          boasVindas,
          ImuniCard(
            titulo: 'Solicitações de acesso',
            child: _solicitacoesDeAcesso(),
          ),
          ImuniCard(
            titulo: 'Alertas de campanha',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                const Text(
                  'Envie alertas de campanhas de vacinação para os responsáveis das crianças elegíveis.',
                ),
                FilledButton.icon(
                  // O mapeamento Forui -> Material usa a cor do botão secundário
                  // como foreground do FilledButton; fixa o texto/ícone em branco
                  // (primaryForeground) sobre o fundo da marca.
                  style: FilledButton.styleFrom(
                    foregroundColor: ImuniColors.primaryForeground,
                  ),
                  onPressed: () => _abrirAlertas(context),
                  icon: const Icon(Icons.campaign_outlined),
                  label: const Text('Gerar alerta de campanha'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _solicitacoesDeAcesso() {
    if (_carregando) {
      return const Row(
        spacing: 12,
        children: [
          SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          Text('Carregando…'),
        ],
      );
    }

    if (_erro != null) {
      return Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_erro!),
          ImuniButton(
            texto: 'Tentar novamente',
            principal: false,
            onPressed: _tentarNovamente,
          ),
        ],
      );
    }

    if (_solicitacoes.isEmpty) {
      return const Text(
        'Nenhuma solicitação de acesso ainda. Busque uma criança pelo CPF no campo acima para solicitar.',
      );
    }

    final tema = FTheme.of(context);
    final estiloDasAbas = tema.tabsStyle.copyWith(
      // O tema da marca mapeia `muted` e `background` para o mesmo cinza; sem
      // esta troca o indicador da aba selecionada ficaria invisível.
      indicatorDecoration: DecorationDelta.shapeDelta(color: tema.colors.card),
      // `mutedForeground` (#999995) não tem contraste suficiente sobre o
      // fundo das abas (#EFEFEF); os rótulos usam a paleta da marca.
      labelTextStyle: FVariants<FTabVariantConstraint, FTabVariant, TextStyle, TextStyleDelta>(
        tema.tabsStyle.labelTextStyle.base.copyWith(color: ImuniColors.primary),
        variants: {
          [FTabVariant.selected]: tema.tabsStyle.labelTextStyle.base.copyWith(color: ImuniColors.primaryDark),
        },
      ),
    );

    return FTabs(
      style: estiloDasAbas,
      // Trocar de aba volta para a primeira página.
      onPress: (_) => setState(() => _pagina = 0),
      children: [
        _aba('Todas', null),
        for (final status in StatusAutorizacao.values)
          _aba(StatusAutorizacaoBadge.rotulo(status), status),
      ],
    );
  }

  /// Aba de filtro: o rótulo leva a contagem e o conteúdo é a lista filtrada.
  FTabEntry _aba(String rotulo, StatusAutorizacao? status) {
    final filtradas = status == null
        ? _solicitacoes
        : _solicitacoes.where((s) => s.status == status).toList();
    return FTabEntry(
      label: Text('$rotulo (${filtradas.length})'),
      child: _listaDeSolicitacoes(filtradas),
    );
  }

  Widget _listaDeSolicitacoes(List<SolicitacaoDoProfissional> filtradas) {
    final paginas = (filtradas.length / _porPagina).ceil();
    final pagina = paginas == 0 ? 0 : _pagina.clamp(0, paginas - 1);
    final inicio = pagina * _porPagina;
    final visiveis = filtradas.skip(inicio).take(_porPagina).toList();

    return Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (filtradas.isEmpty)
          const Text('Nenhuma solicitação com este status.')
        else
          for (final (indice, solicitacao) in visiveis.indexed) ...[
            if (indice > 0) const Divider(height: 1, color: ImuniColors.border),
            _linha(solicitacao),
          ],
        if (paginas > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '${inicio + 1}–${inicio + visiveis.length} de ${filtradas.length}',
                style: const TextStyle(
                  fontSize: 13,
                  color: ImuniColors.textMuted,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Página anterior',
                icon: const Icon(Icons.chevron_left),
                onPressed: pagina > 0
                    ? () => setState(() => _pagina = pagina - 1)
                    : null,
              ),
              Text('Página ${pagina + 1} de $paginas'),
              IconButton(
                tooltip: 'Próxima página',
                icon: const Icon(Icons.chevron_right),
                onPressed: pagina < paginas - 1
                    ? () => setState(() => _pagina = pagina + 1)
                    : null,
              ),
            ],
          ),
      ],
    );
  }

  Widget _linha(SolicitacaoDoProfissional solicitacao) {
    final liberado = solicitacao.status == StatusAutorizacao.aprovado;

    final conteudo = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Row(
        spacing: 12,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: liberado
                ? ImuniColors.primary
                : ImuniColors.background,
            foregroundColor: liberado
                ? ImuniColors.primaryForeground
                : ImuniColors.textMuted,
            child: Icon(
              liberado ? Icons.folder_shared : Icons.lock_outline,
              size: 18,
            ),
          ),
          Expanded(
            child: Column(
              spacing: 2,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  solicitacao.nomeCrianca,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: liberado
                        ? ImuniColors.primary
                        : ImuniColors.primaryDark,
                    decoration: liberado ? TextDecoration.underline : null,
                    decorationColor: ImuniColors.primary,
                  ),
                ),
                Text(
                  _detalhe(solicitacao),
                  style: const TextStyle(
                    fontSize: 13,
                    color: ImuniColors.textMuted,
                  ),
                ),
                if (liberado) const _SeloVerDados(),
              ],
            ),
          ),
          StatusAutorizacaoBadge(status: solicitacao.status),
          if (liberado)
            const Icon(Icons.chevron_right, color: ImuniColors.primary),
        ],
      ),
    );

    if (!liberado) return conteudo;

    return Tooltip(
      message: 'Abrir os dados de saúde de ${solicitacao.nomeCrianca}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          hoverColor: ImuniColors.primary.withValues(alpha: 0.06),
          onTap: () => _abrirDados(solicitacao),
          child: conteudo,
        ),
      ),
    );
  }

  String _detalhe(SolicitacaoDoProfissional s) => switch (s.status) {
    StatusAutorizacao.pendente =>
      'Solicitado ${_quando(s.dataSolicitacao)}; o responsável pode responder até ${_dataHora(s.prazoResposta)}.',
    StatusAutorizacao.aprovado =>
      'Acesso liberado${s.dataExpiracao != null ? ' até ${_dataHora(s.dataExpiracao!)}' : ''}.',
    StatusAutorizacao.negado =>
      'O responsável negou ${_quando(s.dataResposta ?? s.dataSolicitacao)}.',
    StatusAutorizacao.expirado =>
      s.dataExpiracao != null
          ? 'O acesso terminou ${_quando(s.dataExpiracao!)}.'
          : 'Sem resposta do responsável até ${_dataHora(s.prazoResposta)}.',
  };
}

/// Selo das linhas com acesso aprovado, chamando para o clique.
class _SeloVerDados extends StatelessWidget {
  const _SeloVerDados();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: ImuniColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(Icons.open_in_new, size: 14, color: ImuniColors.primary),
          Text(
            'Ver dados de saúde',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: ImuniColors.primary,
            ),
          ),
        ],
      ),
    ),
  );
}

String _doisDigitos(int valor) => valor.toString().padLeft(2, '0');

bool _hoje(DateTime local) {
  final agora = DateTime.now();
  return local.year == agora.year &&
      local.month == agora.month &&
      local.day == agora.day;
}

String _dataHora(DateTime instante) {
  final local = instante.toLocal();
  final hora = '${_doisDigitos(local.hour)}:${_doisDigitos(local.minute)}';
  return _hoje(local)
      ? hora
      : '${_doisDigitos(local.day)}/${_doisDigitos(local.month)} às $hora';
}

String _quando(DateTime instante) => _hoje(instante.toLocal())
    ? 'às ${_dataHora(instante)}'
    : 'em ${_dataHora(instante)}';