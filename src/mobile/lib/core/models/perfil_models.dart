/// Contratos de dados do perfil do responsável (RF-117).
library;

class PerfilResponsavel {
  const PerfilResponsavel({
    required this.id,
    required this.nomeCompleto,
    required this.cpf,
    required this.parentesco,
    required this.email,
    required this.telefone,
  });

  final String id;
  final String nomeCompleto;

  final String cpf;
  final String parentesco;
  final String email;

  final String telefone;

  factory PerfilResponsavel.fromJson(Map<String, dynamic> json) =>
      PerfilResponsavel(
        id: json['id'] as String? ?? '',
        nomeCompleto: json['nomeCompleto'] as String? ?? '',
        cpf: json['cpf'] as String? ?? '',
        parentesco: json['parentesco'] as String? ?? '',
        email: json['email'] as String? ?? '',
        telefone: json['telefone'] as String? ?? '',
      );

  String get cpfFormatado {
    if (cpf.length != 11) return cpf;
    return '${cpf.substring(0, 3)}.${cpf.substring(3, 6)}.${cpf.substring(6, 9)}-${cpf.substring(9)}';
  }

  String get telefoneFormatado {
    if (telefone.length == 11) {
      return '(${telefone.substring(0, 2)}) ${telefone.substring(2, 7)}-${telefone.substring(7)}';
    }
    if (telefone.length == 10) {
      return '(${telefone.substring(0, 2)}) ${telefone.substring(2, 6)}-${telefone.substring(6)}';
    }
    return telefone;
  }
}

class AtualizarPerfilRequest {
  const AtualizarPerfilRequest({
    required this.nomeCompleto,
    required this.email,
    required this.telefone,
  });

  final String nomeCompleto;
  final String email;

  final String telefone;

  Map<String, dynamic> toJson() => {
    'nomeCompleto': nomeCompleto,
    'email': email,
    'telefone': telefone,
  };
}
