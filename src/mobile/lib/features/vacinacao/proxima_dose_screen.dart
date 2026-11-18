import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/vacinacao_api.dart';
import 'crianca_resumo.dart';
import 'situacao_calendario.dart';

// RF-105: próxima dose
class ProximaDoseScreen extends StatefulWidget {
  const ProximaDoseScreen({
    super.key,
    required this.baseUrl,
    required this.token,
    required this.criancaId,
    this.client,
    this.hoje,
  });

  final String baseUrl;
  final String token;
  final String criancaId;

  // só nos testes
  final http.Client? client;
  final DateTime? hoje;

  @override
  State<ProximaDoseScreen> createState() => _ProximaDoseScreenState();
}

class _ProximaDoseScreenState extends State<ProximaDoseScreen> {
  late final ApiClient _api;
  late final VacinacaoApi _vacinacaoApi;

  bool _carregando = true;
  String? _erro;
  CriancaResumo? _crianca;
  List<ItemCalendario> _calendario = const [];

  @override
  void initState() {
    super.initState();
    _api = ApiClient(
      baseUrl: widget.baseUrl,
      token: widget.token,
      client: widget.client,
    );
    _vacinacaoApi = VacinacaoApi(
      baseUrl: widget.baseUrl,
      token: widget.token,
      client: widget.client,
    );
    _carregar();
  }

  @override
  void dispose() {
    _api.close();
    _vacinacaoApi.close();
    super.dispose();
  }

  // busca dados e monta o calendário
  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final crianca = await buscarCriancaResumo(_api, widget.criancaId);
      final historico = await _vacinacaoApi.listar(widget.criancaId);
      if (!mounted) return;

      setState(() {
        _crianca = crianca;
        _calendario = montarCalendario(
          nascimento: crianca.dataNascimento,
          historico: historico,
          hoje: widget.hoje,
        );
        _carregando = false;
      });
    } on ApiException catch (e) {
      // erro do servidor
      if (!mounted) return;
      setState(() {
        _erro = e.message;
        _carregando = false;
      });
    } catch (_) {
      // sem conexão
      if (!mounted) return;
      setState(() {
        _erro = 'Não foi possível conectar ao servidor.';
        _carregando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: FHeader.nested(
        title: const Text('Próxima dose'),
        prefixes: [FHeaderAction.back(onPress: () => Navigator.of(context).pop())],
      ),
      child: SafeArea(child: _conteudo()),
    );
  }

  // carregando, erro ou dados
  Widget _conteudo() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Text(_erro!, textAlign: TextAlign.center),
              FButton(onPress: _carregar, child: const Text('Tentar novamente')),
            ],
          ),
        ),
      );
    }

    final crianca = _crianca!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            crianca.nome,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          Text('Nascimento: ${_data(crianca.dataNascimento)}'),
          _CartaoProximaDose(item: proximaDose(_calendario)),
          const SizedBox(height: 4),
          const Text(
            'Calendário de vacinação',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          for (final item in _calendario) _LinhaCalendario(item: item),
        ],
      ),
    );
  }
}

// cartão da próxima dose
class _CartaoProximaDose extends StatelessWidget {
  const _CartaoProximaDose({required this.item});

  final ItemCalendario? item;

  @override
  Widget build(BuildContext context) {
    final cores = context.theme.colors;
    final proxima = item;
    final atrasada = proxima?.status == StatusDose.atrasada;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(
          color: atrasada ? cores.destructive : cores.primary,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: proxima == null
          ? const Text('Carteira em dia! Nenhuma dose pendente.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                const Text('Próxima dose'),
                Text(
                  '${proxima.vacina} - ${proxima.dose}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text('Prevista para ${_data(proxima.previstaPara)}'),
                Text(
                  atrasada ? 'Atrasada' : 'No prazo',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: atrasada ? cores.destructive : cores.primary,
                  ),
                ),
              ],
            ),
    );
  }
}

// linha do calendário
class _LinhaCalendario extends StatelessWidget {
  const _LinhaCalendario({required this.item});

  final ItemCalendario item;

  @override
  Widget build(BuildContext context) {
    final cores = context.theme.colors;

    // texto e cor da situação
    final (rotulo, cor) = switch (item.status) {
      StatusDose.aplicada => (
        item.aplicadaEm == null
            ? 'Aplicada'
            : 'Aplicada em ${_data(item.aplicadaEm!)}',
        cores.primary,
      ),
      StatusDose.atrasada => ('Atrasada', cores.destructive),
      StatusDose.pendente => ('Prevista', cores.mutedForeground),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cores.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.vacina,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text('${item.dose} - ${_data(item.previstaPara)}'),
              ],
            ),
          ),
          Text(
            rotulo,
            style: TextStyle(fontWeight: FontWeight.w600, color: cor),
          ),
        ],
      ),
    );
  }
}

// dd/mm/aaaa
String _data(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';