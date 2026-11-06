import 'api_exception.dart';

/// Erros de acesso aos dados de saúde da criança (RF-111).
extension AcessoNegado on ApiException {
  /// O responsável não liberou o acesso a esta criança.
  bool get ehAcessoNegado => statusCode == 403;

  String get mensagemAcessoNegado => switch (errorCode) {
    'AUTORIZACAO_EXPIRADA' =>
      'A liberação de acesso a esta criança expirou. '
          'Busque a criança pelo CPF e solicite um novo acesso ao responsável.',
    'AUTORIZACAO_NAO_CONCEDIDA' =>
      'O responsável ainda não liberou o seu acesso aos dados desta criança.',
    _ => 'Você não possui permissão para acessar os dados desta criança.',
  };
}
