import '../../core/api/api_exception.dart';
import '../../core/api/historico_api.dart';
import '../../core/models/historico_models.dart';

typedef CriarHistoricoApi = HistoricoApi Function(String baseUrl, String token);

HistoricoApi criarHistoricoApiPadrao(String baseUrl, String token) =>
    HistoricoApi(baseUrl: baseUrl, token: token);

Future<List<ConsultaHistorico>> carregarHistorico({
  required String token,
  required String criancaId,
  required Future<String?> Function() resolverServidor,
  required CriarHistoricoApi criarApi,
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

String mensagemErroHistorico(Object erro) {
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

const _mesesCurtos = [
  'JAN',
  'FEV',
  'MAR',
  'ABR',
  'MAI',
  'JUN',
  'JUL',
  'AGO',
  'SET',
  'OUT',
  'NOV',
  'DEZ',
];

const _mesesLongos = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

String _dois(int n) => n.toString().padLeft(2, '0');

/// "14 AGO 2026"
String dataDaLista(DateTime d) =>
    '${_dois(d.day)} ${_mesesCurtos[d.month - 1]} ${d.year}';

/// "14 de agosto de 2026"
String dataPorExtenso(DateTime d) =>
    '${d.day} de ${_mesesLongos[d.month - 1]} de ${d.year}';

/// "09:42"
String hora(DateTime d) => '${_dois(d.hour)}:${_dois(d.minute)}';

/// Título da tela de detalhes
String tituloDaConsulta(ConsultaHistorico consulta) {
  final data = dataPorExtenso(consulta.data);
  final liberadoEm = consulta.liberadoEm;
  return liberadoEm == null ? data : '$data às ${hora(liberadoEm)}';
}

String idadePorExtenso(int meses) {
  if (meses < 0) meses = 0;
  final anos = meses ~/ 12;
  final resto = meses % 12;

  String emMeses(int m) => m == 1 ? '1 mês' : '$m meses';
  String emAnos(int a) => a == 1 ? '1 ano' : '$a anos';

  if (anos == 0) return emMeses(resto);
  if (resto == 0) return emAnos(anos);
  return '${emAnos(anos)} e ${emMeses(resto)}';
}

int mesesDesde(DateTime nascimento, [DateTime? agora]) {
  final hoje = agora ?? DateTime.now();
  var meses =
      (hoje.year - nascimento.year) * 12 + hoje.month - nascimento.month;
  if (hoje.day < nascimento.day) meses--;
  return meses < 0 ? 0 : meses;
}

String medida(double v) {
  final texto = v.toStringAsFixed(1).replaceAll('.', ',');
  return texto.endsWith(',0') ? texto.substring(0, texto.length - 2) : texto;
}

String descricaoDoArquivo(AnexoDaConsulta anexo) {
  final tipo = switch (anexo.tipoConteudo) {
    'application/pdf' => 'PDF',
    'image/png' => 'PNG',
    'image/jpeg' => 'JPG',
    _ => 'Arquivo',
  };
  final bytes = anexo.tamanhoBytes;
  final tamanho = bytes >= 1024 * 1024
      ? '${medida(bytes / (1024 * 1024))} MB'
      : '${(bytes / 1024).ceil()} KB';
  return '$tipo · $tamanho';
}
