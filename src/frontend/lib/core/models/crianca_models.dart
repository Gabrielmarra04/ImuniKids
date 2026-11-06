/// Identificação da criança exibida junto aos dados de saúde.
library;

class CriancaDetalhe {
  const CriancaDetalhe({
    required this.id,
    required this.nomeCompleto,
    required this.cpf,
    required this.dataNascimento,
    required this.sexo,
    required this.responsaveis,
    this.alergia,
  });

  final String id;
  final String nomeCompleto;

  final String cpf;
  final DateTime dataNascimento;

  final String sexo;

  final String? alergia;

  final List<String> responsaveis;

  factory CriancaDetalhe.fromJson(Map<String, dynamic> json) {
    final alergia = (json['alergia'] as String?)?.trim();
    return CriancaDetalhe(
      id: json['id'] as String,
      nomeCompleto: json['nomeCompleto'] as String,
      cpf: json['cpf'] as String,
      dataNascimento: DateTime.parse(json['dataNascimento'] as String),
      sexo: json['sexo'] as String,
      alergia: alergia == null || alergia.isEmpty ? null : alergia,
      responsaveis: (json['responsaveis'] as List<dynamic>? ?? [])
          .map((item) => (item as Map<String, dynamic>)['nome'] as String)
          .toList(),
    );
  }
}
