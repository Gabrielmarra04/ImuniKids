class AnexoModel {
  const AnexoModel({
    required this.id,
    required this.nomeArquivo,
    this.descricaoAnexo,
    required this.arquivoGridFsId,
    required this.tipoConteudo,
    required this.tamanhoBytes,
    required this.enviadoPor,
    required this.dataUpload,
  });

  final String id;
  final String nomeArquivo;
  final String? descricaoAnexo;
  final String arquivoGridFsId;
  final String tipoConteudo;
  final int tamanhoBytes;
  final String enviadoPor;
  final DateTime dataUpload;

  factory AnexoModel.fromJson(Map<String, dynamic> json) {
    return AnexoModel(
      id: json['id'] as String,
      nomeArquivo: json['nomeArquivo'] as String? ?? '',
      descricaoAnexo: json['descricaoAnexo'] as String?,
      arquivoGridFsId: json['arquivoGridFsId'] as String? ?? '',
      tipoConteudo: json['tipoConteudo'] as String? ?? '',
      tamanhoBytes: (json['tamanhoBytes'] as num?)?.toInt() ?? 0,
      enviadoPor: json['enviadoPor'] as String? ?? '',
      dataUpload: DateTime.parse(json['dataUpload'] as String),
    );
  }

  bool get ehImagem =>
      tipoConteudo == 'image/jpeg' || tipoConteudo == 'image/png';

  bool get ehPdf => tipoConteudo == 'application/pdf';

  String get tamanhoFormatado {
    if (tamanhoBytes < 1024) {
      return '$tamanhoBytes B';
    }

    if (tamanhoBytes < 1024 * 1024) {
      return '${(tamanhoBytes / 1024).toStringAsFixed(1)} KB';
    }

    return '${(tamanhoBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
