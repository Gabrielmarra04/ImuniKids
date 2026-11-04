/// Contratos de dados da autorização de acesso aos dados da criança (RF-111).
library;

enum StatusAutorizacao {
  pendente,
  aprovado,
  negado,
  expirado;

  static StatusAutorizacao fromJson(String valor) =>
      StatusAutorizacao.values.firstWhere(
        (status) => status.name == valor.toLowerCase(),
        orElse: () =>
            throw FormatException('Status de autorização desconhecido: $valor'),
      );
}

DateTime? _dataOuNulo(Object? valor) =>
    valor == null ? null : DateTime.parse(valor as String);

class AutorizacaoResumo {
  const AutorizacaoResumo({
    required this.id,
    required this.status,
    this.dataExpiracao,
  });

  final String id;
  final StatusAutorizacao status;
  final DateTime? dataExpiracao;

  factory AutorizacaoResumo.fromJson(Map<String, dynamic> json) =>
      AutorizacaoResumo(
        id: json['id'] as String,
        status: StatusAutorizacao.fromJson(json['status'] as String),
        dataExpiracao: _dataOuNulo(json['dataExpiracao']),
      );
}

class CriancaEncontrada {
  const CriancaEncontrada({
    required this.id,
    required this.nomeCompleto,
    required this.dataNascimento,
    required this.responsaveis,
    this.autorizacao,
  });

  final String id;
  final String nomeCompleto;
  final DateTime dataNascimento;

  final List<String> responsaveis;

  final AutorizacaoResumo? autorizacao;

  factory CriancaEncontrada.fromJson(Map<String, dynamic> json) =>
      CriancaEncontrada(
        id: json['id'] as String,
        nomeCompleto: json['nomeCompleto'] as String,
        dataNascimento: DateTime.parse(json['dataNascimento'] as String),
        responsaveis: (json['responsaveis'] as List<dynamic>? ?? [])
            .map((item) => (item as Map<String, dynamic>)['nome'] as String)
            .toList(),
        autorizacao: json['autorizacao'] == null
            ? null
            : AutorizacaoResumo.fromJson(
                json['autorizacao'] as Map<String, dynamic>,
              ),
      );
}

class SolicitacaoDoProfissional {
  const SolicitacaoDoProfissional({
    required this.id,
    required this.criancaId,
    required this.nomeCrianca,
    required this.status,
    required this.dataSolicitacao,
    required this.prazoResposta,
    this.dataResposta,
    this.dataExpiracao,
  });

  final String id;
  final String criancaId;
  final String nomeCrianca;
  final StatusAutorizacao status;
  final DateTime dataSolicitacao;
  final DateTime prazoResposta;
  final DateTime? dataResposta;
  final DateTime? dataExpiracao;

  factory SolicitacaoDoProfissional.fromJson(Map<String, dynamic> json) =>
      SolicitacaoDoProfissional(
        id: json['id'] as String,
        criancaId: json['criancaId'] as String,
        nomeCrianca: json['nomeCrianca'] as String,
        status: StatusAutorizacao.fromJson(json['status'] as String),
        dataSolicitacao: DateTime.parse(json['dataSolicitacao'] as String),
        prazoResposta: DateTime.parse(json['prazoResposta'] as String),
        dataResposta: _dataOuNulo(json['dataResposta']),
        dataExpiracao: _dataOuNulo(json['dataExpiracao']),
      );
}

class AutorizacaoAcesso {
  const AutorizacaoAcesso({
    required this.id,
    required this.criancaId,
    required this.profissionalId,
    required this.status,
    required this.dataSolicitacao,
    required this.prazoResposta,
    this.dataResposta,
    this.dataExpiracao,
  });

  final String id;
  final String criancaId;
  final String profissionalId;
  final StatusAutorizacao status;
  final DateTime dataSolicitacao;

  final DateTime prazoResposta;
  final DateTime? dataResposta;

  final DateTime? dataExpiracao;

  factory AutorizacaoAcesso.fromJson(Map<String, dynamic> json) =>
      AutorizacaoAcesso(
        id: json['id'] as String,
        criancaId: json['criancaId'] as String,
        profissionalId: json['profissionalId'] as String,
        status: StatusAutorizacao.fromJson(json['status'] as String),
        dataSolicitacao: DateTime.parse(json['dataSolicitacao'] as String),
        prazoResposta: DateTime.parse(json['prazoResposta'] as String),
        dataResposta: _dataOuNulo(json['dataResposta']),
        dataExpiracao: _dataOuNulo(json['dataExpiracao']),
      );
}
