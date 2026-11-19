import '../../core/api/api_exception.dart';
import '../../core/api/crescimento_api.dart';
import '../../core/models/crescimento_models.dart';
import 'grafico_linha.dart';

// cria a API de crescimento (trocada nos testes)
typedef CriarCrescimentoApi = CrescimentoApi Function(String baseUrl, String token);

CrescimentoApi criarCrescimentoApiPadrao(String baseUrl, String token) =>
    CrescimentoApi(baseUrl: baseUrl, token: token);

// resolve o servidor, busca o histórico e fecha o cliente
Future<List<CrescimentoItem>> carregarCrescimento({
  required String token,
  required String criancaId,
  required Future<String?> Function() resolverServidor,
  required CriarCrescimentoApi criarApi,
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

String mensagemErroCrescimento(Object erro) {
  if (erro is ApiException) {
    if (erro.statusCode == 401) return 'Sua sessão expirou. Entre novamente.';
    if (erro.statusCode == 403) {
      return 'Você não tem acesso aos dados desta criança.';
    }
    if (erro.statusCode == 404) return 'Criança não encontrada.';
    return erro.message;
  }
  return 'Não foi possível conectar ao servidor.';
}

class Indicador {
  const Indicador({required this.nome, required this.titulo, required this.valor});

  final String nome;
  final String titulo;
  final double? Function(CrescimentoItem) valor;
}

final List<Indicador> indicadoresCrescimento = [
  Indicador(nome: 'Peso', titulo: 'Peso (kg)', valor: (i) => i.peso),
  Indicador(nome: 'Altura', titulo: 'Altura (cm)', valor: (i) => i.altura),
  Indicador(nome: 'IMC', titulo: 'IMC (kg/m²)', valor: (i) => i.imc),
  Indicador(
    nome: 'Perímetro cefálico',
    titulo: 'Perímetro cefálico (cm)',
    valor: (i) => i.perimetroCefalico,
  ),
];

String _dois(int n) => n.toString().padLeft(2, '0');

String dataCompleta(DateTime d) => '${_dois(d.day)}/${_dois(d.month)}/${d.year}';

// dd/MM/aa, cabe no eixo do gráfico
String dataCurta(DateTime d) =>
    '${_dois(d.day)}/${_dois(d.month)}/${_dois(d.year % 100)}';

String numero(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

// um ponto por medição, na ordem recebida
List<PontoGrafico> pontosDe(List<CrescimentoItem> itens, Indicador indicador) {
  final pontos = <PontoGrafico>[];
  for (final i in itens) {
    final v = indicador.valor(i);
    if (v != null) pontos.add(PontoGrafico(dataCurta(i.dataConsulta), v));
  }
  return pontos;
}
