import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/crescimento_api.dart';
import '../../core/config/brand_colors.dart';
import '../../core/layout/layout_base.dart';
import '../../core/models/crescimento_models.dart';
import '../../core/models/profissional_models.dart';
import '../../core/session/app_session.dart';
import '../../core/widgets/imuni_button.dart';
import '../../core/widgets/imuni_card.dart';
import '../../core/widgets/status_badge.dart';
import '../login/login_screen.dart';
import 'grafico_linha.dart';

/// Evolução do crescimento da criança em gráficos

class CrescimentoScreen extends StatefulWidget {
  const CrescimentoScreen({
    super.key,
    required this.login,
    required this.criancaId,
    this.nomeCrianca,
    this.detalheCrianca,
    this.autorizado,
    this.api,
  });

  final LoginResponse login;
  final String criancaId;
  final String? nomeCrianca;

  /// Ex.: `2 anos e 6 meses · Responsável: Camila Andrade`.
  final String? detalheCrianca;
  final bool? autorizado;

  /// Permite injetar uma API falsa em testes.
  final CrescimentoApi? api;

  @override
  State<CrescimentoScreen> createState() => _CrescimentoScreenState();
}

class _CrescimentoScreenState extends State<CrescimentoScreen> {
  late final CrescimentoApi _api = widget.api ?? CrescimentoApi();
  late Future<List<CrescimentoItem>> _futuro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  void _carregar() {
    _futuro = _api.listar(criancaId: widget.criancaId, token: widget.login.token);
  }

  Future<void> _sair() async {
    final navigator = Navigator.of(context);
    await AppSession.clear();
    await navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  /// Converte o erro em uma mensagem clara para o profissional.
  String _mensagemDeErro(Object erro) {
    if (erro is ApiException) {
      switch (erro.errorCode) {
        case 'AUTORIZACAO_NAO_CONCEDIDA':
          return 'O responsável ainda não autorizou o acesso a esta criança.';
        case 'AUTORIZACAO_EXPIRADA':
          return 'A autorização de acesso a esta criança expirou.';
        case 'ACESSO_NEGADO':
          return 'Você não possui permissão para acessar os dados desta criança.';
        case 'CRIANCA_NAO_ENCONTRADA':
          return 'Nenhuma criança foi encontrada para o identificador informado.';
        case 'ID_INVALIDO':
          return 'O identificador da criança é inválido.';
      }
      if (erro.statusCode == 401) return 'Sua sessão expirou. Entre novamente.';
      return erro.message;
    }
    if (erro is TimeoutException || erro is http.ClientException) {
      return 'Não foi possível conectar ao servidor. Verifique a conexão e tente novamente.';
    }
    return 'Não foi possível carregar o crescimento da criança.';
  }

  @override
  Widget build(BuildContext context) {
    final claims = ClaimsProfissional.fromToken(widget.login.token);

    return LayoutBase(
      nomeUsuario: claims?.nome ?? 'Profissional',
      aoBuscar: (_) {},
      aoAbrirPerfil: () {},
      aoSair: _sair,
      child: Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerLeft,
                       child: TextButton.icon(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Voltar'),
              style: TextButton.styleFrom(
                foregroundColor: ImuniColors.primary,
                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          _CabecalhoCrianca(
            nome: widget.nomeCrianca ?? 'Criança',
            detalhe: widget.detalheCrianca ?? 'ID ${widget.criancaId}',
            autorizado: widget.autorizado,
          ),
          FutureBuilder<List<CrescimentoItem>>(
            future: _futuro,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const ImuniCard(
                  titulo: 'Crescimento',
                  child: Center(
                    child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
                  ),
                );
              }
              if (snapshot.hasError) {
                return ImuniCard(
                  titulo: 'Não foi possível exibir o crescimento',
                  child: Column(
                    spacing: 12,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_mensagemDeErro(snapshot.error!)),
                      ImuniButton(
                        texto: 'Tentar novamente',
                        onPressed: () => setState(_carregar),
                      ),
                    ],
                  ),
                );
              }
              final itens = snapshot.data ?? const <CrescimentoItem>[];
              if (itens.isEmpty) {
                return const ImuniCard(
                  titulo: 'Crescimento',
                  child: Text('Nenhuma medição de crescimento registrada para esta criança.'),
                );
              }
              return _Conteudo(itens: itens);
            },
          ),
        ],
      ),
    );
  }
}

