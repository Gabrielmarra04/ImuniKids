import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:imunikids_web/core/layout/layout_base.dart';

/// Marca o conteúdo do corpo para medir onde a coluna de cartões começa/termina.
const _conteudoKey = Key('conteudo-do-corpo');

Widget _layout() => MaterialApp(
  home: Scaffold(
    body: LayoutBase(
      nomeUsuario: 'VINICIUS RODRIGUES BLANCO VIEIRA',
      aoBuscar: (_) {},
      aoAbrirPerfil: () {},
      aoSair: () {},
      child: SizedBox(
        key: _conteudoKey,
        width: double.infinity,
        height: 100,
      ),
    ),
  ),
);

void main() {
  testWidgets('cabeçalho e corpo compartilham o mesmo limite horizontal em tela larga', (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_layout());
    await tester.pump();

    // Conteúdo limitado a 1100 e centralizado em (1600 - 48).
    final corpo = find.byKey(_conteudoKey);
    expect(tester.getSize(corpo).width, 1100);
    expect(tester.getTopLeft(corpo).dx, moreOrLessEquals(250, epsilon: 0.01));

    // Logo à esquerda e perfil à direita alinhados às bordas dos cartões.
    final logo = tester.getTopLeft(find.text('ImuniKids')).dx;
    expect(logo, moreOrLessEquals(tester.getTopLeft(corpo).dx, epsilon: 0.01));

    final fimPerfil = tester.getTopRight(find.byIcon(Icons.account_circle_outlined)).dx;
    expect(fimPerfil, moreOrLessEquals(tester.getTopRight(corpo).dx, epsilon: 0.01));
  });

  testWidgets('em tela estreita cabeçalho e corpo continuam alinhados à margem de 24', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_layout());
    await tester.pump();

    final corpo = find.byKey(_conteudoKey);
    expect(tester.getSize(corpo).width, 800 - 48);
    expect(tester.getTopLeft(corpo).dx, moreOrLessEquals(24, epsilon: 0.01));

    expect(tester.getTopLeft(find.text('ImuniKids')).dx, moreOrLessEquals(24, epsilon: 0.01));
    expect(
      tester.getTopRight(find.byIcon(Icons.account_circle_outlined)).dx,
      moreOrLessEquals(tester.getTopRight(corpo).dx, epsilon: 0.01),
    );
  });
}
