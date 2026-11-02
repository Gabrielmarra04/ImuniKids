import 'package:material_ui/material_ui.dart';

import '../config/brand_colors.dart';

// barra de cima: logo + busca + perfil
class Cabecalho extends StatelessWidget {
  const Cabecalho({
    super.key,
    required this.nomeUsuario,
    required this.aoBuscar,
    required this.aoAbrirPerfil,
    required this.aoSair,
  });

  final String nomeUsuario;
  final ValueChanged<String> aoBuscar;
  final VoidCallback aoAbrirPerfil;
  final VoidCallback aoSair;

  @override
  Widget build(BuildContext context) {
    final estreito = MediaQuery.of(context).size.width < 700; // tela pequena
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: ImuniColors.card,
        border: Border(bottom: BorderSide(color: ImuniColors.border)),
      ),
      child: Row(
        children: [
          const Text(
            'ImuniKids',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: ImuniColors.primary,
            ),
          ),
          const SizedBox(width: 24),
          // campo de busca
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: TextField(
                  onSubmitted: aoBuscar,
                  decoration: InputDecoration(
                    hintText: 'Buscar criança pelo CPF',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: ImuniColors.background,
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // perfil (canto direito)
          PopupMenuButton<String>(
            tooltip: 'Perfil',
            onSelected: (valor) {
              if (valor == 'perfil') aoAbrirPerfil();
              if (valor == 'sair') aoSair();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'perfil', child: Text('Meu perfil')),
              PopupMenuItem(value: 'sair', child: Text('Sair')),
            ],
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!estreito) ...[
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Text(
                      nomeUsuario,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: ImuniColors.primaryDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                const Icon(Icons.account_circle_outlined, size: 32, color: ImuniColors.primaryDark),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// moldura das telas: menu lateral + cabeçalho + conteúdo
class LayoutBase extends StatelessWidget {
  const LayoutBase({
    super.key,
    required this.nomeUsuario,
    required this.aoBuscar,
    required this.aoAbrirPerfil,
    required this.aoSair,
    required this.child,
  });

  final String nomeUsuario;
  final ValueChanged<String> aoBuscar;
  final VoidCallback aoAbrirPerfil;
  final VoidCallback aoSair;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ImuniColors.background,
      child: Column(
        children: [
          Cabecalho(
            nomeUsuario: nomeUsuario,
            aoBuscar: aoBuscar,
            aoAbrirPerfil: aoAbrirPerfil,
            aoSair: aoSair,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}