import 'package:material_ui/material_ui.dart';

import '../../core/api/acesso_negado.dart';
import '../../core/api/api_exception.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/profissional_models.dart';
import '../../core/session/app_session.dart';
import '../../core/widgets/imuni_card.dart';
import 'marcos_desenvolvimento_api.dart';
import 'marcos_desenvolvimento_models.dart';

/// Marcos de desenvolvimento da criança (RF-109).
class MarcosDesenvolvimentoScreen extends StatefulWidget {
  const MarcosDesenvolvimentoScreen({
    super.key,
    required this.criancaId,
    required this.login,
    this.nomeCrianca,
  });

  final String criancaId;
  final LoginResponse login;
  final String? nomeCrianca;

  @override
  State<MarcosDesenvolvimentoScreen> createState() =>
      _MarcosDesenvolvimentoScreenState();
}

class _MarcosDesenvolvimentoScreenState
    extends State<MarcosDesenvolvimentoScreen> {
  MarcosDesenvolvimentoApi? _api;

  final _faixaEtariaController = TextEditingController();
  final _observacoesController = TextEditingController();

  final List<TextEditingController> _descricaoControllers = [];

  final List<bool> _marcosAtingidos = [];

  List<MarcoDesenvolvimentoModel> _avaliacoes = [];

  DateTime _dataAvaliacao = DateTime.now();

  bool _carregando = true;
  bool _salvando = false;
  String? _erro;

  String? _marcoEditandoId;

  bool _acessoConfirmado = false;

  String? _semAcesso;

  @override
  void initState() {
    super.initState();

    if (AppSession.valida(widget.login)) {
      _api = MarcosDesenvolvimentoApi(token: widget.login.token);
      _carregarAvaliacoes();
    } else {
      _carregando = false;
      _erro = 'Sua sessão expirou. Faça login novamente.';
    }
  }

  @override
  void dispose() {
    _faixaEtariaController.dispose();
    _observacoesController.dispose();

    for (final controller in _descricaoControllers) {
      controller.dispose();
    }

    _api?.close();

    super.dispose();
  }

  Future<void> _carregarAvaliacoes() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final resultado = await _api!.listar(widget.criancaId);

      if (!mounted) return;

      setState(() {
        _avaliacoes = resultado;
        _acessoConfirmado = true;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.ehAcessoNegado) {
          _semAcesso = e.mensagemAcessoNegado;
        } else {
          _erro = e.message;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _erro = 'Não foi possível carregar as avaliações.');
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  void _tratarErro(ApiException e) {
    if (e.ehAcessoNegado) {
      setState(() => _semAcesso = e.mensagemAcessoNegado);
      return;
    }
    _mostrarMensagem(e.message);
  }

  void _adicionarMarco() {
    setState(() {
      _descricaoControllers.add(TextEditingController());
      _marcosAtingidos.add(false);
    });
  }

  void _removerMarco(int indice) {
    setState(() {
      _descricaoControllers[indice].dispose();
      _descricaoControllers.removeAt(indice);
      _marcosAtingidos.removeAt(indice);
    });
  }

  void _limparFormulario() {
    _faixaEtariaController.clear();
    _observacoesController.clear();

    for (final controller in _descricaoControllers) {
      controller.dispose();
    }

    _descricaoControllers.clear();
    _marcosAtingidos.clear();

    _dataAvaliacao = DateTime.now();
    _marcoEditandoId = null;
  }

  void _prepararEdicao(MarcoDesenvolvimentoModel avaliacao) {
    setState(() {
      _limparFormulario();

      _marcoEditandoId = avaliacao.id;
      _faixaEtariaController.text = avaliacao.faixaEtaria;
      _observacoesController.text = avaliacao.observacoes ?? '';
      _dataAvaliacao = avaliacao.dataAvaliacao;

      for (final marco in avaliacao.marcos) {
        _descricaoControllers.add(TextEditingController(text: marco.descricao));
        _marcosAtingidos.add(marco.atingido);
      }
    });

    _mostrarMensagem('Avaliação carregada para edição.');
  }

  Future<void> _selecionarData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: _dataAvaliacao,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (data != null && mounted) {
      setState(() {
        _dataAvaliacao = data;
      });
    }
  }

  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  Future<void> _salvarAvaliacao() async {
    final faixaEtaria = _faixaEtariaController.text.trim();

    if (faixaEtaria.isEmpty) {
      _mostrarMensagem('Informe a faixa etária.');
      return;
    }

    if (_descricaoControllers.isEmpty) {
      _mostrarMensagem('Adicione pelo menos um marco.');
      return;
    }

    if (_descricaoControllers.any(
      (controller) => controller.text.trim().isEmpty,
    )) {
      _mostrarMensagem('Preencha a descrição de todos os marcos.');
      return;
    }

    final marcos = List.generate(
      _descricaoControllers.length,
      (indice) => MarcoAvaliadoModel(
        descricao: _descricaoControllers[indice].text.trim(),
        atingido: _marcosAtingidos[indice],
      ),
    );

    setState(() => _salvando = true);

    try {
      if (_marcoEditandoId == null) {
        await _api!.registrar(
          criancaId: widget.criancaId,
          faixaEtaria: faixaEtaria,
          dataAvaliacao: _dataAvaliacao,
          marcos: marcos,
          observacoes: _observacoesController.text.trim(),
        );

        _mostrarMensagem('Avaliação registrada com sucesso.');
      } else {
        await _api!.atualizar(
          criancaId: widget.criancaId,
          marcoId: _marcoEditandoId!,
          faixaEtaria: faixaEtaria,
          dataAvaliacao: _dataAvaliacao,
          marcos: marcos,
          observacoes: _observacoesController.text.trim(),
        );

        _mostrarMensagem('Avaliação atualizada com sucesso.');
      }

      if (!mounted) return;

      setState(_limparFormulario);

      await _carregarAvaliacoes();
    } on ApiException catch (e) {
      if (!mounted) return;
      _tratarErro(e);
    } catch (_) {
      if (!mounted) return;
      _mostrarMensagem('Não foi possível salvar a avaliação.');
    } finally {
      if (mounted) {
        setState(() => _salvando = false);
      }
    }
  }

  Future<void> _excluirAvaliacao(MarcoDesenvolvimentoModel avaliacao) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir avaliação'),
        content: const Text('Deseja realmente excluir esta avaliação?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await _api!.excluir(criancaId: widget.criancaId, marcoId: avaliacao.id);

      if (!mounted) return;

      if (_marcoEditandoId == avaliacao.id) {
        setState(_limparFormulario);
      }

      _mostrarMensagem('Avaliação excluída com sucesso.');

      await _carregarAvaliacoes();
    } on ApiException catch (e) {
      if (!mounted) return;
      _tratarErro(e);
    } catch (_) {
      if (!mounted) return;
      _mostrarMensagem('Não foi possível excluir a avaliação.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.nomeCrianca == null
              ? 'Marcos de desenvolvimento'
              : 'Marcos de desenvolvimento — ${widget.nomeCrianca}',
        ),
        backgroundColor: ImuniColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 20,
              children: _semAcesso != null
                  ? [_semAcessoCard(_semAcesso!)]
                  : [if (_acessoConfirmado) _formulario(), _historico()],
            ),
          ),
        ),
      ),
    );
  }

  Widget _semAcessoCard(String mensagem) {
    return ImuniCard(
      titulo: 'Acesso não liberado',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(mensagem),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Voltar'),
          ),
        ],
      ),
    );
  }

  Widget _formulario() {
    return ImuniCard(
      titulo: _marcoEditandoId == null
          ? 'Registrar avaliação'
          : 'Editar avaliação',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          TextField(
            controller: _faixaEtariaController,
            decoration: const InputDecoration(
              labelText: 'Faixa etária',
              hintText: 'Ex.: 0 a 6 meses',
              border: OutlineInputBorder(),
            ),
          ),
          OutlinedButton.icon(
            onPressed: _selecionarData,
            icon: const Icon(Icons.calendar_today),
            label: Text('Data da avaliação: ${_formatarData(_dataAvaliacao)}'),
          ),
          const Divider(),
          const Text(
            'Marcos avaliados',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          if (_descricaoControllers.isEmpty)
            const Text('Nenhum marco adicionado.')
          else
            for (int i = 0; i < _descricaoControllers.length; i++)
              _campoMarco(i),
          OutlinedButton.icon(
            onPressed: _adicionarMarco,
            icon: const Icon(Icons.add),
            label: const Text('Adicionar marco'),
          ),
          TextField(
            controller: _observacoesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Observações',
              hintText: 'Informações adicionais sobre a avaliação',
              border: OutlineInputBorder(),
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _salvando ? null : _salvarAvaliacao,
                icon: const Icon(Icons.save),
                label: Text(
                  _salvando
                      ? 'Salvando...'
                      : _marcoEditandoId == null
                      ? 'Registrar avaliação'
                      : 'Salvar alterações',
                ),
              ),
              if (_marcoEditandoId != null)
                OutlinedButton(
                  onPressed: () {
                    setState(_limparFormulario);
                  },
                  child: const Text('Cancelar edição'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _campoMarco(int indice) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: ImuniColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Marco ${indice + 1}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                tooltip: 'Remover marco',
                onPressed: () => _removerMarco(indice),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          TextField(
            controller: _descricaoControllers[indice],
            decoration: const InputDecoration(
              labelText: 'Descrição do marco',
              hintText: 'Ex.: Sustenta a cabeça',
              border: OutlineInputBorder(),
            ),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Marco atingido'),
            value: _marcosAtingidos[indice],
            onChanged: (valor) {
              setState(() {
                _marcosAtingidos[indice] = valor ?? false;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _historico() {
    return ImuniCard(
      titulo: 'Histórico de avaliações',
      child: _conteudoHistorico(),
    );
  }

  Widget _conteudoHistorico() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_erro != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(_erro!),
          OutlinedButton.icon(
            onPressed: _carregarAvaliacoes,
            icon: const Icon(Icons.refresh),
            label: const Text('Tentar novamente'),
          ),
        ],
      );
    }

    if (_avaliacoes.isEmpty) {
      return const Text('Nenhuma avaliação de desenvolvimento cadastrada.');
    }

    return Column(
      spacing: 16,
      children: [
        for (final avaliacao in _avaliacoes) _cartaoAvaliacao(avaliacao),
      ],
    );
  }

  Widget _cartaoAvaliacao(MarcoDesenvolvimentoModel avaliacao) {
    final quantidadeAtingidos = avaliacao.marcos
        .where((m) => m.atingido)
        .length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: ImuniColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  avaliacao.faixaEtaria,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: ImuniColors.primaryDark,
                  ),
                ),
              ),
              Text(_formatarData(avaliacao.dataAvaliacao)),
            ],
          ),
          Text(
            '$quantidadeAtingidos de ${avaliacao.marcos.length} marcos atingidos',
          ),
          const Divider(),
          for (final marco in avaliacao.marcos)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  marco.atingido
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: marco.atingido ? Colors.green : ImuniColors.textMuted,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(marco.descricao)),
                Text(
                  marco.atingido ? 'Atingido' : 'Não atingido',
                  style: TextStyle(
                    fontSize: 12,
                    color: marco.atingido
                        ? Colors.green
                        : ImuniColors.textMuted,
                  ),
                ),
              ],
            ),
          if (avaliacao.observacoes?.isNotEmpty == true) ...[
            const Divider(),
            Text('Observações: ${avaliacao.observacoes}'),
          ],
          const Divider(),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: () => _prepararEdicao(avaliacao),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Editar'),
              ),
              TextButton.icon(
                onPressed: () => _excluirAvaliacao(avaliacao),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Excluir'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
