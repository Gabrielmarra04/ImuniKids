import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/profissional_api.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/profissional_models.dart';
import '../../core/session/app_session.dart';
import '../../core/widgets/imuni_card.dart';
import '../painel/painel_screen.dart';
import '../primeiro_acesso/primeiro_acesso_screen.dart';

/// Tela de login do profissional de saúde.
///
/// Fluxo: CNS (15 dígitos) → `consulta-cns` → select de estabelecimento
/// (CNES) → senha → `login`. O backend revalida o vínculo CNS × CNES no
/// DATASUS durante o login.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _cns = TextEditingController();
  final TextEditingController _senha = TextEditingController();

  List<Vinculo> _vinculos = const [];
  String? _nome;
  String? _cnes;

  bool _consultando = false;
  bool _enviando = false;
  String? _erroCns;

  @override
  void dispose() {
    _cns.dispose();
    _senha.dispose();
    super.dispose();
  }

  List<Vinculo> get _vinculosAtivos => _vinculos
      .where((vinculo) => vinculo.ativo && vinculo.cnes != null)
      .toList();

  Future<void> _aoDigitarCns(TextEditingValue value) async {
    // O inputFormatter já limita a dígitos; normalizamos por segurança.
    final cns = value.text.replaceAll(RegExp(r'\D'), '');

    // Qualquer alteração invalida a consulta anterior e o fluxo seguinte.
    setState(() {
      _vinculos = const [];
      _nome = null;
      _cnes = null;
      _senha.clear();
      _erroCns = null;
    });

    if (cns.length != 15) return;

    setState(() => _consultando = true);
    final api = ProfissionalApi();
    try {
      final resultado = await api.consultarCns(cns);
      if (!mounted) return;

      setState(() {
        _nome = resultado.nome;
        _vinculos = resultado.vinculos;
        if (_vinculosAtivos.isEmpty) {
          _erroCns = 'Nenhum vínculo ativo encontrado para este CNS.';
        }
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _erroCns = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _erroCns = 'Não foi possível consultar o CNS. Tente novamente.',
      );
    } finally {
      api.close();
      if (mounted) setState(() => _consultando = false);
    }
  }

  Future<void> _entrar() async {
    final cns = _cns.text.replaceAll(RegExp(r'\D'), '');

    if (cns.length != 15) {
      _toast('Informe os 15 dígitos do CNS.');
      return;
    }
    if (_cnes == null) {
      _toast('Selecione o estabelecimento de saúde.');
      return;
    }
    if (_senha.text.isEmpty) {
      _toast('Informe a senha.');
      return;
    }

    setState(() => _enviando = true);
    final api = ProfissionalApi();
    try {
      final response = await api.login(
        cns: cns,
        cnes: _cnes!,
        senha: _senha.text,
      );

      // Persiste a sessão antes de navegar (fail-open: falha de persistência
      // não bloqueia o login, apenas força novo login na próxima abertura).
      try {
        await AppSession.save(response);
      } catch (_) {}

      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => PainelScreen(login: response)),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      _toast(e.message);
    } catch (_) {
      if (!mounted) return;
      _toast(
        'Não foi possível entrar. Verifique sua conexão e tente novamente.',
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

  /// Abre o cadastro de primeiro acesso e, ao voltar com um CNS cadastrado,
  /// pré-preenche o campo e dispara a consulta para agilizar o login.
  Future<void> _abrirPrimeiroAcesso() async {
    final cns = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const PrimeiroAcessoScreen()),
    );
    if (!mounted || cns == null) return;

    _cns.text = cns;
    showFToast(
      context: context,
      icon: const Icon(FLucideIcons.circleCheck),
      title: const Text('Acesso criado'),
      description: const Text('Conta criada. Informe sua senha para entrar.'),
    );
    await _aoDigitarCns(TextEditingValue(text: cns));
  }

  String _rotuloVinculo(Vinculo vinculo) {
    final estabelecimento = vinculo.estabelecimento ?? 'Estabelecimento';
    final local = [
      vinculo.municipio,
      vinculo.uf,
    ].where((parte) => parte != null && parte.isNotEmpty).join('/');
    return local.isEmpty
        ? '$estabelecimento (CNES ${vinculo.cnes})'
        : '$estabelecimento — $local (CNES ${vinculo.cnes})';
  }

  String get _descricaoCns {
    if (_consultando) return 'Consultando o DATASUS…';
    if (_nome != null) return 'Profissional: $_nome';
    return 'Digite os 15 dígitos do Cartão Nacional de Saúde.';
  }

  @override
  Widget build(BuildContext context) {
    final desabilitado = _consultando || _enviando;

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
                              spacing: 8,
                              children: [
                                Icon(
                                  FLucideIcons.stethoscope,
                                  color: context.theme.colors.primary,
                                ),
                                Text(
                                  'ImuniKids',
                                  style: context.theme.typography.display.xl2
                                      .copyWith(
                                        color: ImuniColors.accent,
                                        fontWeight: .w700,
                                        height: 1,
                                      ),
                                ),
                              ],
                            ),
                            const Text('Portal do profissional de saúde'),
                          ],
                        ),
                        ImuniCard(
                          child: Column(
                            spacing: 16,
                            crossAxisAlignment: .stretch,
                            children: [
                              FTextField(
                                control: FTextFieldControl.managed(
                                  controller: _cns,
                                  onChange: (value) => _aoDigitarCns(value),
                                ),
                                label: const Text('CNS'),
                                hint: '000000000000000',
                                description: Text(_descricaoCns),
                                error: _erroCns != null
                                    ? Text(_erroCns!)
                                    : null,
                                enabled: !desabilitado,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(15),
                                ],
                              ),
                              FSelect<String>(
                                items: {
                                  for (final vinculo in _vinculosAtivos)
                                    _rotuloVinculo(vinculo): vinculo.cnes!,
                                },
                                control: FSelectControl.lifted(
                                  value: _cnes,
                                  onChange: (value) =>
                                      setState(() => _cnes = value),
                                ),
                                label: const Text('Estabelecimento de saúde'),
                                hint: 'Selecione o estabelecimento',
                                description: const Text(
                                  'O CNES da unidade é validado no login.',
                                ),
                                enabled:
                                    _vinculosAtivos.isNotEmpty && !desabilitado,
                              ),
                              FTextField.password(
                                control: FTextFieldControl.managed(
                                  controller: _senha,
                                ),
                                label: const Text('Senha'),
                                hint: 'Sua senha',
                                description: Text(
                                  _cnes == null
                                      ? 'Selecione o estabelecimento para liberar a senha.'
                                      : 'Senha cadastrada no primeiro acesso.',
                                ),
                                enabled: _cnes != null && !desabilitado,
                                onSubmit: (_) => _entrar(),
                              ),
                              const SizedBox(height: 4),
                              FButton(
                                onPress: _entrar,
                                child: Text(_enviando ? 'Entrando…' : 'Entrar'),
                              ),
                              FButton(
                                variant: .ghost,
                                size: .sm,
                                onPress: _abrirPrimeiroAcesso,
                                child: const Text('Primeiro acesso'),
                              ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: context.theme.colors.muted,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: context.theme.colors.border,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    spacing: 6,
                                    crossAxisAlignment: .start,
                                    children: [
                                      Text(
                                        'Dados para teste',
                                        style: TextStyle(
                                          fontWeight: .w700,
                                          color: ImuniColors.primaryDark,
                                        ),
                                      ),
                                      SelectableText(
                                        'CNS: 700406463990141',
                                        style: TextStyle(
                                          color: context
                                              .theme
                                              .colors
                                              .mutedForeground,
                                        ),
                                      ),
                                      SelectableText(
                                        'Senha: Teste123',
                                        style: TextStyle(
                                          color: context
                                              .theme
                                              .colors
                                              .mutedForeground,
                                        ),
                                      ),
                                      SelectableText(
                                        'Digite o CNS, aguarde a consulta ao DATASUS, selecione o estabelecimento '
                                        '(ex.: SMART MED · CNES 4153391), informe a senha e entre. '
                                        'Recarregar a página mantém a sessão.',
                                        style: TextStyle(
                                          color: context
                                              .theme
                                              .colors
                                              .mutedForeground,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'Acesso restrito a profissionais de saúde vinculados ao SUS.',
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
          ),
        ),
      ),
    );
  }
}
