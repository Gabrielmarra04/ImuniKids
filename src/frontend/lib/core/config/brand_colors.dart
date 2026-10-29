import 'dart:ui' show Color;

/// Paleta da marca ImuniKids.
///
/// Mesma cor principal usada no app mobile (`#1C6B6B`), aplicada ao tema Forui
/// em `lib/app.dart`.
class ImuniColors {
  ImuniColors._();

  /// Cor principal da marca (`#1C6B6B`).
  static const Color primary = Color(0xFF1C6B6B);

  /// Cor de texto/ícones sobre a cor principal.
  static const Color primaryForeground = Color(0xFFFFFFFF);

  /// Verde-escuro dos títulos.
  static const Color primaryDark = Color(0xFF123F3F);

  /// Âmbar do logotipo "ImuniKids" no portal web (Figma, `#F59E0B`).
  ///
  /// Uso restrito à marca do título: sobre fundo claro o contraste é baixo
  /// (~2,1:1 no branco), então não serve para texto de corpo.
  static const Color accent = Color(0xFFF59E0B);

  /// Verde dos selos de sucesso (vacina em dia).
  static const Color success = Color(0xFF4BCAA1);

  /// Laranja dos selos de alerta (vacina atrasada, pendência).
  static const Color warning = Color(0xFFEE946B);

  /// Fundo cinza claro da área de conteúdo.
  static const Color background = Color(0xFFEFEFEF);

  /// Fundo branco dos cartões.
  static const Color card = Color(0xFFFFFFFF);

  /// Borda fina de cartões e campos.
  static const Color border = Color(0xFFE2E2E1);

  /// Texto secundário (labels, legendas).
  static const Color textMuted = Color(0xFF999995);
}

