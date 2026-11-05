class MarcoAvaliadoModel {
  const MarcoAvaliadoModel({required this.descricao, required this.atingido});

  final String descricao;
  final bool atingido;

  factory MarcoAvaliadoModel.fromJson(Map<String, dynamic> json) {
    return MarcoAvaliadoModel(
      descricao: json['descricao'] as String? ?? '',
      atingido: json['atingido'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'descricao': descricao,
    'atingido': atingido,
  };
}

class MarcoDesenvolvimentoModel {
  const MarcoDesenvolvimentoModel({
    required this.id,
    required this.faixaEtaria,
    required this.dataAvaliacao,
    required this.marcos,
    this.observacoes,
    required this.profissionalId,
  });

  final String id;
  final String faixaEtaria;
  final DateTime dataAvaliacao;
  final List<MarcoAvaliadoModel> marcos;
  final String? observacoes;
  final String profissionalId;

  factory MarcoDesenvolvimentoModel.fromJson(Map<String, dynamic> json) {
    return MarcoDesenvolvimentoModel(
      id: json['id'] as String,
      faixaEtaria: json['faixaEtaria'] as String? ?? '',
      dataAvaliacao: DateTime.parse(json['dataAvaliacao'] as String),
      marcos: (json['marcos'] as List<dynamic>? ?? [])
          .map(
            (item) => MarcoAvaliadoModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      observacoes: json['observacoes'] as String?,
      profissionalId: json['profissionalId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'faixaEtaria': faixaEtaria,
    'dataAvaliacao':
        '${dataAvaliacao.year.toString().padLeft(4, '0')}-'
        '${dataAvaliacao.month.toString().padLeft(2, '0')}-'
        '${dataAvaliacao.day.toString().padLeft(2, '0')}',
    'marcos': marcos.map((marco) => marco.toJson()).toList(),
    'observacoes': observacoes,
  };
}
