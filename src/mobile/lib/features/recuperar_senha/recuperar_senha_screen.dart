import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/recuperar_senha_api.dart';
import '../../core/config/api_config.dart';
import '../../core/config/brand_colors.dart';
import '../../core/widgets/imuni_link.dart';

/// Recuperação de senha do responsável, aberta pelo link "Esqueceu a senha" da tela de login.

class RecuperarSenhaScreen extends StatefulWidget {
  const RecuperarSenhaScreen({
    super.key,
    this.baseUrl,
    this.emailInicial = '',
    this.serverDiscovery = ApiConfig.discoverBaseUrl,
    this.criarApi = _criarApiPadrao,
  });

  final String? baseUrl;

  final String emailInicial;

  final Future<String?> Function() serverDiscovery;

  final RecuperarSenhaApi Function(String baseUrl) criarApi;

  static RecuperarSenhaApi _criarApiPadrao(String baseUrl) =>
      RecuperarSenhaApi(baseUrl: baseUrl);

  @override
  State<RecuperarSenhaScreen> createState() => _RecuperarSenhaScreenState();
}

class _RecuperarSenhaScreenState extends State<RecuperarSenhaScreen> {
  static const int _tamanhoMinimoSenha = 6;

  static const int _tamanhoCodigo = 6;

  late final TextEditingController _email = TextEditingController(
    text: widget.emailInicial,
  );
  final TextEditingController _codigo = TextEditingController();
  final TextEditingController _senha = TextEditingController();
  final TextEditingController _confirmacao = TextEditingController();

  bool _codigoEnviado = false;
  bool _enviando = false;

  String? _servidor;

  String? _erroEmail;
  String? _erroCodigo;
  String? _erroSenha;
  String? _erroConfirmacao;

  @override
  void initState() {
    super.initState();
    _servidor = widget.baseUrl;
  }

