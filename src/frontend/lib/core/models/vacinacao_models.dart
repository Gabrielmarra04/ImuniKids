/// Contrato de dados do histórico de vacinação da criança (RF-104).
/// (`GET /api/v1/crianca/{criancaId}/vacinacao`).
library;

class Vacinacao {
  const Vacinacao({
    required this.id,
    required this.vacina,
    required this.dataAplicacao,
    required this.lote,
    required this.dose,
    this.profissionalNome,
  });

  final String id;
  final String vacina;

  final DateTime dataAplicacao;

  final String lote;
  final String dose;

  final String? profissionalNome;

  factory Vacinacao.fromJson(Map<String, dynamic> json) {
    final profissional = json['profissional'] as Map<String, dynamic>?;
    return Vacinacao(
      id: json['id'] as String,
      vacina: json['vacina'] as String,
      dataAplicacao: DateTime.parse(json['dataAplicacao'] as String),
      lote: json['lote'] as String? ?? '',
      dose: json['dose'] as String? ?? '',
      profissionalNome: profissional?['nome'] as String?,
    );
  }
}
