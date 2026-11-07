import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/acesso_negado.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/crianca_api.dart';
import '../../core/api/vacinacao_api.dart';
import '../../core/config/brand_colors.dart';
import '../../core/config/calendario_vacinal.dart';
import '../../core/layout/layout_base.dart';
import '../../core/models/profissional_models.dart';
import '../../core/models/vacinacao_models.dart';
import '../../core/session/app_session.dart';
import '../../core/widgets/imuni_button.dart';
import '../../core/widgets/imuni_card.dart';
import '../../core/widgets/status_badge.dart';
import '../acesso_crianca/acesso_crianca_screen.dart';
import '../login/encerrar_sessao.dart';
import 'situacao_calendario.dart';

// Tela 8: registro de vacinação (RF-103) com calendário e próxima dose (RF-105)
class RegistroVacinacaoScreen extends StatefulWidget {
  const RegistroVacinacaoScreen({
    super.key,
    required this.login,
    required this.criancaId,
    required this.nomeCrianca,
    this.api,
    this.criancaApi,
  });

  final LoginResponse login;
  final String criancaId;
  final String nomeCrianca;
  final VacinacaoApi? api;
  final CriancaApi? criancaApi;

  @override
  State<RegistroVacinacaoScreen> createState() =>
      _RegistroVacinacaoScreenState();
}

class _RegistroVacinacaoScreenState extends State<RegistroVacinacaoScreen> {
  late final VacinacaoApi _api;
  late final CriancaApi _criancaApi;
  final _lote = TextEditingController();
  final _chaveFormulario = GlobalKey();

  bool _carregando = true;
  String? _erroHistorico;
  List<Vacinacao> _historico = const [];

  // vem do cadastro da criança; sem ela não dá para calcular as próximas doses
  DateTime? _nascimento;

