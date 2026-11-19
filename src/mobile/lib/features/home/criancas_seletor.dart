import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/brand_colors.dart';
import '../../core/models/home_models.dart';

// Linha de cards das crianças da Home, com o card "+" para cadastrar
class CriancasSeletor extends StatelessWidget {
  const CriancasSeletor({
    super.key,
    required this.criancas,
    required this.selecionadaId,
    required this.aoSelecionar,
    required this.aoCadastrar,
  });

  final List<CriancaHome> criancas;
  final String? selecionadaId;
  final void Function(CriancaHome crianca) aoSelecionar;
  final void Function() aoCadastrar;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 12,
        children: [
          for (final c in criancas)
            _CartaoCrianca(
              crianca: c,
              selecionada: c.id == selecionadaId,
              aoTocar: () => aoSelecionar(c),
            ),
          _CartaoCadastrar(aoTocar: aoCadastrar),
        ],
      ),
    );
  }
}

const _altura = 128.0;

class _CartaoCrianca extends StatelessWidget {
  const _CartaoCrianca({
    required this.crianca,
    required this.selecionada,
    required this.aoTocar,
  });

  final CriancaHome crianca;
  final bool selecionada;
  final void Function() aoTocar;

  @override
  Widget build(BuildContext context) {
    final idade = crianca.idadeCurta();
    final nome = crianca.primeiroNome;
    final inicial = nome.isEmpty ? '?' : nome.substring(0, 1).toUpperCase();

    return Semantics(
      button: true,
      selected: selecionada,
      child: GestureDetector(
        onTap: aoTocar,
        child: Container(
          width: 112,
          height: _altura,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selecionada ? ImuniColors.primary.withValues(alpha: 0.08) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selecionada ? ImuniColors.primary : ImuniColors.border,
              width: selecionada ? 2 : 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 10,
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ImuniColors.primary.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  inicial,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: ImuniColors.primaryDark,
                  ),
                ),
              ),
              Text(
                idade == null ? nome : '$nome, $idade',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartaoCadastrar extends StatelessWidget {
  const _CartaoCadastrar({required this.aoTocar});

  final void Function() aoTocar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Cadastrar criança',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: aoTocar,
        child: Container(
          width: 84,
          height: _altura,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ImuniColors.border, width: 1.5),
          ),
          child: const Center(
            child: Icon(FLucideIcons.circlePlus, size: 36, color: ImuniColors.primaryDark),
          ),
        ),
      ),
    );
  }
}
