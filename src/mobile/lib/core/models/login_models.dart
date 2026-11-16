/// Contratos de dados da autenticação do responsável.
///
/// Espelham os DTOs do backend (fonte da verdade):
/// * `src/backend/DTOs/LoginResponsavelRequest.cs`
/// * `src/backend/DTOs/LoginResponse.cs`
/// * `src/backend/DTOs/CadastroResponsavelRequest.cs`
/// * `src/backend/DTOs/CadastroResponsavelResponse.cs`
///
/// A serialização do ASP.NET Core usa camelCase (`email`, `senha`…), então
/// as chaves aqui seguem o mesmo padrão.
library;

/// Corpo do `POST /api/v1/auth/responsavel/login`.
class LoginRequest {
  const LoginRequest({required this.email, required this.senha});

  final String email;
  final String senha;

  Map<String, dynamic> toJson() => {'email': email, 'senha': senha};
}

/// Resposta 200 do `POST /api/v1/auth/responsavel/login`.
class LoginResponse {
  const LoginResponse({
    required this.token,
    required this.tipoUsuario,
    required this.expiraEm,
  });

  /// JWT usado em todas as chamadas autenticadas (ver RNF-203).
  final String token;

  /// Papel do usuário autenticado (ex.: `Responsavel`).
  final String tipoUsuario;

  /// Momento de expiração do token.
  final DateTime expiraEm;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    token: json['token'] as String,
    tipoUsuario: json['tipoUsuario'] as String,
    expiraEm: DateTime.parse(json['expiraEm'] as String),
  );
}

/// Corpo do `POST /api/v1/auth/responsavel/cadastro`.
///
/// O backend normaliza CPF/telefone (remove não dígitos) e valida:
/// nome (3–120), parentesco (3–40), CPF com dígito verificador, telefone com
/// 10 ou 11 dígitos, e-mail válido e senha com ao menos 6 caracteres.
class CadastroResponsavelRequest {
  const CadastroResponsavelRequest({
    required this.nomeCompleto,
    required this.cpf,
    required this.parentesco,
    required this.email,
    required this.telefone,
    required this.senha,
  });

  final String nomeCompleto;
  final String cpf;
  final String parentesco;
  final String email;
  final String telefone;
  final String senha;

  Map<String, dynamic> toJson() => {
    'nomeCompleto': nomeCompleto,
    'cpf': cpf,
    'parentesco': parentesco,
    'email': email,
    'telefone': telefone,
    'senha': senha,
  };
}

/// Resposta 201 do `POST /api/v1/auth/responsavel/cadastro`.
///
/// Não inclui token: após o cadastro o responsável volta ao login para
/// autenticar (o backend só emite JWT na rota de login).
class CadastroResponsavelResponse {
  const CadastroResponsavelResponse({
    required this.id,
    required this.nomeCompleto,
    required this.cpf,
    required this.parentesco,
    required this.email,
    required this.telefone,
    required this.criadoEm,
  });

  final String id;
  final String nomeCompleto;
  final String cpf;
  final String parentesco;
  final String email;
  final String telefone;
  final DateTime criadoEm;

  factory CadastroResponsavelResponse.fromJson(Map<String, dynamic> json) =>
      CadastroResponsavelResponse(
        id: json['id'] as String,
        nomeCompleto: json['nomeCompleto'] as String,
        cpf: json['cpf'] as String,
        parentesco: json['parentesco'] as String,
        email: json['email'] as String,
        telefone: json['telefone'] as String,
        criadoEm: DateTime.parse(json['criadoEm'] as String),
      );
}
