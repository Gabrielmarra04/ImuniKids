import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/profissional_models.dart';
import '../../core/session/app_session.dart';
import '../../core/widgets/imuni_button.dart';
import '../../core/widgets/imuni_card.dart';
import 'campanha_api.dart';
import 'campanha_models.dart';

class AlertasCampanhaScreen extends StatefulWidget {
  const AlertasCampanhaScreen({super.key, required this.login, this.api});

  final LoginResponse login;
  final CampanhaApi? api;

  @override
  State<AlertasCampanhaScreen> createState() => _AlertasCampanhaScreenState();
}

class _AlertasCampanhaScreenState extends State<AlertasCampanhaScreen> {
  late final CampanhaApi _api;
  late final ClaimsProfissional? _claims;

  final _formKey = GlobalKey<FormState>();
  final _campanhaCtrl = TextEditingController();
  final _mensagemCtrl = TextEditingController();

  FaixaEtaria _faixaEtaria = FaixaEtaria.opcoes.first;
  CanalCampanha _canal = CanalCampanha.todos;
  DateTime _dataEnvio = DateTime.now();

  bool _enviando = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _claims = ClaimsProfissional.fromToken(widget.login.token);
    _api = widget.api ?? CampanhaApi(token: widget.login.token);
  }

  @override
  void dispose() {
    _campanhaCtrl.dispose();
    _mensagemCtrl.dispose();
    _api.close();
    super.dispose();
  }

  Future<void> _selecionarData() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dataEnvio,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('pt', 'BR'),
    );
    if (picked != null && mounted) {
      setState(() => _dataEnvio = picked);
    }
  }

  Future<void> _enviar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _enviando = true;
      _erro = null;
    });

    try {
      final resposta = await _api.enviarAlerta(
        campanhaVacina: _campanhaCtrl.text.trim(),
        faixaEtariaAlvo: _faixaEtaria.valor,
        dataEnvio: _dataEnvio,
        canal: _canal.valor,
        mensagem: _mensagemCtrl.text.trim(),
      );

      if (!mounted) return;

      final count = resposta.responsaveisNotificadosCount;
      showFToast(
        context: context,
        icon: const Icon(FLucideIcons.circleCheck),
        title: const Text('Alerta enviado'),
        description: Text(
          count > 0
              ? 'Alerta enviado para $count ${count == 1 ? 'responsável' : 'responsáveis'}.'
              : 'Alerta criado com sucesso.',
        ),
      );

      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        Navigator.of(context).maybePop();
        return;
      }
      setState(() => _erro = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _erro = 'Não foi possível enviar o alerta. Verifique sua conexão e tente novamente.',
      );
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: ImuniColors.primary,
        title: const Text(
          'Alertas de campanha',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: ImuniCard(
              titulo: 'Gerar alerta de campanha de vacinação',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Envie um aviso para os responsáveis das crianças elegíveis.',
                    style: TextStyle(
                      fontSize: 13,
                      color: ImuniColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _campo(
                                rotulo: 'Campanha / Vacina',
                                child: TextFormField(
                                  controller: _campanhaCtrl,
                                  decoration: _decoracao(
                                    hint: 'Ex.: Multivacinação – Sarampo',
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().length < 3)
                                      ? 'Mínimo 3 caracteres'
                                      : null,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _campo(
                                rotulo: 'Faixa etária alvo',
                                child: _dropdownFaixa(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _campo(
                                rotulo: 'Data de envio',
                                child: InkWell(
                                  onTap: _selecionarData,
                                  child: InputDecorator(
                                    decoration: _decoracao(),
                                    child: Text(
                                      '${_dataEnvio.day.toString().padLeft(2, '0')}/'
                                      '${_dataEnvio.month.toString().padLeft(2, '0')}/'
                                      '${_dataEnvio.year}',
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _campo(
                                rotulo: 'Unidade(s)',
                                child: InputDecorator(
                                  decoration: _decoracao(),
                                  child: Text(
                                    _claims?.estabelecimento ?? '–',
                                    style: const TextStyle(
                                      color: ImuniColors.textMuted,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        _campo(rotulo: 'Canal', child: _seletorCanal()),
                        const SizedBox(height: 16),

                        _campo(
                          rotulo: 'Mensagem',
                          child: TextFormField(
                            controller: _mensagemCtrl,
                            maxLines: 3,
                            decoration: _decoracao(
                              hint: 'Ex.: A caderneta de vacinação do seu filho(a) indica uma dose pendente.',
                            ),
                            validator: (v) =>
                                (v == null || v.trim().length < 10)
                                ? 'Mínimo 10 caracteres'
                                : null,
                          ),
                        ),
                        if (_erro != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _erro!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ],
                        const SizedBox(height: 24),

                        Row(
                          children: [
                            ImuniButton(
                              texto: _enviando ? 'Enviando…' : 'Enviar alerta',
                              onPressed: _enviando ? null : _enviar,
                            ),
                            const SizedBox(width: 12),
                            ImuniButton(
                              texto: 'Retornar',
                              principal: false,
                              onPressed: _enviando
                                  ? null
                                  : () => Navigator.of(context).maybePop(),
                            ),
                          ],
                        ),
                      ],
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

  Widget _dropdownFaixa() {
    return DropdownButtonFormField<FaixaEtaria>(
  initialValue: _faixaEtaria,
      decoration: _decoracao(),
      items: FaixaEtaria.opcoes
          .map((f) => DropdownMenuItem(value: f, child: Text(f.rotulo)))
          .toList(),
      onChanged: (v) {
        if (v != null) setState(() => _faixaEtaria = v);
      },
    );
  }

  Widget _seletorCanal() {
    return Row(
      children: CanalCampanha.values.map((canal) {
        final selecionado = _canal == canal;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Material(
            color: selecionado ? ImuniColors.primary : ImuniColors.card,
            borderRadius: BorderRadius.circular(6),
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => setState(() => _canal = canal),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: selecionado
                        ? ImuniColors.primary
                        : ImuniColors.border,
                  ),
                ),
                child: Text(
                  canal.rotulo,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selecionado
                        ? ImuniColors.primaryForeground
                        : ImuniColors.primaryDark,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _campo({required String rotulo, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          rotulo,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: ImuniColors.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  InputDecoration _decoracao({String? hint}) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: ImuniColors.background,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: ImuniColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: ImuniColors.border),
    ),
  );
}
