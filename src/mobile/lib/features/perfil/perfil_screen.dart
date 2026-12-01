import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/perfil_api.dart';
import '../../core/config/api_config.dart';
import '../../core/models/perfil_models.dart';
import '../../core/session/app_session.dart';
import '../login/login_screen.dart';
import 'alterar_senha_screen.dart';

/// RF-117: o responsável consulta e edita os dados do seu perfil.

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({
    super.key,
    required this.token,
    this.resolverServidor = resolverServidorPadrao,
    this.criarApi = _criarApiPadrao,
  });

  /// JWT do responsável logado (vai no cabeçalho `Authorization`).
  final String token;

  final Future<String?> Function() resolverServidor;

  final PerfilApi Function(String baseUrl) criarApi;

  static PerfilApi _criarApiPadrao(String baseUrl) =>
      PerfilApi(baseUrl: baseUrl);

  static Future<String?> resolverServidorPadrao() async {
    if (ApiConfig.environmentUrl.isNotEmpty) return ApiConfig.environmentUrl;

    try {
      final salvo = await AppSession.carregarServidor();
      if (salvo != null && salvo.isNotEmpty) return salvo;
    } catch (_) {}

    final descoberto = await ApiConfig.discoverBaseUrl();
    if (descoberto != null) {
      try {
        await AppSession.salvarServidor(descoberto);
      } catch (_) {}
    }
    return descoberto;
  }

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  String? _servidor;
  PerfilResponsavel? _perfil;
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
        _erro =
            'Servidor não encontrado. Verifique se o backend está em execução '
            'e se o aparelho está na mesma rede.';
      });
      return;
    }
    _servidor = servidor;

    final api = widget.criarApi(servidor);
    try {
      final perfil = await api.obter(token: widget.token);
      if (!mounted) return;
      setState(() => _perfil = perfil);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await _sessaoExpirada();
        return;
      }
      setState(() => _erro = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _erro = 'Não foi possível conectar ao servidor ($servidor).',
      );
    } finally {
      api.close();
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<PerfilResponsavel> _salvar(
    String nome,
    String email,
    String telefone,
  ) async {
    final api = widget.criarApi(_servidor!);
    try {
      return await api.atualizar(
        token: widget.token,
        nomeCompleto: nome,
        email: email,
        telefone: telefone,
      );
    } finally {
      api.close();
    }
  }

  Future<void> _sessaoExpirada() async {
    final navigator = Navigator.of(context);
    showFToast(
      context: context,
      icon: const Icon(FLucideIcons.circleAlert),
      title: const Text('Sessão expirada'),
      description: const Text('Faça login novamente.'),
    );
    await AppSession.clear();
    await navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _editar() async {
    final perfil = _perfil;
    if (perfil == null) return;

    final atualizado = await showFDialog<PerfilResponsavel>(
      context: context,
      builder: (context, style, animation) => EditarPerfilDialog(
        perfil: perfil,
        style: style,
        animation: animation,
        salvar: _salvar,
        onSessaoExpirada: _sessaoExpirada,
      ),
    );

    if (atualizado == null || !mounted) return;
    setState(() => _perfil = atualizado);
    showFToast(
      context: context,
      title: const Text('Perfil atualizado'),
      description: const Text('Seus dados foram salvos.'),
    );
  }

  Future<void> _enviarNovaSenha(String senhaAtual, String novaSenha) async {
    final api = widget.criarApi(_servidor!);
    try {
      await api.alterarSenha(
        token: widget.token,
        senhaAtual: senhaAtual,
        novaSenha: novaSenha,
      );
    } finally {
      api.close();
    }
  }

  Future<void> _alterarSenha() async {
    if (_perfil == null || _servidor == null) return;

    final alterada = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AlterarSenhaScreen(
          alterar: _enviarNovaSenha,
          onSessaoExpirada: _sessaoExpirada,
        ),
      ),
    );

    if (alterada != true || !mounted) return;
    showFToast(
      context: context,
      icon: const Icon(FLucideIcons.circleCheck),
      title: const Text('Senha alterada'),
      description: const Text('Use a nova senha no próximo login.'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: FHeader.nested(
        title: const Text('Meu perfil'),
        prefixes: [
          FHeaderAction.back(onPress: () => Navigator.of(context).maybePop()),
        ],
      ),
      child: SafeArea(child: _conteudo(context)),
    );
  }

  Widget _conteudo(BuildContext context) {
    if (_carregando) {
      return const Center(child: FCircularProgress());
    }

    final perfil = _perfil;
    if (perfil == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: .min,
            spacing: 16,
            children: [
              Text(
                _erro ?? 'Não foi possível carregar o perfil.',
                textAlign: .center,
              ),
              FButton(
                onPress: _carregar,
                variant: .outline,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final theme = context.theme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 16,
        children: [
          Icon(
            FLucideIcons.circleUserRound,
            size: 64,
            color: theme.colors.primary,
          ),
          Text(
            perfil.nomeCompleto,
            textAlign: .center,
            style: theme.typography.display.xl.copyWith(fontWeight: .w600),
          ),
          Text(
            perfil.email,
            textAlign: .center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          FCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: .start,
                spacing: 12,
                children: [
                  _Campo(rotulo: 'Nome completo', valor: perfil.nomeCompleto),
                  _Campo(rotulo: 'E-mail', valor: perfil.email),
                  _Campo(rotulo: 'CPF', valor: perfil.cpfFormatado),
                  _Campo(rotulo: 'Parentesco', valor: perfil.parentesco),
                  _Campo(rotulo: 'Telefone', valor: perfil.telefoneFormatado),
                ],
              ),
            ),
          ),
          FButton(onPress: _editar, child: const Text('Editar dados')),
          FButton(
            onPress: _alterarSenha,
            variant: .outline,
            child: const Text('Alterar senha'),
          ),
          Text(
            'O novo e-mail passa a ser usado no login.',
            textAlign: .center,
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _Campo extends StatelessWidget {
  const _Campo({required this.rotulo, required this.valor});

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Column(
      crossAxisAlignment: .start,
      spacing: 2,
      children: [
        Text(
          rotulo,
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        Text(valor.isEmpty ? '—' : valor, style: theme.typography.body.md),
      ],
    );
  }
}

/// Modal "Editar dados" (RF-117): nome, e-mail e telefone.

class EditarPerfilDialog extends StatefulWidget {
  const EditarPerfilDialog({
    super.key,
    required this.perfil,
    required this.style,
    required this.animation,
    required this.salvar,
    required this.onSessaoExpirada,
  });

  final PerfilResponsavel perfil;
  final FDialogStyle style;
  final Animation<double> animation;
  final Future<PerfilResponsavel> Function(
    String nome,
    String email,
    String telefone,
  )
  salvar;
  final Future<void> Function() onSessaoExpirada;

  @override
  State<EditarPerfilDialog> createState() => _EditarPerfilDialogState();
}

class _EditarPerfilDialogState extends State<EditarPerfilDialog> {
  static final RegExp _formatoEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  late final TextEditingController _nome = TextEditingController(
    text: widget.perfil.nomeCompleto,
  );
  late final TextEditingController _email = TextEditingController(
    text: widget.perfil.email,
  );
  // Abre com a máscara para leitura; ao salvar, só os dígitos são enviados.
  late final TextEditingController _telefone = TextEditingController(
    text: widget.perfil.telefoneFormatado,
  );

  bool _salvando = false;
  String? _erroNome;
  String? _erroEmail;
  String? _erroTelefone;
  String? _erroGeral;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _telefone.dispose();
    super.dispose();
  }

  Future<void> _confirmar() async {
    final nome = _nome.text.trim();
    final email = _email.text.trim().toLowerCase();
    final telefone = _telefone.text.replaceAll(RegExp(r'\D'), '');

    // Mesmas regras do backend (AuthResponsavelService): nome 3–120, e-mail
    // válido e telefone com DDD (10 ou 11 dígitos).
    final erroNome = nome.length < 3
        ? 'Informe o nome completo (mínimo de 3 caracteres).'
        : nome.length > 120
        ? 'O nome deve ter no máximo 120 caracteres.'
        : null;
    final erroEmail = _formatoEmail.hasMatch(email)
        ? null
        : 'Informe um e-mail válido.';
    final erroTelefone = telefone.length == 10 || telefone.length == 11
        ? null
        : 'Informe o telefone com DDD (10 ou 11 dígitos).';

    setState(() {
      _erroNome = erroNome;
      _erroEmail = erroEmail;
      _erroTelefone = erroTelefone;
      _erroGeral = null;
    });
    if (erroNome != null || erroEmail != null || erroTelefone != null) return;

    final navigator = Navigator.of(context);

    // Nada mudou: fecha sem chamar a API.
    if (nome == widget.perfil.nomeCompleto &&
        email == widget.perfil.email &&
        telefone == widget.perfil.telefone) {
      navigator.pop();
      return;
    }

    setState(() => _salvando = true);
    try {
      final salvo = await widget.salvar(nome, email, telefone);
      // Modal fechado pelo usuário durante o envio: não fecha a tela de baixo.
      if (!mounted) return;
      navigator.pop(salvo);
    } on ApiException catch (e) {
      if (!mounted) return;
      switch (e.statusCode) {
        case 401:
          navigator.pop();
          await widget.onSessaoExpirada();
        case 409:
          setState(() => _erroEmail = e.message);
        default:
          setState(() => _erroGeral = e.message);
      }
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _erroGeral =
            'Não foi possível conectar ao servidor. Tente novamente.',
      );
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FDialog(
      style: widget.style,
      animation: widget.animation,
      // Rolável: com o teclado aberto, os três campos podem não caber na tela.
      builder: (context, style) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          spacing: 16,
          children: [
            Text('Editar dados', style: style.titleTextStyle),
            Text(
              'Atualize seu nome, o e-mail usado no login e o telefone.',
              style: style.bodyTextStyle,
            ),
            FTextField(
              control: FTextFieldControl.managed(controller: _nome),
              label: const Text('Nome completo'),
              hint: 'Seu nome completo',
              textCapitalization: .words,
              textInputAction: .next,
              error: _erroNome != null ? Text(_erroNome!) : null,
              enabled: !_salvando,
            ),
            FTextField.email(
              control: FTextFieldControl.managed(controller: _email),
              label: const Text('E-mail'),
              hint: 'exemplo@email.com',
              error: _erroEmail != null ? Text(_erroEmail!) : null,
              textInputAction: .next,
              enabled: !_salvando,
            ),
            FTextField(
              control: FTextFieldControl.managed(controller: _telefone),
              label: const Text('Telefone'),
              hint: '(00) 00000-0000',
              keyboardType: .phone,
              error: _erroTelefone != null ? Text(_erroTelefone!) : null,
              onSubmit: (_) => _confirmar(),
              enabled: !_salvando,
            ),
            if (_erroGeral != null)
              Text(
                _erroGeral!,
                style: style.bodyTextStyle.copyWith(
                  color: context.theme.colors.error,
                ),
              ),
            FButton(
              onPress: _salvando ? null : _confirmar,
              child: Text(_salvando ? 'Salvando…' : 'Salvar'),
            ),
            FButton(
              onPress: _salvando ? null : () => Navigator.of(context).pop(),
              variant: .outline,
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }
}
