import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/auth_api.dart';
import '../../core/config/api_config.dart';
import '../../core/config/test_credentials.dart';
import '../../core/session/app_session.dart';
import '../home/home_screen.dart';

/// RF-102 (parte 1 — mobile): login do responsável.
///
/// Consome `POST /api/v1/auth/responsavel/login`. Antes do primeiro login, o
/// app localiza o servidor na rede local via [ApiConfig.discoverBaseUrl] e
/// mostra o resultado no rodapé da tela.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.serverDiscovery = ApiConfig.discoverBaseUrl});

  /// Fonte da descoberta do servidor. Injetável nos testes (sem rede).
  final Future<String?> Function() serverDiscovery;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Pré-preenchidos com a conta de teste (RF-102) para agilizar a validação.
  final TextEditingController _email = TextEditingController(text: TestCredentials.email);
  final TextEditingController _senha = TextEditingController(text: TestCredentials.senha);

  bool _procurando = true;
  String? _servidor;
  bool _enviando = false;
  String? _erroEmail;
  String? _erroSenha;

  @override
  void initState() {
    super.initState();
    _descobrirServidor();
  }

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _descobrirServidor() async {
    setState(() {
      _procurando = true;
      _servidor = null;
    });

    final resultado = await widget.serverDiscovery();
    if (!mounted) return;

    setState(() {
      _procurando = false;
      _servidor = resultado;
    });
  }

  Future<void> _entrar() async {
    final email = _email.text.trim();
    final senha = _senha.text;

    final erroEmail = email.isEmpty ? 'Informe o e-mail.' : null;
    final erroSenha = senha.isEmpty ? 'Informe a senha.' : null;

    setState(() {
      _erroEmail = erroEmail;
      _erroSenha = erroSenha;
    });

    if (erroEmail != null || erroSenha != null) return;

    // Servidor ainda não localizado: reinicia o esquema de descoberta.
    if (_servidor == null) {
      await _descobrirServidor();
      return;
    }

    setState(() => _enviando = true);
    final api = AuthApi(baseUrl: _servidor!);
    try {
      final response = await api.login(email: email, senha: senha);

      // Persiste a sessão ANTES de navegar: na próxima abertura do app o
      // arranque já abre o painel logado. Falha de persistência não bloqueia
      // o login (fail-open): apenas força novo login na próxima execução.
      try {
        await AppSession.save(response);
        // Endereço reaproveitado pelas telas autenticadas (RF-117).
        await AppSession.salvarServidor(_servidor!);
      } catch (_) {
        // Ignorado deliberadamente — ver comentário acima.
      }

      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => HomeScreen(login: response)),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      _mostrarToastErro(e.message);
    } catch (e) {
      // Falha de rede, timeout ou corpo fora do contrato esperado: mensagem
      // genérica preserva segurança e não expõe detalhes técnicos ao usuário.
      if (!mounted) return;
      _mostrarToastErro('Não foi possível conectar ao servidor ($_servidor).');
    } finally {
      api.close();
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _mostrarToastErro(String message) {
    showFToast(
      context: context,
      icon: const Icon(FLucideIcons.circleAlert),
      title: const Text('Falha no login'),
      description: Text(message),
    );
  }

  Widget _statusServidor() {
    if (_procurando) {
      return const Text('Procurando o servidor ImuniKids na rede Wi-Fi…');
    }

    final servidor = _servidor;
    if (servidor == null) {
      return const Text('Servidor não encontrado. Verifique se o Docker está '
          'em execução e se o aparelho está na mesma rede.');
    }

    return Text('Servidor conectado: $servidor');
  }

  @override
  Widget build(BuildContext context) {
    final disabled = _enviando || _procurando;

    return FScaffold(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                spacing: 16,
                children: [
                  Text(
                    'ImuniKids',
                    style: context.theme.typography.display.xl2.copyWith(
                      color: context.theme.colors.primary,
                      fontWeight: .w700,
                      height: 1,
                    ),
                  ),
                  const Text('Carteira Digital de Vacinação — responsável'),
                  FTextField.email(
                    control: FTextFieldControl.managed(controller: _email),
                    label: const Text('E-mail'),
                    hint: 'exemplo@email.com',
                    error: _erroEmail != null ? Text(_erroEmail!) : null,
                    enabled: !disabled,
                  ),
                  FTextField.password(
                    control: FTextFieldControl.managed(controller: _senha),
                    label: const Text('Senha'),
                    hint: '••••••••',
                    error: _erroSenha != null ? Text(_erroSenha!) : null,
                    onSubmit: (_) => _entrar(),
                    enabled: !disabled,
                  ),
                  const SizedBox(height: 8),
                  FButton(
                    onPress: _entrar,
                    child: Text(_enviando ? 'Entrando…' : 'Entrar'),
                  ),
                  _statusServidor(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
