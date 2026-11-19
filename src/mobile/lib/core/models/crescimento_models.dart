/// Item do histórico de crescimento (RF-108).
///
/// Espelha `CrescimentoItemResponse` do backend:
/// `GET /api/v1/crianca/{criancaId}/crescimento`.
class CrescimentoItem {
  const CrescimentoItem({
    required this.id,
    required this.dataConsulta,
    required this.idadeMeses,
    required this.peso,
    required this.altura,
    required this.perimetroCefalico,
    this.imc,
  });

  final String id;
  final DateTime dataConsulta;

  /// Idade da criança, em meses completos, na data da consulta.
  final int idadeMeses;

  /// Peso em kg.
  final double peso;

  /// Altura em cm.
  final double altura;

  /// Perímetro cefálico em cm.
  final double perimetroCefalico;

  /// IMC (kg/m²). Nulo quando peso ou altura não foram informados.
  final double? imc;

  factory CrescimentoItem.fromJson(Map<String, dynamic> json) => CrescimentoItem(
    id: json['id'] as String? ?? '',
    dataConsulta: DateTime.parse(json['dataConsulta'] as String),
    idadeMeses: (json['idadeMeses'] as num).toInt(),
    peso: (json['peso'] as num).toDouble(),
    altura: (json['altura'] as num).toDouble(),
    perimetroCefalico: (json['perimetroCefalico'] as num).toDouble(),
    imc: (json['imc'] as num?)?.toDouble(),
  );
}
