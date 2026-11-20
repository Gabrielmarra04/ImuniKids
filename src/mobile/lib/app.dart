import 'package:flutter/foundation.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/brand_colors.dart';
import 'core/models/login_models.dart';
import 'features/home/home_screen.dart';
import 'features/login/login_screen.dart';

/// Reconstrói o tema base com a cor da marca ImuniKids (`#1C6B6B`).
///
/// A factory pública `FThemeData(...)` (tema_data.dart) deriva TODOS os
/// estilos de widget a partir das `FColors` fornecidas — inclusive `FButton`
/// (fundo `primary`, hover/pressed `colors.hover(primary)`, disabled
/// `colors.disable(primary)`). A tipografia do tema base é reaproveitada
/// (só contém tamanhos/alturas, sem cores) e o `FStyle` do base preserva
/// raios de borda e iconografia.
///
/// Temas são construídos uma única vez (finals de módulo) e não por build:
/// temas Forui animam entre si e exigem igualdade determinística entre
/// reconstruções (ver "Equality" em https://forui.dev/docs/concepts/themes).
FThemeData _applyBrand(FThemeData base, {required bool touch}) => FThemeData(
  colors: base.colors.copyWith(
    primary: ImuniColors.primary,
    primaryForeground: ImuniColors.primaryForeground,
  ),
  typography: base.typography,
  touch: touch,
);

final FThemeData _lightTouchTheme = _applyBrand(
  FTheme.neutral.light.touch,
  touch: true,
);
final FThemeData _darkTouchTheme = _applyBrand(
  FTheme.neutral.dark.touch,
  touch: true,
);
final FThemeData _lightDesktopTheme = _applyBrand(
  FTheme.neutral.light.desktop,
  touch: false,
);
final FThemeData _darkDesktopTheme = _applyBrand(
  FTheme.neutral.dark.desktop,
  touch: false,
);

/// Raiz do app ImuniKids (módulo do responsável — RF-102/RF-116).
///
/// O Forui é construído em cima de [material_ui] (pacote que embute uma
/// cópia do Material do Flutter). Por isso os widgets de app (`MaterialApp`,
/// `Theme`, `Text`) vêm de `package:material_ui/material_ui.dart`, seguindo o
/// padrão oficial em https://forui.dev/docs/getting-started.
class ImuniKidsApp extends StatelessWidget {
  const ImuniKidsApp({super.key, this.sessao});

  /// Sessão válida carregada do armazenamento local em `main()`.
  ///
  /// Presente → abre direto no painel logado (tela inicial). Ausente ou
  /// expirada → abre na tela de login.
  final LoginResponse? sessao;

  @override
  Widget build(BuildContext context) {
    // Forui: tema "touch" para plataformas móveis, "desktop" para o restante.
    final (lightTheme, darkTheme) =
        const <TargetPlatform>{
          .android,
          .iOS,
          .fuchsia,
        }.contains(defaultTargetPlatform)
        ? (_lightTouchTheme, _darkTouchTheme)
        : (_lightDesktopTheme, _darkDesktopTheme);

    return MaterialApp(
      title: 'ImuniKids',
      supportedLocales: FLocalizations.supportedLocales,
      localizationsDelegates: const [...FLocalizations.localizationsDelegates],
      theme: lightTheme.toApproximateMaterialTheme(),
      darkTheme: darkTheme.toApproximateMaterialTheme(),
      builder: (context, child) => FTheme(
        data: Theme.brightnessOf(context) == .light ? lightTheme : darkTheme,
        child: FToaster(child: FTooltipGroup(child: child!)),
      ),
      home: sessao == null ? const LoginScreen() : HomeScreen(login: sessao!),
    );
  }
}
