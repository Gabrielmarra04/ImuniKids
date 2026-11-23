import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

class ArquivoSelecionado {
  final String nomeArquivo;
  final Uint8List bytes;
  final String tipoConteudo;
  final int tamanhoBytes;

  const ArquivoSelecionado({
    required this.nomeArquivo,
    required this.bytes,
    required this.tipoConteudo,
    required this.tamanhoBytes,
  });
}

class AnexoSelecaoArquivo {
  static const int limiteBytes = 10 * 1024 * 1024;

  static const List<String> extensoesPermitidas = ['pdf', 'jpg', 'jpeg', 'png'];

  /// Abre o seletor e retorna o arquivo selecionado.
  /// Retorna null caso o usuário cancele.
  static Future<ArquivoSelecionado?> selecionar() async {
    final arquivo = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: extensoesPermitidas,
    );

    if (arquivo == null) {
      return null;
    }

    final nome = arquivo.name;
    final extensao = nome.contains('.')
        ? nome.split('.').last.toLowerCase()
        : '';

    if (!extensoesPermitidas.contains(extensao)) {
      throw const FormatException(
        'Formato não permitido. Selecione PDF, JPG ou PNG.',
      );
    }

    final tamanho = arquivo.lengthSync() ?? await arquivo.length() ?? 0;

    if (tamanho > limiteBytes) {
      throw const FormatException('O arquivo excede o limite de 10 MB.');
    }

    final bytes = await arquivo.readAsBytes();

    if (bytes.isEmpty) {
      throw const FormatException(
        'Não foi possível carregar o conteúdo do arquivo.',
      );
    }

    return ArquivoSelecionado(
      nomeArquivo: nome,
      bytes: bytes,
      tipoConteudo: _identificarMimeType(extensao),
      tamanhoBytes: tamanho,
    );
  }

  static String _identificarMimeType(String extensao) {
    switch (extensao) {
      case 'pdf':
        return 'application/pdf';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      default:
        throw const FormatException('Tipo de arquivo não suportado.');
    }
  }
}