  @override
  void dispose() {
    _email.dispose();
    _codigo.dispose();
    _senha.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  String get _emailDigitado => _email.text.trim();

  bool _validarEmail() {
    final email = _emailDigitado;
    final erro = email.isEmpty
        ? 'Informe o e-mail.'
        : (email.contains('@') && email.contains('.')
              ? null
              : 'Informe um e-mail válido.');

    setState(() => _erroEmail = erro);
    return erro == null;
  }

  bool _validarRedefinicao() {
    final codigo = _codigo.text.trim();
    final senha = _senha.text;

    final erroCodigo = RegExp(r'^\d{6}$').hasMatch(codigo)
        ? null
        : 'Informe os $_tamanhoCodigo dígitos do código.';
    final erroSenha = senha.trim().length < _tamanhoMinimoSenha
        ? 'A senha deve ter ao menos $_tamanhoMinimoSenha caracteres.'
        : null;
    final erroConfirmacao = _confirmacao.text.isEmpty
        ? 'Confirme a nova senha.'
        : (_confirmacao.text == senha ? null : 'As senhas não conferem.');

    setState(() {
      _erroCodigo = erroCodigo;
      _erroSenha = erroSenha;
      _erroConfirmacao = erroConfirmacao;
    });

    return erroCodigo == null && erroSenha == null && erroConfirmacao == null;
  }

  Future<String?> _obterServidor() async {
    final servidor = _servidor ?? await widget.serverDiscovery();
    if (!mounted) return null;

    if (servidor == null) {
      _toast(
        'Servidor não encontrado. Verifique se o Docker está em execução e se '
        'o aparelho está na mesma rede.',
      );
      return null;
    }

    _servidor = servidor;
    return servidor;
  }

  Future<bool> _comApi(
    Future<void> Function(RecuperarSenhaApi api) acao,
  ) async {
    final servidor = await _obterServidor();
    if (servidor == null) return false;

    setState(() => _enviando = true);
    final api = widget.criarApi(servidor);
    try {
      await acao(api);
      return true;
    } on ApiException catch (e) {
      if (mounted) _toast(e.message);
      return false;
    } catch (_) {
      if (mounted) {
        _toast('Não foi possível conectar ao servidor. Tente novamente.');
      }
      return false;
    } finally {
      api.close();
      if (mounted) setState(() => _enviando = false);
    }
  }

  Future<void> _enviarCodigo() async {
    if (_enviando || !_validarEmail()) return;

    final ok = await _comApi(
      (api) => api.solicitarCodigo(email: _emailDigitado),
    );
    if (!ok || !mounted) return;

    setState(() => _codigoEnviado = true);
  }

  Future<void> _reenviarCodigo() async {
    if (_enviando) return;

    final ok = await _comApi(
      (api) => api.solicitarCodigo(email: _emailDigitado),
    );
    if (!ok || !mounted) return;

    showFToast(
      context: context,
      icon: const Icon(FLucideIcons.mail),
      title: const Text('Código reenviado'),
      description: const Text(
        'Se o e-mail estiver cadastrado, um novo código chegará em instantes. '
        'Use sempre o último código recebido.',
      ),
    );
  }

  Future<void> _redefinirSenha() async {
    if (_enviando || !_validarRedefinicao()) return;

    final ok = await _comApi(
      (api) => api.confirmar(
        email: _emailDigitado,
        codigo: _codigo.text.trim(),
        novaSenha: _senha.text,
      ),
    );
    if (!ok || !mounted) return;

    Navigator.of(context).pop(_emailDigitado);
  }

  void _trocarEmail() {
    setState(() {
      _codigoEnviado = false;
      _codigo.clear();
      _senha.clear();
      _confirmacao.clear();
      _erroCodigo = null;
      _erroSenha = null;
      _erroConfirmacao = null;
    });
  }

  void _toast(String message) {
    showFToast(
      context: context,
      icon: const Icon(FLucideIcons.circleAlert),
      title: const Text('Atenção'),
      description: Text(message),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: FHeader.nested(
        titleAlignment: .centerLeft,
        title: Text.rich(
          TextSpan(
            children: [
              const TextSpan(
                text: 'ImuniKids',
                style: TextStyle(color: ImuniColors.accent),
              ),
              TextSpan(
                text: ' - Recuperar senha',
                style: TextStyle(color: context.theme.colors.primary),
              ),
            ],
          ),
          style: const TextStyle(fontWeight: .w700),
        ),
        prefixes: [
          FHeaderAction(
            icon: const Icon(FLucideIcons.arrowLeft),
            onPress: () => Navigator.of(context).maybePop(),
            semanticsLabel: 'Voltar',
          ),
        ],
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
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: .stretch,
                spacing: 16,
                children: _codigoEnviado
                    ? _passoRedefinicao(context)
                    : _passoEmail(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  TextStyle _estiloTitulo(BuildContext context) => context
      .theme
      .typography
      .body
      .lg
      .copyWith(color: ImuniColors.primaryDark, fontWeight: .w600);

  List<Widget> _passoEmail(BuildContext context) => [
    Text('Esqueceu sua senha?', style: _estiloTitulo(context)),
    const Text(
      'Informe o e-mail da sua conta. Enviaremos um código de '
      '$_tamanhoCodigo dígitos para você criar uma nova senha.',
      style: TextStyle(color: ImuniColors.textMuted),
    ),
    FTextField.email(
      control: FTextFieldControl.managed(controller: _email),
      label: const Text('E-mail'),
      hint: 'exemplo@email.com',
      error: _erroEmail != null ? Text(_erroEmail!) : null,
      enabled: !_enviando,
      onSubmit: (_) => _enviarCodigo(),
    ),
    const SizedBox(height: 8),
    FButton(
      onPress: _enviarCodigo,
      child: Text(_enviando ? 'Enviando…' : 'Enviar código'),
    ),
    ImuniLink(
      prefixo: 'Lembrou a senha',
      acao: 'Entrar',
      onPress: () => Navigator.of(context).maybePop(),
    ),
  ];

  List<Widget> _passoRedefinicao(BuildContext context) => [
    Text('Crie uma nova senha', style: _estiloTitulo(context)),
    Text(
      'Se o e-mail $_emailDigitado estiver cadastrado, você receberá um código '
      'de $_tamanhoCodigo dígitos. Ele vale por 15 minutos. Confira também a '
      'caixa de spam.',
      style: const TextStyle(color: ImuniColors.textMuted),
    ),
    FTextField(
      control: FTextFieldControl.managed(controller: _codigo),
      label: const Text('Código'),
      hint: '$_tamanhoCodigo dígitos',
      error: _erroCodigo != null ? Text(_erroCodigo!) : null,
      enabled: !_enviando,
      keyboardType: TextInputType.number,
      textInputAction: .next,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(_tamanhoCodigo),
      ],
    ),
    FTextField.password(
      control: FTextFieldControl.managed(controller: _senha),
      label: const Text('Nova senha'),
      hint: 'Mínimo de $_tamanhoMinimoSenha caracteres',
      error: _erroSenha != null ? Text(_erroSenha!) : null,
      enabled: !_enviando,
      textInputAction: .next,
      autofillHints: const [AutofillHints.newPassword],
    ),
    FTextField.password(
      control: FTextFieldControl.managed(controller: _confirmacao),
      label: const Text('Confirmar nova senha'),
      hint: 'Repita a nova senha',
      error: _erroConfirmacao != null ? Text(_erroConfirmacao!) : null,
      enabled: !_enviando,
      autofillHints: const [AutofillHints.newPassword],
      onSubmit: (_) => _redefinirSenha(),
    ),
    const SizedBox(height: 8),
    FButton(
      onPress: _redefinirSenha,
      child: Text(_enviando ? 'Salvando…' : 'Redefinir senha'),
    ),
    ImuniLink(
      prefixo: 'Não recebeu',
      acao: 'Reenviar código',
      onPress: _reenviarCodigo,
    ),
    ImuniLink(
      prefixo: 'E-mail errado',
      acao: 'Trocar e-mail',
      onPress: _trocarEmail,
    ),
  ];
}
