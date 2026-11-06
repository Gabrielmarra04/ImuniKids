import 'dart:typed_data';

/// Substituto de `anexos_web_helper.dart` fora do navegador.

String criarUrlArquivo({
  required Uint8List bytes,
  required String tipoConteudo,
}) => throw UnsupportedError('Disponível apenas no navegador.');

void abrirArquivoNoNavegador({
  required Uint8List bytes,
  required String tipoConteudo,
}) => throw UnsupportedError('Disponível apenas no navegador.');

void baixarArquivoNoNavegador({
  required Uint8List bytes,
  required String nomeArquivo,
  required String tipoConteudo,
}) => throw UnsupportedError('Disponível apenas no navegador.');
