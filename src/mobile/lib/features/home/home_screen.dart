import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/crianca_api.dart';
import '../../core/api/home_api.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/crianca_models.dart';
import '../../core/models/home_models.dart';
import '../../core/models/login_models.dart';
import '../../core/session/app_session.dart';
import '../crescimento/crescimento_card.dart';
import '../crescimento/crescimento_comum.dart';
import '../marcos_desenvolvimento/marcos_desenvolvimento_card.dart';
import '../anexos/anexos_screen.dart';
import '../crianca/cadastro_crianca_screen.dart';
import '../historico/historico_comum.dart';
import '../historico/historico_screen.dart';
import '../vacinacao/carteira_vacinal.dart';
import 'minhas_criancas_card.dart';
import '../login/login_screen.dart';
import '../perfil/perfil_screen.dart';
import '../notificacoes/notificacoes_screen.dart';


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
    this.criarCriancaApi = _criarCriancaApiPadrao,
    this.criarCarteira = _criarCarteiraPadrao,
    this.criarHistoricoApi = criarHistoricoApiPadrao,
    this.abrirCadastroCrianca,
  });

  /// Sessão que abriu o painel (vinda do login ou do armazenamento local).
  final LoginResponse login;

  final Future<String?> Function() resolverServidor;

  final HomeApi Function(String baseUrl, String token) criarApi;

  final Widget Function(String token) abrirPerfil;

  final CriarCrescimentoApi criarCrescimentoApi;

  /// Cliente das rotas de criança (cadastro, edição, detalhe e lista).
  /// Injetável nos testes.
  final CriancaApi Function(String baseUrl, String token) criarCriancaApi;

  /// Conteúdo da aba Carteira (vacinas da criança selecionada).
  /// Injetável nos testes.
  final Widget Function(String baseUrl, String token, String criancaId)
  criarCarteira;

  /// Cliente do histórico de consultas (aba Histórico, RF-119)
  final CriarHistoricoApi criarHistoricoApi;

  // tela de cadastro de criança (de outro grupo); sem ela o botão avisa "em breve"
  final Widget Function(String token)? abrirCadastroCrianca;

  static HomeApi _criarApiPadrao(String baseUrl, String token) =>
      HomeApi(baseUrl: baseUrl, token: token);

  static CriancaApi _criarCriancaApiPadrao(String baseUrl, String token) =>
      CriancaApi(baseUrl: baseUrl, token: token);

  static Widget _criarCarteiraPadrao(
    String baseUrl,
    String token,
    String criancaId,
  ) => CarteiraVacinal(baseUrl: baseUrl, token: token, criancaId: criancaId);

  static Widget _abrirPerfilPadrao(String token) => PerfilScreen(token: token);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
    final base = Rect.fromLTWH(
      topo.dx,
      topo.dy + icone.size.height,
      icone.size.width,
      0,
    );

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

    if (abrir != null) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => abrir(widget.login.token)),
      );
    } else {
      final servidor = _servidor;
      if (servidor == null) return;

      final api = widget.criarCriancaApi(servidor, widget.login.token);
      try {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CadastroCriancaScreen(onSalvar: api.criar),
          ),
        );
      } finally {
        api.close();
      }
    }

    if (mounted) await _carregar();
  }

  /// Carrega o detalhe completo (CPF, sexo, alergia) e abre o cadastro
  /// preenchido para atualizar os dados da criança.
  Future<void> _editarCrianca(CriancaHome crianca) async {
    final servidor = _servidor;
    if (servidor == null) return;

    final api = widget.criarCriancaApi(servidor, widget.login.token);
    try {
      final CriancaDetalhe detalhe;
      try {
        detalhe = await api.obter(crianca.id);
      } on ApiException catch (e) {
        if (!mounted) return;
        showFToast(
          context: context,
          icon: const Icon(FLucideIcons.circleAlert),
          title: const Text('Não foi possível abrir a criança'),
          description: Text(e.message),
        );
        return;
      } catch (_) {
        if (!mounted) return;
        showFToast(
          context: context,
          icon: const Icon(FLucideIcons.circleAlert),
          title: const Text('Não foi possível abrir a criança'),
          description: const Text('Verifique sua conexão e tente novamente.'),
        );
        return;
      }

      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CadastroCriancaScreen(
            crianca: CriancaFormInicial(
              id: detalhe.id,
              nomeCompleto: detalhe.nomeCompleto,
              dataNascimento: detalhe.dataNascimento,
              sexo: detalhe.sexo,
              cpf: detalhe.cpf,
              alergia: detalhe.alergia ?? '',
            ),
            onSalvar: (dados) => api.atualizar(detalhe.id, dados),
          ),
        ),
      );
    } finally {
      api.close();
    }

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
    final home = _home;
    final criancas = home?.criancas ?? const <CriancaHome>[];
    final selecionada = _selecionada(criancas);

    return FScaffold(
      // O FScaffold aplica 12 dp horizontais no child (pagePadding da base
      // Forui). Desligando, o card "Minhas crianças" respeita a margem de 5 dp.
      childPad: false,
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
      // O FHeader já aplica SafeArea para a barra de status (root_header.dart).
      // Sem `top: false`, o SafeArea do conteúdo repete o inset e abre um vão
      // do tamanho exato da status bar entre o app bar e o primeiro card.
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            // Card fixo entre o app bar e o conteúdo das abas: todas as telas
            // usam os dados da criança selecionada aqui.
            if (home != null)
              MinhasCriancasCard(
                criancas: criancas,
                selecionadaId: selecionada?.id,
                aoSelecionar: (c) => setState(() => _selecionadaId = c.id),
                aoCadastrar: _cadastrarCrianca,
                aoEditar: _editarCrianca,
              ),
            // Somente o conteúdo da aba rola; o card permanece fixo.
            Expanded(
              child: switch (_aba) {
                0 => _inicio(context, selecionada),
                1 => _carteira(context, selecionada),
                2 => _historico(context, selecionada),
                3 =>
                  selecionada == null
                      ? const Center(
                          child: Text(
                            'Selecione uma criança para ver seus anexos.',
                          ),
                        )
                      : AnexosScreen(
                          key: ValueKey('anexos-${selecionada.id}'),
                          token: widget.login.token,
                          criancaId: selecionada.id,
                          nomeCrianca: selecionada.nomeCompleto,
                          resolverServidor: widget.resolverServidor,
                        ),
                _ => const SizedBox.shrink(),
              },
            ),
          ],
        ),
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
      // App bar branca com sombra suave, como o AppBar padrão do Material.
      style: .delta(
        decoration: .boxDelta(
          color: ImuniColors.card,
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
      ),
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
          onPress: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => NotificacoesScreen(
                  token: widget.login.token,
                  responsavelId: home?.responsavelId ?? '',
                ),
              ),
            );
            if (mounted) await _carregar();
          },
        ),
        FHeaderAction(
          icon: Icon(FLucideIcons.menu, key: _menuKey),
          semanticsLabel: 'Menu',
          onPress: _abrirMenu,
        ),
      ],
    );
  }

  Widget _inicio(BuildContext context, CriancaHome? selecionada) {
    final home = _home;

    return SingleChildScrollView(
      // O card "Minhas crianças" agora fica fixo acima; aqui rola apenas o
      // conteúdo da aba Início.
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          if (_carregando && home == null)
            const Center(child: FCircularProgress())
          else if (home == null || home.nomeResponsavel.isEmpty)
            if (_erro != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(_erro!, textAlign: .center),
              ),
              FButton(
                onPress: _carregar,
                variant: .outline,
                child: const Text('Tentar novamente'),
              ),
            ],
          // Sem criança o cartão aparece vazio, sem gráfico.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: CrescimentoCard(
              key: ValueKey(selecionada?.id),
              token: widget.login.token,
              criancaId: selecionada?.id,
              nomeCrianca: selecionada?.nomeCompleto,
              aoSessaoExpirada: _deslogar,
              resolverServidor: widget.resolverServidor,
              criarApi: widget.criarCrescimentoApi,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: MarcosDesenvolvimentoCard(
              key: ValueKey('marcos-${selecionada?.id}'),
              token: widget.login.token,
              criancaId: selecionada?.id,
              nomeCrianca: selecionada?.nomeCompleto,
              aoSessaoExpirada: _deslogar,
              resolverServidor: widget.resolverServidor,
            ),
          ),
        ],
      ),
    );
  }

  // Aba Carteira: vacinas da criança selecionada no card fixo.
  Widget _carteira(BuildContext context, CriancaHome? selecionada) {
    if (_carregando && _home == null) {
      return const Center(child: FCircularProgress());
    }

    final servidor = _servidor;
    if (servidor == null || selecionada == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Selecione uma criança para ver a carteira de vacinação.',
            textAlign: .center,
          ),
        ),
      );
    }

    // A chave recria o widget (e recarrega) ao trocar de criança.
    return KeyedSubtree(
      key: ValueKey(selecionada.id),
      child: widget.criarCarteira(servidor, widget.login.token, selecionada.id),
    );
  }

  // Aba Histórico (RF-119)
  Widget _historico(BuildContext context, CriancaHome? selecionada) {
    if (_carregando && _home == null) {
      return const Center(child: FCircularProgress());
    }

    final servidor = _servidor;
    if (servidor == null || selecionada == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Selecione uma criança para ver o histórico de consultas.',
            textAlign: .center,
          ),
        ),
      );
    }

    return HistoricoScreen(
      key: ValueKey('historico-${selecionada.id}'),
      token: widget.login.token,
      criancaId: selecionada.id,
      nomeCrianca: selecionada.nomeCompleto,
      dataNascimento: selecionada.dataNascimento,
      resolverServidor: () async => servidor,
      criarApi: widget.criarHistoricoApi,
      aoSessaoExpirada: _deslogar,
    );
  }
}
