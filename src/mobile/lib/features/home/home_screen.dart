import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/home_api.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/home_models.dart';
import '../../core/models/login_models.dart';
import '../../core/session/app_session.dart';
import '../login/login_screen.dart';
import '../perfil/perfil_screen.dart';

/// RF-116 (esqueleto): tela inicial do aplicativo do **responsável**.
///
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.login,
    this.resolverServidor = PerfilScreen.resolverServidorPadrao,
    this.criarApi = _criarApiPadrao,
    this.abrirPerfil = _abrirPerfilPadrao,
  });

  /// Sessão que abriu o painel (vinda do login ou do armazenamento local).
  final LoginResponse login;

  final Future<String?> Function() resolverServidor;

  final HomeApi Function(String baseUrl, String token) criarApi;

  final Widget Function(String token) abrirPerfil;

  static HomeApi _criarApiPadrao(String baseUrl, String token) =>
      HomeApi(baseUrl: baseUrl, token: token);

  static Widget _abrirPerfilPadrao(String token) => PerfilScreen(token: token);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _servidor;
  HomeResponsavel? _home;
  String? _erro;
  bool _carregando = true;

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
    final login = widget.login;
    return FScaffold(
      header: FHeader(
        title: const Text('ImuniKids'),
        style: .delta(titleTextStyle: const .delta(color: ImuniColors.primary)),
        suffixes: [
          // RF-117: acesso ao perfil do responsável.
          FHeaderAction(
            icon: const Icon(FLucideIcons.circleUserRound),
            semanticsLabel: 'Meu perfil',
            onPress: _abrirPerfil,
          ),
          FHeaderAction(
            icon: const Icon(FLucideIcons.logOut),
            onPress: _deslogar,
          ),
        ],
      ),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              spacing: 8,
              mainAxisSize: .min,
              children: [
                ..._saudacao(context),
                Text(
                  'Sessão: ${login.tipoUsuario} • expira em '
                  '${login.expiraEm.hour}:${login.expiraEm.minute.toString().padLeft(2, '0')}',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _saudacao(BuildContext context) {
    final theme = context.theme;
    final titulo = theme.typography.display.xl.copyWith(
      color: theme.colors.primary,
      fontWeight: .w600,
    );

    if (_carregando && _home == null) {
      return const [FCircularProgress()];
    }

    final home = _home;
    if (home == null || home.nomeResponsavel.isEmpty) {
      return [
        Text('Olá!', style: titulo),
        if (_erro != null) ...[
          Text(_erro!, textAlign: .center),
          FButton(
            onPress: _carregar,
            variant: .outline,
            child: const Text('Tentar novamente'),
          ),
        ],
      ];
    }

    return [
      Text('Olá, ${home.primeiroNome}!', textAlign: .center, style: titulo),
      Text(
        home.nomeResponsavel,
        textAlign: .center,
        style: theme.typography.body.sm.copyWith(
          color: theme.colors.mutedForeground,
        ),
      ),
    ];
  }
}
