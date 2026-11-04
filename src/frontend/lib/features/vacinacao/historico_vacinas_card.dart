import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/vacinacao_api.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/vacinacao_models.dart';
import '../../core/widgets/imuni_button.dart';
import '../../core/widgets/imuni_card.dart';

/// Cartão com o histórico de vacinas aplicadas na criança (RF-104).
class HistoricoVacinasCard extends StatefulWidget {
  const HistoricoVacinasCard({
    super.key,
    required this.criancaId,
    required this.api,
    required this.aoSessaoExpirada,
    required this.aoPerderAcesso,
  });

  final String criancaId;

  final VacinacaoApi api;

  final Future<void> Function() aoSessaoExpirada;

  final VoidCallback aoPerderAcesso;

  @override
  State<HistoricoVacinasCard> createState() => _HistoricoVacinasCardState();
}

class _HistoricoVacinasCardState extends State<HistoricoVacinasCard> {
  bool _carregando = true;
  String? _erro;
  List<Vacinacao> _vacinas = const [];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final vacinas = await widget.api.listar(widget.criancaId);
      if (!mounted) return;
      setState(() => _vacinas = vacinas);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await widget.aoSessaoExpirada();
        return;
      }
      setState(() => _erro = _mensagem(e));
      if (e.errorCode == 'AUTORIZACAO_EXPIRADA' ||
          e.errorCode == 'AUTORIZACAO_NAO_CONCEDIDA') {
        widget.aoPerderAcesso();
      }
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _erro = 'Não foi possível carregar o histórico de vacinas. Verifique sua conexão.',
      );
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  String _mensagem(ApiException e) => switch (e.errorCode) {
    'AUTORIZACAO_EXPIRADA' => 'Sua autorização de acesso a esta criança expirou. Solicite um novo acesso ao responsável.',
    'AUTORIZACAO_NAO_CONCEDIDA' =>
      'Você ainda não tem autorização para ver o histórico desta criança.',
    'CRIANCA_NAO_ENCONTRADA' => 'Criança não encontrada.',
    _ => e.message,
  };

  @override
  Widget build(BuildContext context) {
    return ImuniCard(titulo: 'Histórico de vacinas', child: _conteudo());
  }

  Widget _conteudo() {
    if (_carregando) {
      return const Row(
        spacing: 12,
        children: [
          SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          Text('Carregando o histórico de vacinas…'),
        ],
      );
    }

    final erro = _erro;
    if (erro != null) {
      return Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(erro),
          ImuniButton(
            texto: 'Tentar novamente',
            principal: false,
            onPressed: _carregar,
          ),
        ],
      );
    }

    if (_vacinas.isEmpty) {
      return const Text(
        'Nenhuma vacina registrada para esta criança até o momento.',
      );
    }

    final total = _vacinas.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$total ${total == 1 ? 'vacina aplicada' : 'vacinas aplicadas'}',
          style: const TextStyle(color: ImuniColors.textMuted, fontSize: 13),
        ),
        const SizedBox(height: 8),
        for (final (indice, vacina) in _vacinas.indexed) ...[
          if (indice > 0) const Divider(height: 1, color: ImuniColors.border),
          _LinhaVacina(vacina: vacina),
        ],
      ],
    );
  }
}

class _LinhaVacina extends StatelessWidget {
  const _LinhaVacina({required this.vacina});

  final Vacinacao vacina;

  @override
  Widget build(BuildContext context) {
    const detalhe = TextStyle(color: ImuniColors.textMuted, fontSize: 13);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              _data(vacina.dataAplicacao),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: ImuniColors.primary,
              ),
            ),
          ),
          Expanded(
            child: Column(
              spacing: 4,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vacina.vacina,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ImuniColors.primaryDark,
                  ),
                ),
                Wrap(
                  spacing: 16,
                  runSpacing: 2,
                  children: [
                    Text(
                      'Dose: ${_ouNaoInformado(vacina.dose)}',
                      style: detalhe,
                    ),
                    Text(
                      'Lote: ${_ouNaoInformado(vacina.lote)}',
                      style: detalhe,
                    ),
                    Text(
                      'Aplicada por: ${_ouNaoInformado(vacina.profissionalNome)}',
                      style: detalhe,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _ouNaoInformado(String? valor) =>
    valor == null || valor.trim().isEmpty ? 'não informado' : valor;

String _doisDigitos(int valor) => valor.toString().padLeft(2, '0');

String _data(DateTime data) =>
    '${_doisDigitos(data.day)}/${_doisDigitos(data.month)}/${data.year}';
