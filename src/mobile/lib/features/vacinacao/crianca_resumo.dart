import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';

// nome e data de nascimento da criança, para exibir na tela de resumo
class CriancaResumo {
  const CriancaResumo({required this.nome, required this.dataNascimento});

  final String nome;
  final DateTime dataNascimento;

  factory CriancaResumo.fromJson(Map<String, dynamic> json) => CriancaResumo(
    nome: json['nomeCompleto'] as String,
    dataNascimento: DateTime.parse(json['dataNascimento'] as String),
  );
}

Future<CriancaResumo> buscarCriancaResumo(ApiClient api, String criancaId) async {
  final corpo = await api.get('/api/v1/crianca/$criancaId');
  if (corpo is! Map<String, dynamic>) {
    throw const ApiException(
      statusCode: 200,
      message: 'Resposta inesperada do servidor.',
    );
  }
  return CriancaResumo.fromJson(corpo);
}