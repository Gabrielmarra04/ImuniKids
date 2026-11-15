import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/auth_api.dart';
import '../../core/config/api_config.dart';
import '../../core/config/brand_colors.dart';
import '../../core/widgets/imuni_link.dart';

/// RF-102 (parte 2 — mobile): cadastro do responsável.
///
/// Consome `POST /api/v1/auth/responsavel/cadastro`. Ao concluir, devolve por
/// `Navigator.pop` o e-mail cadastrado para a tela de login pré-preencher o
/// campo (o backend só emite o JWT na rota de login).
///
/// Layout: `FHeader.nested` (app bar com voltar + título), formulário direto
/// no corpo (sem cartão) em uma coluna centralizada de até 440 dp.
///
/// O servidor é o mesmo descoberto na tela de login ([baseUrl]); se ela ainda
/// não encontrou nada, [_criarConta] refaz a descoberta antes de enviar.
class CriarContaScreen extends StatefulWidget {
  const CriarContaScreen({
    super.key,
    this.baseUrl,
    this.serverDiscovery = ApiConfig.discoverBaseUrl,
  });

  /// URL base já descoberta pela tela de login (pode ser `null`).
  final String? baseUrl;

  /// Fonte da descoberta do servidor. Injetável nos testes (sem rede).
  final Future<String?> Function() serverDiscovery;

  @override
  State<CriarContaScreen> createState() => _CriarContaScreenState();
}

class _CriarContaScreenState extends State<CriarContaScreen> {
  /// Mesmo mínimo aceito pelo backend (`AuthResponsavelService.TamanhoMinimoSenha`).
  static const int _tamanhoMinimoSenha = 6;

  /// Mesmos limites aceitos pelo backend para o nome.
  static const int _tamanhoMinimoNome = 3;
  static const int _tamanhoMaximoNome = 120;

  /// Parentescos oferecidos no select.
  ///
  /// O backend exige entre 3 e 40 caracteres; todas as opções atendem.
  /// A chave é o texto exibido e o valor é o enviado em `parentesco`.
  static const Map<String, String> _parentescos = {
    'Mãe': 'Mãe',
    'Pai': 'Pai',
    'Avó': 'Avó',
    'Avô': 'Avô',
    'Tia': 'Tia',
    'Tio': 'Tio',
    'Irmã': 'Irmã',
    'Irmão': 'Irmão',
    'Madrasta': 'Madrasta',
    'Padrasto': 'Padrasto',
    'Tutor(a) legal': 'Tutor(a) legal',
    'Outro': 'Outro',
  };

  final TextEditingController _nome = TextEditingController();
  final TextEditingController _cpf = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _telefone = TextEditingController();
  final TextEditingController _senha = TextEditingController();
  final TextEditingController _confirmacao = TextEditingController();

  /// Parentesco escolhido no `FSelect`.
  String? _parentesco;

  bool _enviando = false;

  String? _erroNome;
  String? _erroCpf;
  String? _erroParentesco;
  String? _erroEmail;
  String? _erroTelefone;
  String? _erroSenha;
  String? _erroConfirmacao;

