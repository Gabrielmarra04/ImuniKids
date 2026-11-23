/// Avaliação de marcos do desenvolvimento de uma criança.
class AvaliacaoMarcosDesenvolvimento {
  const AvaliacaoMarcosDesenvolvimento({
    required this.id,
    required this.faixaEtaria,
    required this.dataAvaliacao,
    required this.marcos,
    this.observacoes,
  });

  final String id;
  final String faixaEtaria;
  final DateTime dataAvaliacao;
  final List<MarcoDesenvolvimentoItem> marcos;
  final String? observacoes;

  factory AvaliacaoMarcosDesenvolvimento.fromJson(Map<String, dynamic> json) =>
      AvaliacaoMarcosDesenvolvimento(
        id: json['id'] as String? ?? '',
        faixaEtaria: json['faixaEtaria'] as String? ?? '',
        dataAvaliacao: DateTime.parse(json['dataAvaliacao'] as String),
        marcos: (json['marcos'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(MarcoDesenvolvimentoItem.fromJson)
            .toList(),
        observacoes: json['observacoes'] as String?,
      );
}

/// Marco individual avaliado pelo profissional de saúde.
class MarcoDesenvolvimentoItem {
  const MarcoDesenvolvimentoItem({
    required this.descricao,
    required this.atingido,
  });

  final String descricao;
  final bool atingido;

  factory MarcoDesenvolvimentoItem.fromJson(Map<String, dynamic> json) =>
      MarcoDesenvolvimentoItem(
        descricao: json['descricao'] as String? ?? '',
        atingido: json['atingido'] as bool? ?? false,
      );
}
