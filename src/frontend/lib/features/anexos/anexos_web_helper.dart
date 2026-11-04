import 'dart:typed_data';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

String criarUrlArquivo({
  required Uint8List bytes,
  required String tipoConteudo,
}) {
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: tipoConteudo),
  );

  return web.URL.createObjectURL(blob);
}

void abrirArquivoNoNavegador({
  required Uint8List bytes,
  required String tipoConteudo,
}) {
  final url = criarUrlArquivo(bytes: bytes, tipoConteudo: tipoConteudo);

  web.window.open(url, '_blank');
}

void baixarArquivoNoNavegador({
  required Uint8List bytes,
  required String nomeArquivo,
  required String tipoConteudo,
}) {
  final url = criarUrlArquivo(bytes: bytes, tipoConteudo: tipoConteudo);

  final link = web.HTMLAnchorElement()
    ..href = url
    ..download = nomeArquivo;

  web.document.body?.append(link);
  link.click();
  link.remove();
}
