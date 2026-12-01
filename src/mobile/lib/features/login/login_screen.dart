import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/auth_api.dart';
import '../../core/config/api_config.dart';
import '../../core/config/brand_colors.dart';
import '../../core/config/test_credentials.dart';
import '../../core/session/app_session.dart';
import '../../core/widgets/imuni_card.dart';
import '../../core/widgets/imuni_link.dart';
import '../cadastro/criar_conta_screen.dart';
import '../home/home_screen.dart';
import '../recuperar_senha/recuperar_senha_screen.dart';

/// RF-102 (parte 1 — mobile): login do responsável.
///
/// Consome `POST /api/v1/auth/responsavel/login`. Antes do primeiro login, o
/// app localiza o servidor na rede local via [ApiConfig.discoverBaseUrl] e
/// mostra o resultado no rodapé da tela.
///
/// O layout replica o da tela de login do portal web
/// (`src/frontend/lib/features/login/login_screen.dart`): marca no topo, cartão
/// branco com o formulário e texto de apoio no rodapé.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.serverDiscovery = ApiConfig.discoverBaseUrl,
  });

  /// Fonte da descoberta do servidor. Injetável nos testes (sem rede).
  final Future<String?> Function() serverDiscovery;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Pré-preenchidos com a conta de teste (RF-102) só em debug: no APK de
  // release (produção) os campos abrem vazios.
  final TextEditingController _email = TextEditingController(
    text: kDebugMode ? TestCredentials.email : '',
  );
  final TextEditingController _senha = TextEditingController(
    text: kDebugMode ? TestCredentials.senha : '',
  );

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

  /// Abre o cadastro de responsável e, ao voltar com o e-mail cadastrado,
  /// pré-preenche o campo e limpa a senha para o primeiro login.
  Future<void> _abrirCriarConta() async {
    final email = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => CriarContaScreen(
          baseUrl: _servidor,
          serverDiscovery: widget.serverDiscovery,
        ),
      ),
    );
    if (!mounted || email == null) return;

    setState(() {
      _email.text = email;
      _senha.clear();
      _erroEmail = null;
      _erroSenha = null;
    });

    showFToast(
      context: context,
      icon: const Icon(FLucideIcons.circleCheck),
      title: const Text('Conta criada'),
      description: const Text(
        'Conta criada com sucesso. Informe sua senha para entrar.',
      ),
    );
  }

  Future<void> _abrirRecuperarSenha() async {
    final email = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => RecuperarSenhaScreen(
          baseUrl: _servidor,
          emailInicial: _email.text.trim(),
          serverDiscovery: widget.serverDiscovery,
        ),
      ),
    );
    if (!mounted || email == null) return;

    setState(() {
      _email.text = email;
      _senha.clear();
      _erroEmail = null;
      _erroSenha = null;
    });

    showFToast(
      context: context,
      icon: const Icon(FLucideIcons.circleCheck),
      title: const Text('Senha redefinida'),
      description: const Text('Entre com a sua nova senha.'),
    );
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
    const estilo = TextStyle(fontSize: 12, color: ImuniColors.textMuted);

    if (_procurando) {
      return const Text(
        'Procurando o servidor ImuniKids na rede Wi-Fi…',
        textAlign: .center,
        style: estilo,
      );
    }

    final servidor = _servidor;
    if (servidor == null) {
      return const Text(
        'Servidor não encontrado. Verifique se o Docker está em execução e se '
        'o aparelho está na mesma rede.',
        textAlign: .center,
        style: estilo,
      );
    }

    return Text(
      'Servidor conectado: $servidor',
      textAlign: .center,
      style: estilo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final disabled = _enviando || _procurando;

    return FScaffold(
      childPad: false,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            // Scroll no body: ocupa toda a altura e centraliza quando há espaço.
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      spacing: 24,
                      children: [
                        Column(
                          spacing: 6,
                          children: [
                            Row(
                              mainAxisAlignment: .center,
                              mainAxisSize: .min,
                              spacing: 8,
                              children: [
                                Icon(
                                  FLucideIcons.stethoscope,
                                  color: context.theme.colors.primary,
                                ),
                                Flexible(
                                  child: Text(
                                    'ImuniKids',
                                    style: context.theme.typography.display.xl2
                                        .copyWith(
                                          color: ImuniColors.accent,
                                          fontWeight: .w700,
                                          height: 1,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const Text(
                              'Carteira digital de vacinação da criança',
                              textAlign: .center,
                            ),
                          ],
                        ),
                        ImuniCard(
                          child: Column(
                            spacing: 16,
                            crossAxisAlignment: .stretch,
                            children: [
                              FTextField.email(
                                control: FTextFieldControl.managed(
                                  controller: _email,
                                ),
                                label: const Text('E-mail'),
                                hint: 'exemplo@email.com',
                                error: _erroEmail != null
                                    ? Text(_erroEmail!)
                                    : null,
                                enabled: !disabled,
                              ),
                              FTextField.password(
                                control: FTextFieldControl.managed(
                                  controller: _senha,
                                ),
                                label: const Text('Senha'),
                                hint: '••••••••',
                                error: _erroSenha != null
                                    ? Text(_erroSenha!)
                                    : null,
                                onSubmit: (_) => _entrar(),
                                enabled: !disabled,
                              ),
                              const SizedBox(height: 4),
                              FButton(
                                onPress: _entrar,
                                child: Text(_enviando ? 'Entrando…' : 'Entrar'),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            ImuniLink(
                              prefixo: 'Esqueceu a senha',
                              acao: 'Recuperar',
                              onPress: _abrirRecuperarSenha,
                            ),
                            ImuniLink(
                              prefixo: 'Não tem conta',
                              acao: 'Criar conta',
                              onPress: _abrirCriarConta,
                            ),
                          ],
                        ),
                        const Text(
                          'Acesso exclusivo do responsável legal pela criança.',
                          textAlign: .center,
                          style: TextStyle(
                            fontSize: 13,
                            color: ImuniColors.textMuted,
                          ),
                        ),
                        _statusServidor(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
