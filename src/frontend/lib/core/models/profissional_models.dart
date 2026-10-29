/// Contratos de dados do login do profissional de saúde.
///
/// Espelham os DTOs do backend:
/// * `src/backend/DTOs/ConsultaCnsResponse.cs`
/// * `src/backend/DTOs/VinculoConsultaDto.cs`
/// * `src/backend/DTOs/LoginResponse.cs`
library;

/// Vínculo do profissional com um estabelecimento de saúde (CNES).
class Vinculo {
  const Vinculo({
    required this.cnes,
    required this.estabelecimento,
    required this.municipio,
    required this.uf,
    required this.papel,
    required this.ativo,
  });

  final String? cnes;
  final String? estabelecimento;
  final String? municipio;
  final String? uf;
  final String? papel;
  final bool ativo;

  factory Vinculo.fromJson(Map<String, dynamic> json) => Vinculo(
    cnes: json['cnes'] as String?,
    estabelecimento: json['estabelecimento'] as String?,
    municipio: json['municipio'] as String?,
    uf: json['uf'] as String?,
    papel: json['papel'] as String?,
    ativo: json['ativo'] as bool? ?? false,
  );
}

/// Resposta 200 do `POST /api/v1/auth/profissional/consulta-cns`.
class ConsultaCnsResponse {
  const ConsultaCnsResponse({required this.nome, required this.cns, required this.vinculos});

  final String? nome;
  final String? cns;
  final List<Vinculo> vinculos;

  factory ConsultaCnsResponse.fromJson(Map<String, dynamic> json) => ConsultaCnsResponse(
    nome: json['nome'] as String?,
    cns: json['cns'] as String?,
    vinculos: (json['vinculos'] as List<dynamic>? ?? [])
        .map((item) => Vinculo.fromJson(item as Map<String, dynamic>))
        .toList(),
  );
}

/// Resposta 200 do `POST /api/v1/auth/profissional/login`.
class LoginResponse {
  const LoginResponse({required this.token, required this.tipoUsuario, required this.expiraEm});

  final String token;
  final String tipoUsuario;
  final DateTime expiraEm;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    token: json['token'] as String,
    tipoUsuario: json['tipoUsuario'] as String,
    expiraEm: DateTime.parse(json['expiraEm'] as String),
  );
}

/// Resposta 201 do `POST /api/v1/auth/profissional/primeiro-acesso`.
///
/// Espelha `src/backend/DTOs/PrimeiroAcessoProfissionalResponse.cs`. Não traz
/// token: depois do cadastro o profissional faz login normalmente.
class PrimeiroAcessoResponse {
  const PrimeiroAcessoResponse({required this.id, required this.cns, required this.criadoEm});

  final String id;
  final String cns;
  final DateTime criadoEm;

  factory PrimeiroAcessoResponse.fromJson(Map<String, dynamic> json) => PrimeiroAcessoResponse(
    id: json['id'] as String,
    cns: json['cns'] as String,
    criadoEm: DateTime.parse(json['criadoEm'] as String),
  );
}
