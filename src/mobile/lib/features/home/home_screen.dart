import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/home_api.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/home_models.dart';
import '../../core/models/login_models.dart';
import '../../core/session/app_session.dart';
import '../crescimento/crescimento_card.dart';
import '../crescimento/crescimento_comum.dart';
import 'criancas_seletor.dart';
import '../login/login_screen.dart';
import '../perfil/perfil_screen.dart';

/// RF-116 (esqueleto): tela inicial do aplicativo do **responsável**.
///
/// Tem a barra de cima (saudação, notificações e menu com perfil e sair) e a barra de baixo
/// (Início, Carteira, Histórico, Anexos).
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.login,
    this.resolverServidor = PerfilScreen.resolverServidorPadrao,
    this.criarApi = _criarApiPadrao,
    this.abrirPerfil = _abrirPerfilPadrao,
    this.criarCrescimentoApi = criarCrescimentoApiPadrao,
    this.abrirCadastroCrianca,
  });

  /// Sessão que abriu o painel (vinda do login ou do armazenamento local).
  final LoginResponse login;

  final Future<String?> Function() resolverServidor;

  final HomeApi Function(String baseUrl, String token) criarApi;

  final Widget Function(String token) abrirPerfil;

  final CriarCrescimentoApi criarCrescimentoApi;

  // tela de cadastro de criança (de outro grupo); sem ela o botão avisa "em breve"
  final Widget Function(String token)? abrirCadastroCrianca;

  static HomeApi _criarApiPadrao(String baseUrl, String token) =>
      HomeApi(baseUrl: baseUrl, token: token);

  static Widget _abrirPerfilPadrao(String token) => PerfilScreen(token: token);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _abas = ['Início', 'Carteira', 'Histórico', 'Anexos'];

  String? _servidor;
  HomeResponsavel? _home;
  String? _erro;
  bool _carregando = true;
  int _aba = 0;
  String? _selecionadaId;
  final _menuKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    final servidor = _servidor ?? await widget.resolverServidor();
    if (!mounted) return;

    if (servidor == null) {
      setState(() {
        _carregando = false;
        _erro = 'Servidor não encontrado.';
      });
      return;
    }
    _servidor = servidor;

    final api = widget.criarApi(servidor, widget.login.token);
    try {
      final home = await api.obter();
      if (!mounted) return;
      setState(() => _home = home);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await _deslogar();
        return;
      }
      setState(() => _erro = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _erro = 'Não foi possível conectar ao servidor.');
    } finally {
      api.close();
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _abrirPerfil() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => widget.abrirPerfil(widget.login.token),
      ),
    );
    if (mounted) await _carregar();
  }

  // Menu da barra de cima: abre logo abaixo do ícone. Novos botões entram aqui
  Future<void> _abrirMenu() async {
    final icone = _menuKey.currentContext?.findRenderObject() as RenderBox?;
    final tela = Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (icone == null || tela == null) return;

    final topo = icone.localToGlobal(Offset.zero, ancestor: tela);
    final base = Rect.fromLTWH(topo.dx, topo.dy + icone.size.height, icone.size.width, 0);

    final escolha = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(base, Offset.zero & tela.size),
      color: Colors.white,
      items: [
        // RF-117: acesso ao perfil do responsável.
        const PopupMenuItem<String>(
          value: 'perfil',
          child: Row(
            spacing: 12,
            children: [Icon(FLucideIcons.circleUserRound), Text('Meu perfil')],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'sair',
          child: Row(
            spacing: 12,
            children: [Icon(FLucideIcons.logOut), Text('Sair')],
          ),
        ),
      ],
    );
    if (!mounted) return;
    if (escolha == 'perfil') {
      await _abrirPerfil();
    } else if (escolha == 'sair') {
      await _deslogar();
    }
  }

  // criança dos cards: a escolhida ou, se não houver, a primeira
  CriancaHome? _selecionada(List<CriancaHome> criancas) {
    for (final c in criancas) {
      if (c.id == _selecionadaId) return c;
    }
    return criancas.isEmpty ? null : criancas.first;
  }

  Future<void> _cadastrarCrianca() async {
    final abrir = widget.abrirCadastroCrianca;
    if (abrir == null) {
      showFToast(context: context, title: const Text('Cadastro de criança em breve'));
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => abrir(widget.login.token)),
    );
    if (mounted) await _carregar();
  }

  Future<void> _deslogar() async {
    // Captura o navigator ANTES do await: após AppSession.clear() a tela
    // pode ter sido desmontada — usar o navigator capturado evita usar
    // um BuildContext inválido (use_build_context_synchronously).
    final navigator = Navigator.of(context);
    await AppSession.clear();
    await navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: _barraDeCima(context),
      footer: FBottomNavigationBar(
        index: _aba,
        onChange: (i) => setState(() => _aba = i),
        children: const [
          FBottomNavigationBarItem(
            icon: Icon(FLucideIcons.house),
            label: Text('Início'),
          ),
          FBottomNavigationBarItem(
            icon: Icon(FLucideIcons.syringe),
            label: Text('Carteira'),
          ),
          FBottomNavigationBarItem(
            icon: Icon(FLucideIcons.history),
            label: Text('Histórico'),
          ),
          FBottomNavigationBarItem(
            icon: Icon(FLucideIcons.paperclip),
            label: Text('Anexos'),
          ),
        ],
      ),
      child: SafeArea(
        child: _aba == 0 ? _inicio(context) : _emBreve(context, _abas[_aba]),
      ),
    );
  }

  // Barra de cima: saudação com o nome real, notificações e menu
  Widget _barraDeCima(BuildContext context) {
    final theme = context.theme;
    final home = _home;
    final nome = home == null || home.nomeResponsavel.isEmpty
        ? null
        : home.primeiroNome;
    final naoLidas = home?.notificacoesNaoLidas ?? 0;

    return FHeader(
      title: Text(
        nome == null ? 'Olá!' : 'Olá, $nome!',
        style: theme.typography.display.lg.copyWith(
          color: ImuniColors.primaryDark,
          fontWeight: .w700,
        ),
      ),
      suffixes: [
        FHeaderAction(
          icon: Stack(
            clipBehavior: .none,
            children: [
              const Icon(FLucideIcons.bell),
              // bolinha quando há notificações não lidas
              if (naoLidas > 0)
                Positioned(
                  top: -1,
                  right: -1,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: ImuniColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          semanticsLabel: 'Notificações',
          onPress: () => showFToast(
            context: context,
            title: const Text('Notificações em breve'),
          ),
        ),
        FHeaderAction(
          icon: Icon(FLucideIcons.menu, key: _menuKey),
          semanticsLabel: 'Menu',
          onPress: _abrirMenu,
        ),
      ],
    );
  }

  Widget _inicio(BuildContext context) {
    final home = _home;
    final criancas = home?.criancas ?? const <CriancaHome>[];
    final selecionada = _selecionada(criancas);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 16,
        children: [
          if (_carregando && home == null)
            const Center(child: FCircularProgress())
          else if (home == null || home.nomeResponsavel.isEmpty)
            if (_erro != null) ...[
              Text(_erro!, textAlign: .center),
              FButton(
                onPress: _carregar,
                variant: .outline,
                child: const Text('Tentar novamente'),
              ),
            ],
          if (home != null)
            CriancasSeletor(
              criancas: criancas,
              selecionadaId: selecionada?.id,
              aoSelecionar: (c) => setState(() => _selecionadaId = c.id),
              aoCadastrar: _cadastrarCrianca,
            ),
          // sem criança o cartão aparece vazio, sem gráfico
          CrescimentoCard(
            key: ValueKey(selecionada?.id),
            token: widget.login.token,
            criancaId: selecionada?.id,
            nomeCrianca: selecionada?.nomeCompleto,
            aoSessaoExpirada: _deslogar,
            resolverServidor: widget.resolverServidor,
            criarApi: widget.criarCrescimentoApi,
          ),
        ],
      ),
    );
  }

  Widget _emBreve(BuildContext context, String titulo) {
    final theme = context.theme;
    return Center(
      child: Column(
        mainAxisSize: .min,
        spacing: 8,
        children: [
          Text(
            titulo,
            style: theme.typography.display.md.copyWith(
              color: ImuniColors.primaryDark,
              fontWeight: .w700,
            ),
          ),
          Text(
            'Em breve',
            style: theme.typography.body.md.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
