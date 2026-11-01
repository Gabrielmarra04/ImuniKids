import 'package:material_ui/material_ui.dart';

import '../config/brand_colors.dart';

// item do menu (ícone + texto)
class ShellItem {
  const ShellItem({required this.rotulo, required this.icone});

  final String rotulo;
  final IconData icone;
}

// menu verde da esquerda
class MenuLateral extends StatelessWidget {
  const MenuLateral({
    super.key,
    required this.itens,
    required this.itemAtual,
    required this.aoSelecionar,
    required this.aoSair,
  });

  final List<ShellItem> itens;
  final int itemAtual;
  final ValueChanged<int> aoSelecionar;
  final VoidCallback aoSair;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      color: ImuniColors.primary,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(8, 0, 8, 24),
            child: Text(
              'ImuniKids',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: ImuniColors.primaryForeground,
              ),
            ),
          ),
          for (var i = 0; i < itens.length; i++)
            _ItemMenu(
              item: itens[i],
              selecionado: i == itemAtual,
              aoTocar: () => aoSelecionar(i),
            ),
          const Spacer(),
          _ItemMenu(
            item: const ShellItem(rotulo: 'Sair', icone: Icons.logout),
            selecionado: false,
            aoTocar: aoSair,
          ),
        ],
      ),
    );
  }
}

class _ItemMenu extends StatelessWidget {
  const _ItemMenu({
    required this.item,
    required this.selecionado,
    required this.aoTocar,
  });

  final ShellItem item;
  final bool selecionado;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selecionado ? const Color(0x26FFFFFF) : const Color(0x00000000),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(item.icone, size: 20, color: ImuniColors.primaryForeground),
                const SizedBox(width: 12),
                Text(
                  item.rotulo,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: selecionado ? FontWeight.w800 : FontWeight.w600,
                    color: ImuniColors.primaryForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// cabeçalho branco: título da página + nome do profissional
class Cabecalho extends StatelessWidget {
  const Cabecalho({
    super.key,
    required this.titulo,
    required this.nomeUsuario,
    this.subtitulo,
    this.aoAbrirMenu,
  });

  final String titulo;
  final String? subtitulo;
  final String nomeUsuario;

// botão do menu responsivo
  final VoidCallback? aoAbrirMenu;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: ImuniColors.card,
        border: Border(bottom: BorderSide(color: ImuniColors.border)),
      ),
      child: Row(
        children: [
          if (aoAbrirMenu != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: InkWell(
                onTap: aoAbrirMenu,
                child: const Icon(Icons.menu, color: ImuniColors.primaryDark),
              ),
            ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: ImuniColors.primaryDark,
                  ),
                ),
                if (subtitulo != null)
                  Text(
                    subtitulo!,
                    style: const TextStyle(fontSize: 13, color: ImuniColors.textMuted),
                  ),
              ],
            ),
          ),
          Flexible(
            fit: FlexFit.tight,
            child: Text(
              nomeUsuario,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: ImuniColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// moldura das telas: menu lateral + cabeçalho + conteúdo
class LayoutBase extends StatefulWidget {
  const LayoutBase({
    super.key,
    required this.titulo,
    required this.nomeUsuario,
    required this.itens,
    required this.itemAtual,
    required this.aoSelecionar,
    required this.aoSair,
    required this.child,
    this.subtitulo,
  });

  final String titulo;
  final String? subtitulo;
  final String nomeUsuario;
  final List<ShellItem> itens;
  final int itemAtual;
  final ValueChanged<int> aoSelecionar;
  final VoidCallback aoSair;
  final Widget child;

  @override
  State<LayoutBase> createState() => _LayoutBaseState();
}

class _LayoutBaseState extends State<LayoutBase> {
  bool _menuAberto = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ImuniColors.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final largo = constraints.maxWidth >= 900; // 900 px ou mais = tela larga

          final menu = MenuLateral(
            itens: widget.itens,
            itemAtual: widget.itemAtual,
            aoSelecionar: (i) {
              setState(() => _menuAberto = false);
              widget.aoSelecionar(i);
            },
            aoSair: widget.aoSair,
          );

          final conteudo = Column(
            children: [
              Cabecalho(
                titulo: widget.titulo,
                subtitulo: widget.subtitulo,
                nomeUsuario: widget.nomeUsuario,
                aoAbrirMenu: largo ? null : () => setState(() => _menuAberto = true),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1100),
                      child: widget.child,
                    ),
                  ),
                ),
              ),
            ],
          );

          if (largo) {
            return Row(children: [menu, Expanded(child: conteudo)]);
          }

// menu aberto por cima do conteúdo
          return Stack(
            children: [
              conteudo,
              if (_menuAberto) ...[
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => setState(() => _menuAberto = false),
                    child: const ColoredBox(color: Color(0x66000000)),
                  ),
                ),
                Positioned(left: 0, top: 0, bottom: 0, child: menu),
              ],
            ],
          );
        },
      ),
    );
  }
}