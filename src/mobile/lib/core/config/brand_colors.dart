import 'dart:ui' show Color;

/// Paleta da marca ImuniKids.
///
/// Mesma paleta usada no portal web (`src/frontend/lib/core/config/brand_colors.dart`)
/// e no app mobile. A cor principal `#1C6B6B` (verde-petróleo) foi definida pelo
/// time e é aplicada ao tema Forui em `lib/app.dart` via `FColors.copyWith`, e os
/// widgets derivam os estados a partir dela:
/// * `FButton` (variante primary) — base, hover/pressed e disabled derivam de
///   `colors.primary` (ver `forui/src/widgets/button/button.dart`);
/// * Títulos das telas — `context.theme.colors.primary`;
/// * Links/CTAs de texto ("Criar conta", "Entrar") — `context.theme.colors.primary`.
class ImuniColors {
  ImuniColors._();

  /// Cor principal da marca (`#1C6B6B`).
  static const Color primary = Color(0xFF1C6B6B);

  /// Cor de texto/ícones sobre a cor principal (contraste AA no fundo escuro).
  static const Color primaryForeground = Color(0xFFFFFFFF);

  /// Âmbar do logotipo "ImuniKids" (mesmo valor do portal web, `#F59E0B`).
  ///
  /// Uso restrito à marca do título: sobre fundo claro o contraste é baixo
  /// (~2,1:1 no branco), então não serve para texto de corpo.
  static const Color accent = Color(0xFFF59E0B);

  /// Verde-escuro dos títulos de cartão e de tela (paridade com o portal web).
  static const Color primaryDark = Color(0xFF123F3F);

  /// Fundo branco dos cartões.
  static const Color card = Color(0xFFFFFFFF);

  /// Borda fina de cartões e campos.
  static const Color border = Color(0xFFE2E2E1);

  /// Texto secundário (legendas, textos de apoio e links desabilitados).
  static const Color textMuted = Color(0xFF999995);
}
