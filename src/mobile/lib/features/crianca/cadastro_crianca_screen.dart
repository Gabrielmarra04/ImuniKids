import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/crianca_models.dart';

/// Dados que abrem a tela de cadastro em modo de **visualização/edição**.
///
/// A home só conhece nome e data de nascimento (`CriancaResumoHomeDto`). CPF,
/// sexo e alergia ficam opcionais: quando o membro responsável pela
/// funcionalidade ligar o `GET /api/v1/crianca/{criancaId}`, basta preencher
/// aqui os campos que a API devolver.
class CriancaFormInicial {
  const CriancaFormInicial({
    required this.id,
    required this.nomeCompleto,
    required this.dataNascimento,
    this.sexo,
    this.cpf = '',
    this.alergia = '',
  });

  /// Identificador da criança (`_id` do MongoDB).
  final String id;

  final String nomeCompleto;

  /// Data no formato `AAAA-MM-DD`, como o backend envia.
  final String dataNascimento;

  /// `feminino` ou `masculino` (valores do contrato do backend).
  final String? sexo;

  final String cpf;

  final String alergia;
}

/// Envia o formulário para a API; a implementação vem da Home (`CriancaApi`).
typedef SalvarCrianca = Future<void> Function(DadosCriancaForm dados);

/// RF-102 (mobile): tela "Cadastro - Nova criança", conforme o wireframe.
///
/// A mesma tela atende os dois fluxos:
/// * **nova criança** ([crianca] nulo): `POST /api/v1/crianca/cadastro`;
/// * **editar** ([crianca] preenchido): `PUT /api/v1/crianca/{criancaId}`.
///
/// A chamada HTTP fica em [onSalvar], fornecida pela Home (`CriancaApi`), que
/// também trata a sessão expirada. Sem [onSalvar] a tela funciona apenas como
/// UI (útil nos testes de layout).
class CadastroCriancaScreen extends StatefulWidget {
  const CadastroCriancaScreen({
    super.key,
    this.crianca,
    this.onSalvar,
    this.onContinuar,
    this.onCancelar,
    this.onSelecionarFoto,
    this.onSelecionarAnexo,
  });

  /// Dados da criança para o modo de visualização/edição. `null` = nova criança.
  final CriancaFormInicial? crianca;

  /// Envia o formulário para a API (cadastro ou edição).
  final SalvarCrianca? onSalvar;

  /// Ação alternativa do botão "Continuar"/"Salvar" quando não há [onSalvar].
  final VoidCallback? onContinuar;

  /// Ação do botão Voltar do app bar. Sem callback, volta para a tela anterior.
  final VoidCallback? onCancelar;

  /// Ação do círculo "Foto" (selecionar imagem da criança).
  final VoidCallback? onSelecionarFoto;

  /// Ação do item de anexo (carteirinha, pezinho, orelhinha, ...).
  final VoidCallback? onSelecionarAnexo;

  @override
  State<CadastroCriancaScreen> createState() => _CadastroCriancaScreenState();
}

class _CadastroCriancaScreenState extends State<CadastroCriancaScreen> {
  /// Valores aceitos em `sexo` pelo backend (`feminino`/`masculino`).
  static const Map<String, String> _sexos = {
    'Feminino': 'feminino',
    'Masculino': 'masculino',
  };

  final TextEditingController _nome = TextEditingController();
  final TextEditingController _nascimento = TextEditingController();
  final TextEditingController _cpf = TextEditingController();
  final TextEditingController _alergia = TextEditingController();

  /// Sexo escolhido no `FSelect` (valor já normalizado para o backend).
  String? _sexo;

  bool _salvando = false;

  String? _erroNome;
  String? _erroNascimento;
  String? _erroSexo;
  String? _erroCpf;
  String? _erroAlergia;
  String? _erroGeral;

  /// Controla o degradê do topo (aparece só quando o formulário rola).
  final ScrollController _scroll = ScrollController();
  bool _rolado = false;

  void _aoRolar() {
    final rolado = _scroll.offset > 0;
    if (rolado != _rolado && mounted) setState(() => _rolado = rolado);
  }

