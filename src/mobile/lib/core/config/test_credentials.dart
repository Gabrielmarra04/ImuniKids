/// CREDENCIAIS DE TESTE — RF-102 (fase 1).
///
/// Conta criada via `POST /api/v1/auth/responsavel/cadastro` contra o backend
/// local (Docker, porta 5050). Pré-preenche os inputs da tela de login para
/// agilizar a validação em emulador/aparelho.
///
/// ATENÇÃO: remover antes do release de produção.
class TestCredentials {
  TestCredentials._();

  static const String email = 'responsavel@imunikids.com';

  static const String senha = 'Teste123';
}
