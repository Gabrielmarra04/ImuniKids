/// RF-119: uma consulta do histórico da criança.
class ConsultaHistorico {
  const ConsultaHistorico({
    required this.data,
    required this.idadeMeses,
    required this.profissionalId,
    this.profissionalNome,
    this.liberadoEm,
    this.cnes,
    this.estabelecimento,
    this.vacinas = const [],
    this.crescimento,
    this.marcos = const [],
    this.anexos = const [],
  });

  final DateTime data;

  final DateTime? liberadoEm;

  final int idadeMeses;
  final String profissionalId;
  final String? profissionalNome;
  final String? cnes;
  final String? estabelecimento;
  final List<VacinaDaConsulta> vacinas;
  final CrescimentoDaConsulta? crescimento;
  final List<MarcoDaConsulta> marcos;
  final List<AnexoDaConsulta> anexos;

  String get resumo {
    final partes = <String>[
      if (vacinas.isNotEmpty)
        '${vacinas.length} ${vacinas.length == 1 ? 'vacina' : 'vacinas'}',
      if (crescimento != null) 'crescimento',
      if (marcos.isNotEmpty) 'marcos',
      if (anexos.isNotEmpty)
        '${anexos.length} ${anexos.length == 1 ? 'anexo' : 'anexos'}',
    ];
    return partes.join(' · ');
  }

  factory ConsultaHistorico.fromJson(Map<String, dynamic> json) {
    final profissional = json['profissional'];
    final dadosProfissional = profissional is Map<String, dynamic>
        ? profissional
        : const {};
    final liberadoEm = json['liberadoEm'] as String?;

    return ConsultaHistorico(
      data: DateTime.parse(json['data'] as String),
      liberadoEm: liberadoEm == null ? null : _emBrasilia(liberadoEm),
      idadeMeses: (json['idadeMeses'] as num?)?.toInt() ?? 0,
      profissionalId: dadosProfissional['id'] as String? ?? '',
      profissionalNome: _texto(dadosProfissional['nome']),
      cnes: _texto(json['cnes']),
      estabelecimento: _texto(json['estabelecimento']),
      vacinas: _lista(json['vacinas'], VacinaDaConsulta.fromJson),
      crescimento: json['crescimento'] is Map<String, dynamic>
          ? CrescimentoDaConsulta.fromJson(
              json['crescimento'] as Map<String, dynamic>,
            )
          : null,
      marcos: _lista(json['marcos'], MarcoDaConsulta.fromJson),
      anexos: _lista(json['anexos'], AnexoDaConsulta.fromJson),
    );
  }
}

class VacinaDaConsulta {
  const VacinaDaConsulta({
    required this.id,
    required this.vacina,
    required this.dose,
    required this.lote,
  });

  final String id;
  final String vacina;
  final String dose;
  final String lote;

  factory VacinaDaConsulta.fromJson(Map<String, dynamic> json) =>
      VacinaDaConsulta(
        id: json['id'] as String? ?? '',
        vacina: json['vacina'] as String? ?? '',
        dose: json['dose'] as String? ?? '',
        lote: json['lote'] as String? ?? '',
      );
}

class CrescimentoDaConsulta {
  const CrescimentoDaConsulta({
    required this.peso,
    required this.altura,
    required this.perimetroCefalico,
    this.imc,
  });

  final double peso;
  final double altura;
  final double perimetroCefalico;
  final double? imc;

  factory CrescimentoDaConsulta.fromJson(Map<String, dynamic> json) =>
      CrescimentoDaConsulta(
        peso: (json['peso'] as num?)?.toDouble() ?? 0,
        altura: (json['altura'] as num?)?.toDouble() ?? 0,
        perimetroCefalico: (json['perimetroCefalico'] as num?)?.toDouble() ?? 0,
        imc: (json['imc'] as num?)?.toDouble(),
      );
}

class MarcoDaConsulta {
  const MarcoDaConsulta({
    required this.faixaEtaria,
    required this.atingidos,
    required this.total,
    this.naoAtingidos = const [],
    this.observacoes,
  });

  final String faixaEtaria;
  final int atingidos;
  final int total;
  final List<String> naoAtingidos;
  final String? observacoes;

  factory MarcoDaConsulta.fromJson(Map<String, dynamic> json) =>
      MarcoDaConsulta(
        faixaEtaria: json['faixaEtaria'] as String? ?? '',
        atingidos: (json['atingidos'] as num?)?.toInt() ?? 0,
        total: (json['total'] as num?)?.toInt() ?? 0,
        naoAtingidos: (json['naoAtingidos'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList(),
        observacoes: _texto(json['observacoes']),
      );
}

class AnexoDaConsulta {
  const AnexoDaConsulta({
    required this.id,
    required this.nomeArquivo,
    required this.tipoConteudo,
    required this.tamanhoBytes,
    this.descricaoAnexo,
  });

  final String id;
  final String nomeArquivo;
  final String? descricaoAnexo;
  final String tipoConteudo;
  final int tamanhoBytes;

  factory AnexoDaConsulta.fromJson(Map<String, dynamic> json) =>
      AnexoDaConsulta(
        id: json['id'] as String? ?? '',
        nomeArquivo: json['nomeArquivo'] as String? ?? '',
        descricaoAnexo: _texto(json['descricaoAnexo']),
        tipoConteudo: json['tipoConteudo'] as String? ?? '',
        tamanhoBytes: (json['tamanhoBytes'] as num?)?.toInt() ?? 0,
      );
}

DateTime _emBrasilia(String instante) {
  final b = DateTime.parse(instante).toUtc().subtract(const Duration(hours: 3));
  return DateTime(b.year, b.month, b.day, b.hour, b.minute, b.second);
}

String? _texto(Object? valor) {
  if (valor is! String) return null;
  final texto = valor.trim();
  return texto.isEmpty ? null : texto;
}

List<T> _lista<T>(Object? valor, T Function(Map<String, dynamic>) converter) =>
    (valor as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(converter)
        .toList();
