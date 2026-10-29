import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/profissional_api.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/profissional_models.dart';
import '../../core/widgets/imuni_card.dart';

/// Tela de primeiro acesso (cadastro) do profissional de saúde.
///
/// Fluxo: CNS (15 dígitos) → `consulta-cns` (valida o CNS no DATASUS) → senha →
/// `primeiro-acesso`.
///
/// A conta é do profissional (CNS) e vale para todos os estabelecimentos em que
/// ele atua, por isso o CNES não é pedido na tela. O backend continua exigindo
/// um CNES de vínculo ativo como conferência (ver
/// `AuthService.PrimeiroAcessoAsync`), então ele é extraído da consulta.
class PrimeiroAcessoScreen extends StatefulWidget {
  const PrimeiroAcessoScreen({super.key});

  @override
  State<PrimeiroAcessoScreen> createState() => _PrimeiroAcessoScreenState();
}

class _PrimeiroAcessoScreenState extends State<PrimeiroAcessoScreen> {
  /// Mesmo mínimo aceito pelo backend (`AuthService.TamanhoMinimoSenha`).
  static const int _tamanhoMinimoSenha = 6;

  final TextEditingController _cns = TextEditingController();
  final TextEditingController _senha = TextEditingController();
  final TextEditingController _confirmacao = TextEditingController();

  List<Vinculo> _vinculos = const [];
  String? _nome;

  bool _consultando = false;
  bool _enviando = false;
  String? _erroCns;

  @override
  void dispose() {
    _cns.dispose();
    _senha.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  List<Vinculo> get _vinculosAtivos =>
      _vinculos.where((vinculo) => vinculo.ativo && vinculo.cnes != null).toList();

  Future<void> _aoDigitarCns(TextEditingValue value) async {
    // O inputFormatter já limita a dígitos; normalizamos por segurança.
    final cns = value.text.replaceAll(RegExp(r'\D'), '');

    setState(() {
      _vinculos = const [];
      _nome = null;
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

  Future<void> _cadastrar() async {
    final cns = _cns.text.replaceAll(RegExp(r'\D'), '');

    if (cns.length != 15) {
      _toast('Informe os 15 dígitos do CNS.');
      return;
    }
    if (_vinculosAtivos.isEmpty) {
      _toast('Aguarde a validação do CNS antes de criar o acesso.');
      return;
    }
    if (_senha.text.length < _tamanhoMinimoSenha) {
      _toast('A senha deve ter ao menos $_tamanhoMinimoSenha caracteres.');
      return;
    }
    if (_senha.text != _confirmacao.text) {
      _toast('As senhas não conferem.');
      return;
    }

    setState(() => _enviando = true);
    final api = ProfissionalApi();
    try {
      // O CNES não é escolhido pelo profissional: a conta é do CNS. Enviamos o
      // primeiro vínculo ativo apenas porque o backend valida o par CNS × CNES
      // no DATASUS antes de gravar (o CNES não é persistido).
      await api.primeiroAcesso(
        cns: cns,
        cnes: _vinculosAtivos.first.cnes!,
        senha: _senha.text,
      );

      if (!mounted) return;
      Navigator.of(context).pop(cns);
    } on ApiException catch (e) {
      if (!mounted) return;
      // 409: conta já existe — o caminho é o login, não o cadastro.
      _toast(e.message);
    } catch (_) {
      if (!mounted) return;
      _toast('Não foi possível criar o acesso. Verifique sua conexão e tente novamente.');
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

  String get _descricaoCns {
    if (_consultando) return 'Validando o CNS no DATASUS…';
    if (_nome != null) return 'Profissional: $_nome';
    return 'O CNS é validado no DATASUS antes de criar a conta.';
  }

  @override
  Widget build(BuildContext context) {
    final desabilitado = _consultando || _enviando;
    final podeEditarSenha = _vinculosAtivos.isNotEmpty && !desabilitado;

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
                                const Icon(FLucideIcons.stethoscope, color: ImuniColors.primary),
                                Text(
                                  'ImuniKids',
                                  style: context.theme.typography.display.xl2.copyWith(
                                    color: ImuniColors.accent,
                                    fontWeight: .w700,
                                    height: 1,
                                  ),
                                ),
                              ],
                            ),
                            const Text('Primeiro acesso do profissional'),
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
                                error: _erroCns != null ? Text(_erroCns!) : null,
                                enabled: !desabilitado,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(15),
                                ],
                              ),
                              FTextField.password(
                                control: FTextFieldControl.managed(controller: _senha),
                                label: const Text('Senha'),
                                hint: 'Mínimo de $_tamanhoMinimoSenha caracteres',
                                description: const Text(
                                  'A mesma senha vale para todos os estabelecimentos.',
                                ),
                                enabled: podeEditarSenha,
                              ),
                              FTextField.password(
                                control: FTextFieldControl.managed(controller: _confirmacao),
                                label: const Text('Confirmar senha'),
                                hint: 'Repita a senha',
                                enabled: podeEditarSenha,
                                onSubmit: (_) => _cadastrar(),
                              ),
                              FButton(
                                onPress: _cadastrar,
                                child: Text(_enviando ? 'Criando…' : 'Criar acesso'),
                              ),
                            ],
                          ),
                        ),
                        FButton(
                          variant: .ghost,
                          size: .sm,
                          onPress: () => Navigator.of(context).maybePop(),
                          child: const Text('Voltar para o login'),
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
