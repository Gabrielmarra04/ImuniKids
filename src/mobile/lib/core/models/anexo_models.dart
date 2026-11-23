class Anexo {
  final String id;
  final String nomeArquivo;
  final String? descricaoAnexo;
  final String tipoConteudo;
  final int tamanhoBytes;
  final String enviadoPor;
  final DateTime? dataUpload;

  const Anexo({
    required this.id,
    required this.nomeArquivo,
    this.descricaoAnexo,
    required this.tipoConteudo,
    required this.tamanhoBytes,
    required this.enviadoPor,
    this.dataUpload,
  });

  factory Anexo.fromJson(Map<String, dynamic> json) {
    return Anexo(
      id: json['id']?.toString() ?? '',
      nomeArquivo: json['nomeArquivo']?.toString() ?? '',
      descricaoAnexo: json['descricaoAnexo']?.toString(),
      tipoConteudo: json['tipoConteudo']?.toString() ?? '',
      tamanhoBytes: (json['tamanhoBytes'] as num?)?.toInt() ?? 0,
      enviadoPor: json['enviadoPor']?.toString() ?? '',
      dataUpload: json['dataUpload'] != null
          ? DateTime.tryParse(json['dataUpload'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomeArquivo': nomeArquivo,
      'descricaoAnexo': descricaoAnexo,
      'tipoConteudo': tipoConteudo,
      'tamanhoBytes': tamanhoBytes,
      'enviadoPor': enviadoPor,
      'dataUpload': dataUpload?.toIso8601String(),
    };
  }

  String get tamanhoFormatado {
    if (tamanhoBytes < 1024) {
      return "$tamanhoBytes B";
    }

    if (tamanhoBytes < 1024 * 1024) {
      return "${(tamanhoBytes / 1024).toStringAsFixed(1)} KB";
    }

    return "${(tamanhoBytes / (1024 * 1024)).toStringAsFixed(1)} MB";
  }
}
