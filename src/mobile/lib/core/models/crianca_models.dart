/// Dados usados no cadastro/edição da criança e nas respostas da API.
library;

/// Payload enviado para `POST /api/v1/crianca/cadastro` e
/// `PUT /api/v1/crianca/{criancaId}` (mesmo contrato `CadastroCriancaRequest`).
class DadosCriancaForm {
  const DadosCriancaForm({
    required this.nomeCompleto,
    required this.dataNascimento,
    required this.sexo,
    required this.cpf,
    this.alergia,
  });

  final String nomeCompleto;

  /// Data no formato `AAAA-MM-DD` (contrato do backend).
  final String dataNascimento;

  /// `feminino` ou `masculino`.
  final String sexo;

  /// CPF com 11 dígitos, sem máscara.
  final String cpf;

  final String? alergia;

  Map<String, Object?> toJson() => {
    'nomeCompleto': nomeCompleto,
    'dataNascimento': dataNascimento,
    'sexo': sexo,
    'cpf': cpf,
    'alergia': alergia,
  };
}

/// Resposta de `GET /api/v1/crianca/{id}` e das rotas de cadastro/edição
/// (`CriancaResponse` no backend).
class CriancaDetalhe {
  const CriancaDetalhe({
    required this.id,
    required this.nomeCompleto,
    required this.dataNascimento,
    required this.sexo,
    required this.cpf,
    this.alergia,
  });

  final String id;
  final String nomeCompleto;

  /// Data no formato `AAAA-MM-DD`.
  final String dataNascimento;

  final String sexo;
  final String cpf;
  final String? alergia;

  factory CriancaDetalhe.fromJson(Map<String, dynamic> json) => CriancaDetalhe(
    id: json['id'] as String? ?? '',
    nomeCompleto: json['nomeCompleto'] as String? ?? '',
    dataNascimento: json['dataNascimento'] as String? ?? '',
    sexo: json['sexo'] as String? ?? '',
    cpf: json['cpf'] as String? ?? '',
    alergia: json['alergia'] as String?,
  );
}
