import 'dart:async';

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
import '../login/encerrar_sessao.dart';
import '../anexos/anexos_screen.dart';
import '../crescimento/crescimento_screen.dart';
import '../marcos_desenvolvimento/marcos_desenvolvimento_screen.dart';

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

  StatusAutorizacao? _filtro;

  static const int _porPagina = 5;
  int _pagina = 0;

  bool _consultando = false;

  Timer? _acompanhamento;

  Timer? _fimDoAcesso;

  // ACESSO TEMPORÁRIO PARA TESTES DA TASK DE ANEXOS.
  // Remover quando a tela de crianças estiver implementada.
  static const String _criancaIdTeste = '6ac913a1895a3dcecb69c6d3';

  void _abrirAnexosTeste(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            AnexosScreen(criancaId: _criancaIdTeste, login: widget.login),
      ),
    );
  }

  void _abrirMarcosTeste(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MarcosDesenvolvimentoScreen(
          criancaId: _criancaIdTeste,
          login: widget.login,
        ),
      ),
    );
  }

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

  Future<void> _sair() async {
    _pararTimers();
    await encerrarSessao(Navigator.of(context));
  }

  @override
  Widget build(BuildContext context) {
    final claims = ClaimsProfissional.fromToken(widget.login.token);
    final expiracao = widget.login.expiraEm.toLocal();

    return LayoutBase(
      nomeUsuario: claims?.nome ?? 'Profissional',
      aoBuscar: _buscar,
      aoAbrirPerfil: () {},
      aoSair: _sair,
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ImuniCard(
            titulo:
                'Bem-vindo${claims?.nome != null ? ', ${claims!.nome}' : ''}',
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
          ImuniCard(
            titulo: 'Solicitações de acesso',
            child: _solicitacoesDeAcesso(),
          ),
          // ACESSO TEMPORÁRIO PARA TESTES DA TASK DE ANEXOS.
          // Remover quando a tela de crianças estiver implementada.
          ImuniCard(
            titulo: 'Anexos',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                const Text(
                  'Acesso temporário aos documentos da criança '
                  'Joaquina Gomes Dias.',
                ),
                FilledButton.icon(
                  onPressed: () => _abrirAnexosTeste(context),
                  icon: const Icon(Icons.attach_file),
                  label: const Text('Acessar anexos (teste)'),
                ),
              ],
            ),
          ),

          ImuniCard(
            titulo: 'Marcos de desenvolvimento',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                const Text(
                  'Acesso temporário às avaliações de desenvolvimento '
                  'da criança Joaquina Gomes Dias.',
                ),
                FilledButton.icon(
                  onPressed: () => _abrirMarcosTeste(context),
                  icon: const Icon(Icons.child_care),
                  label: const Text('Acessar marcos de desenvolvimento'),
                ),
              ],
            ),
          ),

          AbrirCrescimentoCard(login: widget.login),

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

    final filtradas = _filtro == null
        ? _solicitacoes
        : _solicitacoes.where((s) => s.status == _filtro).toList();

    final paginas = (filtradas.length / _porPagina).ceil();
    final pagina = paginas == 0 ? 0 : _pagina.clamp(0, paginas - 1);
    final inicio = pagina * _porPagina;
    final visiveis = filtradas.skip(inicio).take(_porPagina).toList();

    return Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _opcaoDeFiltro(null, 'Todas', _solicitacoes.length),
            for (final status in StatusAutorizacao.values)
              _opcaoDeFiltro(
                status,
                StatusAutorizacaoBadge.rotulo(status),
                _solicitacoes.where((s) => s.status == status).length,
              ),
          ],
        ),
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

  Widget _opcaoDeFiltro(
    StatusAutorizacao? status,
    String rotulo,
    int quantidade,
  ) => ChoiceChip(
    label: Text('$rotulo ($quantidade)'),
    selected: _filtro == status,
    // Trocar o filtro volta para a primeira página.
    onSelected: (_) => setState(() {
      _filtro = status;
      _pagina = 0;
    }),
  );

  Widget _linha(SolicitacaoDoProfissional solicitacao) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            spacing: 2,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                solicitacao.nomeCrianca,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: ImuniColors.primaryDark,
                ),
              ),
              Text(
                _detalhe(solicitacao),
                style: const TextStyle(
                  fontSize: 13,
                  color: ImuniColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        StatusAutorizacaoBadge(status: solicitacao.status),
      ],
    ),
  );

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
