import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';

/// Troca de senha do responsável já logado, aberta pela tela "Meu perfil".

class AlterarSenhaScreen extends StatefulWidget {
  const AlterarSenhaScreen({
    super.key,
    required this.alterar,
    required this.onSessaoExpirada,
  });

  final Future<void> Function(String senhaAtual, String novaSenha) alterar;

  final Future<void> Function() onSessaoExpirada;

  @override
  State<AlterarSenhaScreen> createState() => _AlterarSenhaScreenState();
}

class _AlterarSenhaScreenState extends State<AlterarSenhaScreen> {
  static const int _tamanhoMinimoSenha = 6;

  final TextEditingController _senhaAtual = TextEditingController();
  final TextEditingController _novaSenha = TextEditingController();
  final TextEditingController _confirmacao = TextEditingController();

  bool _enviando = false;

  String? _erroSenhaAtual;
  String? _erroNovaSenha;
  String? _erroConfirmacao;

  @override
  void dispose() {
    _senhaAtual.dispose();
    _novaSenha.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  bool _validar() {
    final novaSenha = _novaSenha.text;

    final erroSenhaAtual = _senhaAtual.text.isEmpty
        ? 'Informe a senha atual.'
        : null;
    final erroNovaSenha = novaSenha.trim().length < _tamanhoMinimoSenha
        ? 'A senha deve ter ao menos $_tamanhoMinimoSenha caracteres.'
        : null;
    final erroConfirmacao = _confirmacao.text.isEmpty
        ? 'Confirme a nova senha.'
        : (_confirmacao.text == novaSenha ? null : 'As senhas não conferem.');

    setState(() {
      _erroSenhaAtual = erroSenhaAtual;
      _erroNovaSenha = erroNovaSenha;
      _erroConfirmacao = erroConfirmacao;
    });

    return erroSenhaAtual == null &&
        erroNovaSenha == null &&
        erroConfirmacao == null;
  }

  Future<void> _salvar() async {
    if (_enviando || !_validar()) return;

    setState(() => _enviando = true);
    try {
      await widget.alterar(_senhaAtual.text, _novaSenha.text);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await widget.onSessaoExpirada();
        return;
      }
      if (e.errorCode == 'SENHA_ATUAL_INCORRETA') {
        setState(() => _erroSenhaAtual = e.message);
        return;
      }
      _toast(e.message);
    } catch (_) {
      if (!mounted) return;
      _toast('Não foi possível conectar ao servidor. Tente novamente.');
    } finally {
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
    return FScaffold(
      header: FHeader.nested(
        title: const Text('Alterar senha'),
        prefixes: [
          FHeaderAction.back(onPress: () => Navigator.of(context).maybePop()),
        ],
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: .stretch,
                spacing: 16,
                children: [
                  FTextField.password(
                    control: FTextFieldControl.managed(controller: _senhaAtual),
                    label: const Text('Senha atual'),
                    error: _erroSenhaAtual != null
                        ? Text(_erroSenhaAtual!)
                        : null,
                    enabled: !_enviando,
                    textInputAction: .next,
                    autofillHints: const [AutofillHints.password],
                  ),
                  FTextField.password(
                    control: FTextFieldControl.managed(controller: _novaSenha),
                    label: const Text('Nova senha'),
                    hint: 'Mínimo de $_tamanhoMinimoSenha caracteres',
                    error: _erroNovaSenha != null
                        ? Text(_erroNovaSenha!)
                        : null,
                    enabled: !_enviando,
                    textInputAction: .next,
                    autofillHints: const [AutofillHints.newPassword],
                  ),
                  FTextField.password(
                    control: FTextFieldControl.managed(
                      controller: _confirmacao,
                    ),
                    label: const Text('Confirmar nova senha'),
                    hint: 'Repita a nova senha',
                    error: _erroConfirmacao != null
                        ? Text(_erroConfirmacao!)
                        : null,
                    enabled: !_enviando,
                    autofillHints: const [AutofillHints.newPassword],
                    onSubmit: (_) => _salvar(),
                  ),
                  const SizedBox(height: 8),
                  FButton(
                    onPress: _salvar,
                    child: Text(_enviando ? 'Salvando…' : 'Alterar senha'),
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