String _num(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

String _data(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

String _iniciais(String nome) {
  final partes = nome.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (partes.isEmpty) return '?';
  if (partes.length == 1) return partes.first[0].toUpperCase();
  return (partes.first[0] + partes.last[0]).toUpperCase();
}

/// Cabeçalho da criança: iniciais, nome, detalhe e selo de autorização.
class _CabecalhoCrianca extends StatelessWidget {
  const _CabecalhoCrianca({required this.nome, required this.detalhe, this.autorizado});

  final String nome;
  final String detalhe;
  final bool? autorizado;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 16,
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: ImuniColors.border,
          child: Text(
            _iniciais(nome),
            style: const TextStyle(fontWeight: FontWeight.w800, color: ImuniColors.primaryDark),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    nome,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: ImuniColors.primaryDark,
                    ),
                  ),
                  if (autorizado == true) StatusBadge(texto: 'Autorizado', status: ImuniStatus.ok),
                ],
              ),
              Text(detalhe, style: const TextStyle(color: ImuniColors.textMuted)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Indicador {
  const _Indicador({required this.nome, required this.titulo, required this.cor, required this.valor});

  final String nome;
  final String titulo;
  final Color cor;
  final double? Function(CrescimentoItem) valor;
}

final List<_Indicador> _indicadores = [
  _Indicador(
    nome: 'Peso',
    titulo: 'Curva de crescimento — Peso por idade (kg)',
    cor: ImuniColors.primary,
    valor: (i) => i.peso,
  ),
  _Indicador(
    nome: 'Altura',
    titulo: 'Curva de crescimento — Altura por idade (cm)',
    cor: ImuniColors.primary,
    valor: (i) => i.altura,
  ),
  _Indicador(
    nome: 'IMC',
    titulo: 'Curva de crescimento — IMC por idade (kg/m²)',
    cor: ImuniColors.primary,
    valor: (i) => i.imc,
  ),
  _Indicador(
    nome: 'Perímetro cefálico',
    titulo: 'Curva de crescimento — Perímetro cefálico por idade (cm)',
    cor: ImuniColors.primary,
    valor: (i) => i.perimetroCefalico,
  ),
];

class _Conteudo extends StatefulWidget {
  const _Conteudo({required this.itens});

  /// Em ordem cronológica (mais antiga primeiro).
  final List<CrescimentoItem> itens;

  @override
  State<_Conteudo> createState() => _ConteudoState();
}

class _ConteudoState extends State<_Conteudo> {
  int _selecionado = 0;

  @override
  Widget build(BuildContext context) {
    final itens = widget.itens;
    final ultima = itens.last;
    final indicador = _indicadores[_selecionado];

    final pontos = <PontoGrafico>[];
    for (final i in itens) {
      final v = indicador.valor(i);
      if (v != null) pontos.add(PontoGrafico(i.idadeMeses, v));
    }

    return Column(
      spacing: 16,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ImuniCard(
          titulo: indicador.titulo,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _indicadores.length; i++)
                    ChoiceChip(
                      label: Text(_indicadores[i].nome),
                      selected: i == _selecionado,
                      selectedColor: ImuniColors.primary,
                      checkmarkColor: ImuniColors.primaryForeground,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: i == _selecionado ? ImuniColors.primaryForeground : ImuniColors.primaryDark,
                      ),
                      onSelected: (_) => setState(() => _selecionado = i),
                    ),
                ],
              ),
              GraficoLinha(
                pontos: pontos,
                cor: indicador.cor,
                corGrade: ImuniColors.border,
                corTexto: ImuniColors.textMuted,
                altura: 320,
              ),
              Row(
                spacing: 6,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: indicador.cor, shape: BoxShape.circle),
                  ),
                  const Text(
                    'Medições da criança',
                    style: TextStyle(fontSize: 12, color: ImuniColors.textMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
        ImuniCard(
          titulo: 'Última medição',
          child: Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              Text('Data: ${_data(ultima.dataConsulta)}'),
              Text('Idade: ${ultima.idadeMeses} meses'),
              Text('Peso: ${_num(ultima.peso)} kg'),
              Text('Altura: ${_num(ultima.altura)} cm'),
              Text('IMC: ${ultima.imc == null ? '—' : _num(ultima.imc!)}'),
              Text('Perímetro cefálico: ${_num(ultima.perimetroCefalico)} cm'),
            ],
          ),
        ),
        ImuniCard(
          titulo: 'Histórico de medições',
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Data')),
                DataColumn(label: Text('Idade (meses)'), numeric: true),
                DataColumn(label: Text('Peso (kg)'), numeric: true),
                DataColumn(label: Text('Altura (cm)'), numeric: true),
                DataColumn(label: Text('IMC'), numeric: true),
                DataColumn(label: Text('Perímetro cefálico (cm)'), numeric: true),
              ],
              rows: [
                // Mais recente primeiro na tabela.
                for (final i in itens.reversed)
                  DataRow(
                    cells: [
                      DataCell(Text(_data(i.dataConsulta))),
                      DataCell(Text('${i.idadeMeses}')),
                      DataCell(Text(_num(i.peso))),
                      DataCell(Text(_num(i.altura))),
                      DataCell(Text(i.imc == null ? '—' : _num(i.imc!))),
                      DataCell(Text(_num(i.perimetroCefalico))),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Card do painel para abrir o crescimento de uma criança pelo identificador.
///
/// Provisório: enquanto a busca de crianças do portal não existe, o
/// profissional informa o ID da criança. Trocar por navegação a partir da
/// busca por CPF quando ela for implementada.
class AbrirCrescimentoCard extends StatefulWidget {
  const AbrirCrescimentoCard({super.key, required this.login});

  final LoginResponse login;

  @override
  State<AbrirCrescimentoCard> createState() => _AbrirCrescimentoCardState();
}

class _AbrirCrescimentoCardState extends State<AbrirCrescimentoCard> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _abrir() {
    final id = _controller.text.trim();
    if (id.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CrescimentoScreen(login: widget.login, criancaId: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ImuniCard(
      titulo: 'Crescimento da criança',
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informe o identificador da criança para ver a evolução de peso, altura, IMC e perímetro cefálico.',
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onSubmitted: (_) => _abrir(),
                  decoration: InputDecoration(
                    labelText: 'ID da criança',
                    filled: true,
                    fillColor: ImuniColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              ImuniButton(texto: 'Ver crescimento', onPressed: _abrir),
            ],
          ),
        ],
      ),
    );
  }
}