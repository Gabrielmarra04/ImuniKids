import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/brand_colors.dart';
import 'core/models/profissional_models.dart';
import 'features/login/login_screen.dart';
import 'features/painel/painel_screen.dart';

/// Aplica a cor da marca ImuniKids (`#1C6B6B`) a um tema Forui.
///
/// Usa a factory pública `FThemeData(...)`, que deriva todos os estilos de
/// widget (botão, select, text field, header) a partir das `FColors`.
FThemeData _applyBrand(FThemeData base, {required bool touch}) => FThemeData(
  colors: base.colors.copyWith(
    primary: ImuniColors.primary,
    primaryForeground: ImuniColors.primaryForeground,
  ),
  typography: base.typography,
  touch: touch,
);

/// Temas do portal web (variante desktop, por ser uma aplicação web).
final FThemeData _lightDesktopTheme = _applyBrand(FTheme.neutral.light.desktop, touch: false);
final FThemeData _darkDesktopTheme = _applyBrand(FTheme.neutral.dark.desktop, touch: false);

/// Raiz do portal web do profissional de saúde.
class ImuniKidsWebApp extends StatelessWidget {
  const ImuniKidsWebApp({super.key, this.sessao});

  /// Sessão persistida carregada no `main()`. Presente → abre no painel;
  /// ausente/expirada → abre no login.
  final LoginResponse? sessao;

  @override
  Widget build(BuildContext context) {
    final (lightTheme, darkTheme) = (_lightDesktopTheme, _darkDesktopTheme);

    return MaterialApp(
      title: 'ImuniKids — Portal do profissional',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light, // Tema claro fixo
      supportedLocales: FLocalizations.supportedLocales,
      localizationsDelegates: const [...FLocalizations.localizationsDelegates],
      // Em Flutter Web o scroll é gerenciado pelo próprio app; escondemos a
      // scrollbar interna para o scroll ser o da página (sem barra no conteúdo).
      scrollBehavior: const MaterialScrollBehavior().copyWith(scrollbars: false),
      theme: lightTheme.toApproximateMaterialTheme(),
      darkTheme: darkTheme.toApproximateMaterialTheme(),
      builder: (context, child) => FTheme(
        data: Theme.brightnessOf(context) == .light ? lightTheme : darkTheme,
        child: FToaster(child: FTooltipGroup(child: child!)),
      ),
      home: sessao == null ? const LoginScreen() : PainelScreen(login: sessao!),
    );
  }
}
