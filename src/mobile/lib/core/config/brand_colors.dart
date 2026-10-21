import 'dart:ui' show Color;

/// Paleta da marca ImuniKids.
///
/// A cor principal `#1C6B6B` (verde-petróleo) foi definida pelo time. Ela é
/// aplicada ao tema Forui em `lib/app.dart` via `FColors.copyWith`, e os
/// widgets derivam os estados a partir dela:
/// * `FButton` (variante primary) — base, hover/pressed e disabled derivam de
///   `colors.primary` (ver `forui/src/widgets/button/button.dart`);
/// * Títulos das telas — `context.theme.colors.primary`;
/// * Links/CTAs de texto (RF-102 fase 2: "Criar conta", "Esqueci a senha") —
///   usar sempre `context.theme.colors.primary`.
class ImuniColors {
  ImuniColors._();

  /// Cor principal da marca (`#1C6B6B`).
  static const Color primary = Color(0xFF1C6B6B);

  /// Cor de texto/ícones sobre a cor principal (contraste AA no fundo escuro).
  static const Color primaryForeground = Color(0xFFFFFFFF);
}
