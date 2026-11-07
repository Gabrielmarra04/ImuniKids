/// Configuração de acesso à API do backend.
///
/// O front web roda no navegador e fala com o backend exposto pelo Docker na
/// porta 5050. Em desenvolvimento o padrão é `http://localhost:5050`.
///
/// Para apontar para outro endereço (ex.: servidor da equipe):
///
/// ```shell
/// flutter run -d chrome --dart-define=IMUNIKIDS_API_URL=http://192.168.15.117:5050
/// ```
class ApiConfig {
  ApiConfig._();

  static const String _configured = String.fromEnvironment('IMUNIKIDS_API_URL');

  /// URL base da API (sem barra final).
  ///
  /// * `IMUNIKIDS_API_URL=same-origin` → usa a origem atual da página (quando o
  ///   próprio backend serve o Flutter Web na raiz `/`, no Docker);
  /// * `IMUNIKIDS_API_URL=http://...` → endereço explícito;
  /// * ausente → `http://localhost:5050` (modo dev com `flutter run`).
  static String get baseUrl {
    if (_configured == 'same-origin') return Uri.base.origin;
    if (_configured.isNotEmpty) return _configured;
    return 'http://localhost:5050';
  }

  static const String consultaCnsPath =
      '/api/v1/auth/profissional/consulta-cns';
  static const String loginPath = '/api/v1/auth/profissional/login';
  static const String primeiroAcessoPath =
      '/api/v1/auth/profissional/primeiro-acesso';

  // RF-111: autorização de acesso aos dados da criança.
  static const String buscaCriancaPath = '/api/v1/crianca/busca';
  static const String solicitacoesDoProfissionalPath =
      '/api/v1/profissional/autorizacao';

  static String autorizacaoPath(String criancaId) =>
      '/api/v1/crianca/${Uri.encodeComponent(criancaId)}/autorizacao';

  static String situacaoAutorizacaoPath(
    String criancaId,
    String autorizacaoId,
  ) => '${autorizacaoPath(criancaId)}/${Uri.encodeComponent(autorizacaoId)}';

  static String criancaPath(String criancaId) =>
      '/api/v1/crianca/${Uri.encodeComponent(criancaId)}';

  static String vacinacaoPath(String criancaId) =>
      '/api/v1/crianca/${Uri.encodeComponent(criancaId)}/vacinacao';

  static const String alertaCampanhaPath = '/api/v1/campanha/alerta';
}