  String? _vacina;
  String? _dose;
  DateTime _dataAplicacao = DateTime.now();
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? VacinacaoApi(token: widget.login.token);
    _criancaApi = widget.criancaApi ?? CriancaApi(token: widget.login.token);
    _carregar();
  }

  @override
  void dispose() {
    _lote.dispose();
    _api.close();
    _criancaApi.close();
    super.dispose();
  }

  // calendário da criança, com o histórico que veio da API
  List<ItemCalendario> get _calendario => montarCalendario(
    nascimento: _nascimento ?? DateTime.now(),
    historico: _historico,
  );

  List<DoseCalendario> get _dosesDaVacina {
    for (final v in calendarioVacinal) {
      if (v.nome == _vacina) return v.doses;
    }
    return const [];
  }

  // a data de nascimento vem do cadastro da criança; se falhar, segue sem ela
  Future<DateTime?> _buscarNascimento() async {
    if (_nascimento != null) return _nascimento;
    try {
      final crianca = await _criancaApi.obter(widget.criancaId);
      return crianca.dataNascimento;
    } catch (_) {
      return null;
    }
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erroHistorico = null;
    });
    try {
      final lista = await _api.listar(widget.criancaId);
      final nascimento = await _buscarNascimento();
      if (!mounted) return;
      setState(() {
        _historico = lista;
        _nascimento = nascimento;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (await _tratarErroGeral(e)) return;
      setState(() => _erroHistorico = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _erroHistorico =
            'Não foi possível carregar o calendário. Tente novamente.',
      );
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  // 401 volta pro login, 403 volta pra tela anterior
  Future<bool> _tratarErroGeral(ApiException e) async {
    if (e.statusCode == 401) {
      _toast('Sua sessão expirou. Entre novamente.');
      await encerrarSessao(Navigator.of(context));
      return true;
    }
    if (e.ehAcessoNegado) {
      _toast(e.mensagemAcessoNegado);
      Navigator.of(context).pop();
      return true;
    }
    return false;
  }

  // preenche o formulário e sobe a tela até ele
  void _preencher(ItemCalendario i) {
    setState(() {
      _vacina = i.vacina;
      _dose = i.dose;
    });
    final contexto = _chaveFormulario.currentContext;
    if (contexto != null) {
      Scrollable.ensureVisible(
        contexto,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  bool _jaAplicada(String vacina, String dose) => _calendario.any(
    (i) =>
        i.vacina == vacina &&
        i.dose == dose &&
        i.status == StatusDose.aplicada,
  );

  Future<void> _escolherData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: _dataAplicacao,
      firstDate: _nascimento ?? DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (data != null && mounted) setState(() => _dataAplicacao = data);
  }

  Future<void> _salvar() async {
    if (_salvando) return;
    final vacina = _vacina;
    final dose = _dose;
    final lote = _lote.text.trim();

    if (vacina == null || dose == null) {
      _toast('Escolha a vacina e a dose.');
      return;
    }
    if (lote.isEmpty) {
      _toast('Informe o lote.');
      return;
    }
    if (_dataAplicacao.isAfter(DateTime.now())) {
      _toast('A data de aplicação não pode ser no futuro.');
      return;
    }
    if (_jaAplicada(vacina, dose)) {
      _toast('Essa dose já está registrada para a criança.');
      return;
    }

    setState(() => _salvando = true);
    try {
      await _api.registrar(
        widget.criancaId,
        vacina: vacina,
        dataAplicacao: _dataAplicacao,
        lote: lote,
        dose: dose,
      );
      if (!mounted) return;
      _toast('Vacina registrada com sucesso.', titulo: 'Pronto', sucesso: true);
      setState(() {
        _vacina = null;
        _dose = null;
        _dataAplicacao = DateTime.now();
      });
      _lote.clear();
      await _carregar();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (await _tratarErroGeral(e)) return;
      _toast(
        e.errorCode == 'CRIANCA_NAO_ENCONTRADA'
            ? 'Criança não encontrada.'
            : e.message,
      );
    } catch (_) {
      if (!mounted) return;
      _toast('Não foi possível registrar a vacina. Tente novamente.');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  void _toast(
    String mensagem, {
    String titulo = 'Atenção',
    bool sucesso = false,
  }) {
    showFToast(
      context: context,
      icon: Icon(sucesso ? Icons.check_circle_outline : FLucideIcons.circleAlert),
      title: Text(titulo),
      description: Text(mensagem),
    );
  }

  @override
  Widget build(BuildContext context) {
    final claims = ClaimsProfissional.fromToken(widget.login.token);

    return LayoutBase(
      nomeUsuario: claims?.nome ?? 'Profissional',
      aoBuscar: (cpf) =>
          AcessoCriancaScreen.abrir(context, login: widget.login, cpf: cpf),
      aoAbrirPerfil: () {},
      aoSair: () => encerrarSessao(Navigator.of(context)),
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Voltar'),
          ),
          _cardCrianca(),
          KeyedSubtree(
            key: _chaveFormulario,
            child: _cardFormulario(claims),
          ),
          _cardCalendario(),
        ],
      ),
    );
  }

  Widget _cardCrianca() {
    final nascimento = _nascimento;
    return ImuniCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.nomeCrianca,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: ImuniColors.primaryDark,
                  ),
                ),
                if (nascimento != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${_idade(nascimento)} · Nascimento: ${_data(nascimento)}',
                    style: const TextStyle(color: ImuniColors.textMuted),
                  ),
                ],
              ],
            ),
          ),
          const StatusBadge(texto: 'Autorizado'),
        ],
      ),
    );
  }

  Widget _cardCalendario() {
    final Widget conteudo;
    if (_carregando) {
      conteudo = const Row(
        spacing: 12,
        children: [
          SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          Text('Carregando o calendário…'),
        ],
      );
    } else if (_erroHistorico != null) {
      conteudo = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(_erroHistorico!),
          ImuniButton(texto: 'Tentar novamente', onPressed: _carregar),
        ],
      );
    } else {
      final calendario = _calendario;
      final semNascimento = _nascimento == null;
      final List<ItemCalendario> itens;
      if (semNascimento) {
        // sem a data de nascimento, só dá para mostrar o que já foi aplicado
        itens = [
          for (final i in calendario)
            if (i.status == StatusDose.aplicada) i,
        ];
      } else {
        final primeiraPendente = calendario
            .where((i) => i.status == StatusDose.pendente)
            .firstOrNull;
        // mostra as aplicadas, as atrasadas e só a próxima que vai chegar
        itens = [
          for (final i in calendario)
            if (i.status != StatusDose.pendente || i == primeiraPendente) i,
        ];
      }
      conteudo = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (itens.isEmpty) const Text('Nenhuma dose registrada ainda.'),
          for (final i in itens) ...[
            _linhaCalendario(i),
            const Divider(height: 1),
          ],
          const SizedBox(height: 8),
          Text(
            semNascimento
                ? 'Não foi possível obter a data de nascimento, por isso não dá para calcular as próximas doses.'
                : 'Toque numa dose em atraso ou prevista para preencher o formulário acima.',
            style: const TextStyle(fontSize: 12, color: ImuniColors.textMuted),
          ),
        ],
      );
    }
    return ImuniCard(titulo: 'Calendário vacinal', child: conteudo);
  }

  Widget _linhaCalendario(ItemCalendario i) {
    final (texto, selo, tipo) = switch (i.status) {
      StatusDose.aplicada => (
        'Aplicada em ${_data(i.aplicadaEm!)}',
        'Em dia',
        ImuniStatus.ok,
      ),
      StatusDose.atrasada => (
        'Prevista para ${_data(i.previstaPara)}',
        'Em atraso',
        ImuniStatus.alerta,
      ),
      StatusDose.pendente => (
        'Prevista para ${_data(i.previstaPara)}',
        'A vencer',
        ImuniStatus.neutro,
      ),
    };

    return InkWell(
      onTap: i.status == StatusDose.aplicada ? null : () => _preencher(i),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    i.vacina,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    i.dose,
                    style: const TextStyle(color: ImuniColors.textMuted),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 4,
              children: [
                Text(
                  texto,
                  style: const TextStyle(
                    fontSize: 12,
                    color: ImuniColors.textMuted,
                  ),
                ),
                StatusBadge(texto: selo, status: tipo),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardFormulario(ClaimsProfissional? claims) {
    final cnes = claims?.cnes;
    final profissional =
        '${claims?.nome ?? 'Profissional'}${cnes != null ? ' - CNES $cnes' : ''}';

    return ImuniCard(
      titulo: 'Nova aplicação',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: 320,
                child: FSelect<String>(
                  items: {for (final v in calendarioVacinal) v.nome: v.nome},
                  control: FSelectControl.lifted(
                    value: _vacina,
                    onChange: (value) => setState(() {
                      _vacina = value;
                      _dose = null;
                    }),
                  ),
                  label: const Text('Vacina'),
                  hint: 'Selecione a vacina',
                ),
              ),
              SizedBox(
                width: 320,
                child: FSelect<String>(
                  items: {for (final d in _dosesDaVacina) d.dose: d.dose},
                  control: FSelectControl.lifted(
                    value: _dose,
                    onChange: (value) => setState(() => _dose = value),
                  ),
                  label: const Text('Dose'),
                  hint: 'Selecione a dose',
                  enabled: _vacina != null,
                ),
              ),
              SizedBox(width: 320, child: _campoData()),
              SizedBox(
                width: 320,
                child: FTextField(
                  control: FTextFieldControl.managed(controller: _lote),
                  label: const Text('Lote'),
                  hint: 'Ex: 12345',
                  enabled: !_salvando,
                ),
              ),
              // a API pega o profissional pelo token
              SizedBox(
                width: 320,
                child: _campoFixo(
                  'Unidade aplicadora',
                  claims?.estabelecimento ?? 'Não informada',
                ),
              ),
              SizedBox(
                width: 320,
                child: _campoFixo('Profissional responsável', profissional),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            spacing: 12,
            children: [
              ImuniButton(
                texto: _salvando ? 'Salvando…' : 'Salvar registro',
                onPressed: _salvando ? null : _salvar,
              ),
              ImuniButton(
                texto: 'Cancelar',
                principal: false,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _campoData() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        const Text(
          'Data da aplicação',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        InkWell(
          onTap: _salvando ? null : _escolherData,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: ImuniColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(child: Text(_data(_dataAplicacao))),
                const Icon(Icons.calendar_today_outlined, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _campoFixo(String rotulo, String valor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(
          rotulo,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: ImuniColors.background,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(valor),
        ),
      ],
    );
  }
}

String _dois(int valor) => valor.toString().padLeft(2, '0');

String _data(DateTime d) => '${_dois(d.day)}/${_dois(d.month)}/${d.year}';

String _idade(DateTime nascimento) {
  final hoje = DateTime.now();
  var meses =
      (hoje.year - nascimento.year) * 12 + hoje.month - nascimento.month;
  if (hoje.day < nascimento.day) meses--;
  if (meses < 1) return 'menos de 1 mês';
  final anos = meses ~/ 12;
  final resto = meses % 12;
  final mesesTxt = '$resto ${resto == 1 ? 'mês' : 'meses'}';
  final anosTxt = '$anos ${anos == 1 ? 'ano' : 'anos'}';
  if (anos == 0) return mesesTxt;
  if (resto == 0) return anosTxt;
  return '$anosTxt e $mesesTxt';
}