  @override
  void dispose() {
    _nome.dispose();
    _cpf.dispose();
    _email.dispose();
    _telefone.dispose();
    _senha.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  String get _cpfDigitos => _cpf.text.replaceAll(RegExp(r'\D'), '');

  String get _telefoneDigitos => _telefone.text.replaceAll(RegExp(r'\D'), '');

  /// Valida no cliente os mesmos limites do backend e desenha os erros nos
  /// campos. Devolve `true` quando todos os campos estão preenchidos.
  bool _validar() {
    final nome = _nome.text.trim();
    final email = _email.text.trim();
    final senha = _senha.text;

    final erroNome = nome.length < _tamanhoMinimoNome
        ? 'Informe o nome completo.'
        : null;
    final erroCpf = _cpfDigitos.length == 11
        ? null
        : 'Informe os 11 dígitos do CPF.';
    final erroParentesco = _parentesco == null ? 'Informe o parentesco.' : null;
    final erroEmail = email.isEmpty
        ? 'Informe o e-mail.'
        : (email.contains('@') && email.contains('.')
              ? null
              : 'Informe um e-mail válido.');
    final erroTelefone =
        _telefoneDigitos.length == 10 || _telefoneDigitos.length == 11
        ? null
        : 'Informe o telefone com DDD.';
    final erroSenha = senha.length < _tamanhoMinimoSenha
        ? 'A senha deve ter ao menos $_tamanhoMinimoSenha caracteres.'
        : null;
    final erroConfirmacao = _confirmacao.text.isEmpty
        ? 'Confirme a senha.'
        : (_confirmacao.text == senha ? null : 'As senhas não conferem.');

    setState(() {
      _erroNome = erroNome;
      _erroCpf = erroCpf;
      _erroParentesco = erroParentesco;
      _erroEmail = erroEmail;
      _erroTelefone = erroTelefone;
      _erroSenha = erroSenha;
      _erroConfirmacao = erroConfirmacao;
    });

    return erroNome == null &&
        erroCpf == null &&
        erroParentesco == null &&
        erroEmail == null &&
        erroTelefone == null &&
        erroSenha == null &&
        erroConfirmacao == null;
  }

  Future<void> _criarConta() async {
    if (_enviando || !_validar()) return;

    final servidor = widget.baseUrl ?? await widget.serverDiscovery();
    if (!mounted) return;

    if (servidor == null) {
      _toast(
        'Servidor não encontrado. Verifique se o Docker está em execução e se '
        'o aparelho está na mesma rede.',
      );
      return;
    }

    setState(() => _enviando = true);
    final api = AuthApi(baseUrl: servidor);
    try {
      final criada = await api.cadastro(
        nomeCompleto: _nome.text.trim(),
        cpf: _cpfDigitos,
        parentesco: _parentesco!,
        email: _email.text.trim(),
        telefone: _telefoneDigitos,
        senha: _senha.text,
      );

      if (!mounted) return;
      Navigator.of(context).pop(criada.email);
    } on ApiException catch (e) {
      if (!mounted) return;
      _toast(e.message);
    } catch (_) {
      // Falha de rede, timeout ou corpo fora do contrato esperado: mensagem
      // genérica preserva segurança e não expõe detalhes técnicos ao usuário.
      if (!mounted) return;
      _toast(
        'Não foi possível criar a conta. Verifique sua conexão e tente novamente.',
      );
    } finally {
      api.close();
      if (mounted) setState(() => _enviando = false);
    }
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
    final desabilitado = _enviando;

    return FScaffold(
      header: FHeader.nested(
        // Título à esquerda, logo após o botão de voltar.
        titleAlignment: .centerLeft,
        title: Text.rich(
          TextSpan(
            children: [
              const TextSpan(
                text: 'ImuniKids',
                style: TextStyle(color: ImuniColors.accent),
              ),
              TextSpan(
                text: ' - Criar conta',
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
        // App bar opaco (branco) + sombra suave, como o AppBar do Material:
        // sem a cor de fundo a barra some e sobra só o borrão da sombra.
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
                children: [
                  Text(
                    'Cadastro do responsável',
                    style: context.theme.typography.body.lg.copyWith(
                      color: ImuniColors.primaryDark,
                      fontWeight: .w600,
                    ),
                  ),
                  FTextField(
                    control: FTextFieldControl.managed(controller: _nome),
                    label: const Text('Nome completo'),
                    hint: 'Como consta no documento',
                    error: _erroNome != null ? Text(_erroNome!) : null,
                    enabled: !desabilitado,
                    textCapitalization: .words,
                    textInputAction: .next,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(_tamanhoMaximoNome),
                    ],
                  ),
                  FTextField(
                    control: FTextFieldControl.managed(controller: _cpf),
                    label: const Text('CPF'),
                    hint: '11 dígitos',
                    error: _erroCpf != null ? Text(_erroCpf!) : null,
                    enabled: !desabilitado,
                    keyboardType: TextInputType.number,
                    textInputAction: .next,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                  ),
                  FSelect<String>(
                    items: _parentescos,
                    control: FSelectControl.lifted(
                      value: _parentesco,
                      onChange: (value) => setState(() {
                        _parentesco = value;
                        _erroParentesco = null;
                      }),
                    ),
                    label: const Text('Parentesco'),
                    hint: 'Selecione o parentesco',
                    forceErrorText: _erroParentesco,
                    enabled: !desabilitado,
                  ),
                  FTextField.email(
                    control: FTextFieldControl.managed(controller: _email),
                    label: const Text('E-mail'),
                    hint: 'exemplo@email.com',
                    error: _erroEmail != null ? Text(_erroEmail!) : null,
                    enabled: !desabilitado,
                    textInputAction: .next,
                  ),
                  FTextField(
                    control: FTextFieldControl.managed(controller: _telefone),
                    label: const Text('Telefone'),
                    hint: 'DDD + número',
                    error: _erroTelefone != null ? Text(_erroTelefone!) : null,
                    enabled: !desabilitado,
                    keyboardType: TextInputType.phone,
                    textInputAction: .next,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                  ),
                  FTextField.password(
                    control: FTextFieldControl.managed(controller: _senha),
                    label: const Text('Senha'),
                    hint: 'Mínimo de $_tamanhoMinimoSenha caracteres',
                    error: _erroSenha != null ? Text(_erroSenha!) : null,
                    enabled: !desabilitado,
                    textInputAction: .next,
                    autofillHints: const [AutofillHints.newPassword],
                  ),
                  FTextField.password(
                    control: FTextFieldControl.managed(
                      controller: _confirmacao,
                    ),
                    label: const Text('Confirmar senha'),
                    hint: 'Repita a senha',
                    error: _erroConfirmacao != null
                        ? Text(_erroConfirmacao!)
                        : null,
                    enabled: !desabilitado,
                    autofillHints: const [AutofillHints.newPassword],
                    onSubmit: (_) => _criarConta(),
                  ),
                  const SizedBox(height: 8),
                  FButton(
                    onPress: _criarConta,
                    child: Text(_enviando ? 'Criando…' : 'Criar conta'),
                  ),
                  ImuniLink(
                    prefixo: 'Já tenho conta',
                    acao: 'Entrar',
                    onPress: () => Navigator.of(context).maybePop(),
                  ),
                  const Text(
                    'Acesso exclusivo do responsável legal pela criança.',
                    textAlign: .center,
                    style: TextStyle(
                      fontSize: 13,
                      color: ImuniColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