  bool get _editando => widget.crianca != null;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_aoRolar);

    final crianca = widget.crianca;
    if (crianca == null) return;

    _nome.text = crianca.nomeCompleto;
    _nascimento.text = _dataParaExibicao(crianca.dataNascimento);
    _cpf.text = crianca.cpf.replaceAll(RegExp(r'\D'), '');
    _alergia.text = crianca.alergia;
    final sexo = crianca.sexo?.toLowerCase();
    _sexo = _sexos.containsValue(sexo) ? sexo : null;
  }

  @override
  void dispose() {
    _scroll.removeListener(_aoRolar);
    _scroll.dispose();
    _nome.dispose();
    _nascimento.dispose();
    _cpf.dispose();
    _alergia.dispose();
    super.dispose();
  }

  /// `AAAA-MM-DD` (contrato do backend) → `DD/MM/AAAA` (exibição no campo).
  static String _dataParaExibicao(String data) {
    final partes = data.split('-');
    if (partes.length != 3) return data;
    return '${partes[2]}/${partes[1]}/${partes[0]}';
  }

  /// Valida o que dá para validar no cliente e monta o payload do backend.
  /// O dígito verificador do CPF e a unicidade continuam no servidor.
  DadosCriancaForm? _validar() {
    final nome = _nome.text.trim();
    final nascimento = _dataConvertida();
    final cpf = _cpf.text.replaceAll(RegExp(r'\D'), '');
    final alergia = _alergia.text.trim();

    final erroNome = nome.length < 3
        ? 'Informe o nome completo (mínimo de 3 caracteres).'
        : nome.length > 120
        ? 'O nome deve ter no máximo 120 caracteres.'
        : null;
    final erroNascimento = nascimento == null
        ? 'Informe uma data válida (DD/MM/AAAA).'
        : _dataFutura(nascimento)
        ? 'A data de nascimento não pode ser futura.'
        : null;
    final erroSexo = _sexo == null ? 'Selecione o sexo.' : null;
    final erroCpf = cpf.length == 11 ? null : 'Informe os 11 dígitos do CPF.';
    final erroAlergia = alergia.length > 200
        ? 'A alergia deve ter no máximo 200 caracteres.'
        : null;

    setState(() {
      _erroNome = erroNome;
      _erroNascimento = erroNascimento;
      _erroSexo = erroSexo;
      _erroCpf = erroCpf;
      _erroAlergia = erroAlergia;
      _erroGeral = null;
    });

    if (erroNome != null ||
        erroNascimento != null ||
        erroSexo != null ||
        erroCpf != null ||
        erroAlergia != null) {
      return null;
    }

    return DadosCriancaForm(
      nomeCompleto: nome,
      dataNascimento: _dataIso(nascimento!),
      sexo: _sexo!,
      cpf: cpf,
      alergia: alergia.isEmpty ? null : alergia,
    );
  }

  /// `DD/MM/AAAA` digitado → [DateTime], aceitando apenas datas reais.
  DateTime? _dataConvertida() {
    final partes = _nascimento.text.trim().split('/');
    if (partes.length != 3) return null;

    final dia = int.tryParse(partes[0]);
    final mes = int.tryParse(partes[1]);
    final ano = int.tryParse(partes[2]);
    if (dia == null || mes == null || ano == null || ano < 1900) return null;

    final data = DateTime(ano, mes, dia);
    final valida = data.day == dia && data.month == mes && data.year == ano;
    return valida ? data : null;
  }

  static bool _dataFutura(DateTime data) {
    final hoje = DateTime.now();
    return data.isAfter(DateTime(hoje.year, hoje.month, hoje.day));
  }

  static String _dataIso(DateTime data) =>
      '${data.year.toString().padLeft(4, '0')}-'
      '${data.month.toString().padLeft(2, '0')}-'
      '${data.day.toString().padLeft(2, '0')}';

  Future<void> _continuar() async {
    if (_salvando) return;

    final dados = _validar();
    if (dados == null) return;

    final salvar = widget.onSalvar;
    if (salvar == null) {
      widget.onContinuar?.call();
      return;
    }

    setState(() => _salvando = true);
    final navigator = Navigator.of(context);

    try {
      await salvar(dados);
      if (!mounted) return;
      navigator.pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.errorCode == 'CPF_INVALIDO' || e.statusCode == 409) {
          _erroCpf = e.message;
        } else {
          _erroGeral = e.message;
        }
      });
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

  void _cancelar() {
    final callback = widget.onCancelar;
    if (callback != null) {
      callback();
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: FHeader.nested(
        // Título à esquerda, logo após o botão de voltar (wireframe).
        titleAlignment: .centerLeft,
        title: Text(
          _editando ? 'Cadastro - Editar criança' : 'Cadastro - Nova criança',
          style: TextStyle(
            color: context.theme.colors.primary,
            fontSize: 18,
            fontWeight: .w700,
          ),
        ),
        prefixes: [
          FHeaderAction(
            icon: const Icon(FLucideIcons.arrowLeft, size: 28),
            onPress: _cancelar,
            semanticsLabel: 'Voltar',
          ),
        ],
        // App bar opaco (branco) + sombra suave, igual à tela de cadastro
        // do responsável.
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
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.all(5),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    spacing: 16,
                    children: [
                      _Foto(onPress: widget.onSelecionarFoto),
                      FTextField(
                        control: FTextFieldControl.managed(controller: _nome),
                        label: const Text('Nome completo'),
                        hint: 'Como consta no documento',
                        textCapitalization: .words,
                        textInputAction: .next,
                        error: _erroNome != null ? Text(_erroNome!) : null,
                        enabled: !_salvando,
                      ),
                      Row(
                        crossAxisAlignment: .start,
                        children: [
                          Expanded(
                            child: FTextField(
                              control: FTextFieldControl.managed(
                                controller: _nascimento,
                              ),
                              label: const Text('Data de Nascimento'),
                              hint: 'DD/MM/AAAA',
                              keyboardType: .datetime,
                              textInputAction: .next,
                              error: _erroNascimento != null
                                  ? Text(_erroNascimento!)
                                  : null,
                              enabled: !_salvando,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FSelect<String>(
                              items: _sexos,
                              control: FSelectControl.lifted(
                                value: _sexo,
                                onChange: (value) =>
                                    setState(() => _sexo = value),
                              ),
                              label: const Text('Sexo'),
                              hint: 'Selecione',
                              forceErrorText: _erroSexo,
                              enabled: !_salvando,
                            ),
                          ),
                        ],
                      ),
                      FTextField(
                        control: FTextFieldControl.managed(controller: _cpf),
                        label: const Text('CPF'),
                        hint: '11 dígitos',
                        keyboardType: .number,
                        textInputAction: .next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(11),
                        ],
                        error: _erroCpf != null ? Text(_erroCpf!) : null,
                        enabled: !_salvando,
                      ),
                      FTextField(
                        control: FTextFieldControl.managed(
                          controller: _alergia,
                        ),
                        label: const Text('Alergia'),
                        hint: 'Opcional',
                        textInputAction: .done,
                        error: _erroAlergia != null
                            ? Text(_erroAlergia!)
                            : null,
                        enabled: !_salvando,
                      ),
                      _Anexo(onPress: widget.onSelecionarAnexo),
                      if (_erroGeral != null)
                        Text(
                          _erroGeral!,
                          style: context.theme.typography.body.sm.copyWith(
                            color: context.theme.colors.error,
                          ),
                        ),
                      FButton(
                        onPress: _salvando ? null : _continuar,
                        child: Text(
                          _salvando
                              ? 'Salvando…'
                              : (_editando ? 'Salvar' : 'Continuar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Degradê ativo só durante a rolagem: o conteúdo some suavemente
            // antes de encostar no appbar (evita o topo da foto "cortado").
            if (_rolado)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 20,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          ImuniColors.card,
                          ImuniColors.card.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            // Sombra do appbar por cima do conteúdo: o FScaffold pinta o header
            // antes do child, então a sombra do FHeader seria coberta pelo que
            // rola. Este degradê replica a sombra na área de conteúdo.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 6,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: const [Color(0x1F000000), Color(0x00000000)],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Círculo com a foto da criança (placeholder do wireframe).
class _Foto extends StatelessWidget {
  const _Foto({this.onPress});

  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Center(
        child: Semantics(
          button: true,
          label: 'Foto da criança',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: onPress,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 120,
              height: 120,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ImuniColors.card,
                border: Border.all(color: ImuniColors.border, width: 1.5),
              ),
              child: const Text(
                'Foto',
                style: TextStyle(fontSize: 14, color: ImuniColors.textMuted),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Seção de anexos usando `FTileGroup`/`FTile`/`FAvatar` do Forui.
///
/// Mantém a lista de documentos do wireframe (carteirinha, pezinho,
/// orelhinha, olhinho, coraçãozinho, linguinha) em um item tocável, com
/// estados de hover/pressed e semântica prontos do componente.
class _Anexo extends StatelessWidget {
  const _Anexo({this.onPress});

  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Column(
      crossAxisAlignment: .start,
      spacing: 8,
      children: [
        Text(
          'Anexos',
          style: theme.typography.body.sm.copyWith(
            color: ImuniColors.primaryDark,
            fontWeight: .w600,
          ),
        ),
        FTileGroup(
          children: [
            FTile(
              prefix: FAvatar.raw(
                size: 40,
                child: Icon(
                  FLucideIcons.cloudUpload,
                  size: 20,
                  color: theme.colors.primary,
                ),
              ),
              title: const Text('Anexar documento'),
              subtitle: const Text('Carteirinha e exames do bebê'),
              suffix: Icon(
                FLucideIcons.upload,
                size: 18,
                color: theme.colors.mutedForeground,
              ),
              onPress: onPress,
            ),
          ],
        ),
        Text(
          'Carteirinha física, pezinho, orelhinha, olhinho, coraçãozinho, '
          'linguinha. Aceita PDF ou imagem.',
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
      ],
    );
  }
}
