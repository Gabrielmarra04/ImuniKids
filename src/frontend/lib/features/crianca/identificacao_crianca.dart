import 'package:material_ui/material_ui.dart';

import '../../core/api/crianca_api.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/crianca_models.dart';

/// Identificação da criança no cartão com o nome dela: responsável, CPF,
/// data de nascimento, sexo e alergias.
class IdentificacaoCrianca extends StatefulWidget {
  const IdentificacaoCrianca({
    super.key,
    required this.criancaId,
    required this.api,
  });

  final String criancaId;
  final CriancaApi api;

  @override
  State<IdentificacaoCrianca> createState() => _IdentificacaoCriancaState();
}

class _IdentificacaoCriancaState extends State<IdentificacaoCrianca> {
  bool _carregando = true;
  bool _erro = false;
  CriancaDetalhe? _crianca;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = false;
    });
    try {
      final crianca = await widget.api.obter(widget.criancaId);
      if (!mounted) return;
      setState(() => _crianca = crianca);
    } catch (_) {
      if (!mounted) return;
      setState(() => _erro = true);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Row(
        spacing: 8,
        children: [
          SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          Text(
            'Carregando os dados da criança…',
            style: TextStyle(color: ImuniColors.textMuted),
          ),
        ],
      );
    }

    final crianca = _crianca;
    if (_erro || crianca == null) {
      return Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text(
            'Não foi possível carregar os dados da criança.',
            style: TextStyle(color: ImuniColors.textMuted),
          ),
          TextButton(
            onPressed: _carregar,
            child: const Text('Tentar novamente'),
          ),
        ],
      );
    }

    final responsaveis = crianca.responsaveis;
    final alergia = crianca.alergia;
    return Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 32,
          runSpacing: 12,
          children: [
            _Campo(
              rotulo: responsaveis.length > 1 ? 'Responsáveis' : 'Responsável',
              valor: responsaveis.isEmpty
                  ? 'Não informado'
                  : responsaveis.join(', '),
            ),
            _Campo(rotulo: 'CPF', valor: formatarCpf(crianca.cpf)),
            _Campo(
              rotulo: 'Data de nascimento',
              valor:
                  '${dataCurta(crianca.dataNascimento)} (${idadeCrianca(crianca.dataNascimento)})',
            ),
            _Campo(rotulo: 'Sexo', valor: _sexo(crianca.sexo)),
          ],
        ),
        if (alergia != null) _Alergia(alergia: alergia),
      ],
    );
  }
}

class _Campo extends StatelessWidget {
  const _Campo({required this.rotulo, required this.valor});

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 2,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          rotulo,
          style: const TextStyle(fontSize: 12, color: ImuniColors.textMuted),
        ),
        Text(
          valor,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: ImuniColors.primaryDark,
          ),
        ),
      ],
    );
  }
}

/// Alergia em destaque: é a informação que o profissional não pode perder.
class _Alergia extends StatelessWidget {
  const _Alergia({required this.alergia});

  final String alergia;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: ImuniColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ImuniColors.warning),
      ),
      child: Row(
        spacing: 8,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: ImuniColors.primaryDark,
          ),
          Flexible(
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(
                    text: 'Alergias: ',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: alergia),
                ],
              ),
              style: const TextStyle(color: ImuniColors.primaryDark),
            ),
          ),
        ],
      ),
    );
  }
}

String _sexo(String sexo) => switch (sexo.toLowerCase()) {
  'feminino' => 'Feminino',
  'masculino' => 'Masculino',
  _ => sexo.isEmpty ? 'Não informado' : sexo,
};

String _doisDigitos(int valor) => valor.toString().padLeft(2, '0');

String formatarCpf(String cpf) {
  final d = cpf.replaceAll(RegExp(r'\D'), '');
  if (d.length != 11) return cpf;
  return '${d.substring(0, 3)}.${d.substring(3, 6)}.${d.substring(6, 9)}-${d.substring(9)}';
}

String dataCurta(DateTime data) =>
    '${_doisDigitos(data.day)}/${_doisDigitos(data.month)}/${data.year}';

String idadeCrianca(DateTime nascimento) {
  final hoje = DateTime.now();
  var meses =
      (hoje.year - nascimento.year) * 12 + hoje.month - nascimento.month;
  if (hoje.day < nascimento.day) meses--;
  if (meses < 1) return 'menos de 1 mês';

  String contar(int n, String singular, String plural) =>
      '$n ${n == 1 ? singular : plural}';
  final anos = meses ~/ 12;
  final resto = meses % 12;
  if (anos == 0) return contar(resto, 'mês', 'meses');
  if (resto == 0) return contar(anos, 'ano', 'anos');
  return '${contar(anos, 'ano', 'anos')} e ${contar(resto, 'mês', 'meses')}';
}
