/// Contratos de dados da autenticação do responsável.
///
/// Espelham os DTOs do backend (fonte da verdade):
/// * `src/backend/DTOs/LoginResponsavelRequest.cs`
/// * `src/backend/DTOs/LoginResponse.cs`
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
