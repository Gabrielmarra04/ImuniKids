import '../../core/api/api_exception.dart';
import '../../core/api/marcos_desenvolvimento_api.dart';
import '../../core/models/marcos_desenvolvimento_models.dart';

typedef CriarMarcosDesenvolvimentoApi = MarcosDesenvolvimentoApi Function(
  String baseUrl,
  String token,
);

MarcosDesenvolvimentoApi criarMarcosDesenvolvimentoApiPadrao(
  String baseUrl,
  String token,
) => MarcosDesenvolvimentoApi(baseUrl: baseUrl, token: token);

Future<List<AvaliacaoMarcosDesenvolvimento>> carregarMarcosDesenvolvimento({
  required String token,
  required String criancaId,
  required Future<String?> Function() resolverServidor,
  required CriarMarcosDesenvolvimentoApi criarApi,
}) async {
  final servidor = await resolverServidor();

  if (servidor == null) {
    throw const ApiException(
      statusCode: 0,
      message: 'Servidor não encontrado. Verifique a conexão.',
    );
  }

  final api = criarApi(servidor, token);

  try {
    return await api.listar(criancaId);
  } finally {
    api.close();
  }
}

String mensagemErroMarcosDesenvolvimento(Object erro) {
  if (erro is ApiException) {
    if (erro.statusCode == 401) {
      return 'Sua sessão expirou. Entre novamente.';
    }
    if (erro.statusCode == 403) {
      return 'Você não tem acesso aos dados desta criança.';
    }
    if (erro.statusCode == 404) {
      return 'Criança não encontrada.';
    }
    return erro.message;
  }

  return 'Não foi possível conectar ao servidor.';
}
