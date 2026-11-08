import 'package:flutter_test/flutter_test.dart';

import 'package:imunikids_web/features/anexos/anexos_models.dart';

void main() {
  group('AnexoModel', () {
    test('deve converter JSON para AnexoModel', () {
      final json = {
        'id': '123',
        'nomeArquivo': 'carteirinha.pdf',
        'descricaoAnexo': 'Carteirinha de vacinaÃ§Ã£o',
        'arquivoGridFsId': 'grid123',
        'tipoConteudo': 'application/pdf',
        'tamanhoBytes': 2048,
        'enviadoPor': 'Profissional',
        'dataUpload': '2026-11-08T10:00:00',
      };

      final anexo = AnexoModel.fromJson(json);

      expect(anexo.id, '123');
      expect(anexo.nomeArquivo, 'carteirinha.pdf');
      expect(anexo.descricaoAnexo, 'Carteirinha de vacinaÃ§Ã£o');
      expect(anexo.tamanhoBytes, 2048);
      expect(anexo.ehPdf, true);
    });

    test('deve identificar arquivos de imagem', () {
      final anexo = AnexoModel(
        id: '1',
        nomeArquivo: 'foto.png',
        arquivoGridFsId: 'grid1',
        tipoConteudo: 'image/png',
        tamanhoBytes: 1024,
        enviadoPor: 'Profissional',
        dataUpload: DateTime(2026, 11, 8),
      );

      expect(anexo.ehImagem, true);
      expect(anexo.ehPdf, false);
    });

    test('deve identificar arquivos PDF', () {
      final anexo = AnexoModel(
        id: '2',
        nomeArquivo: 'documento.pdf',
        arquivoGridFsId: 'grid2',
        tipoConteudo: 'application/pdf',
        tamanhoBytes: 1024,
        enviadoPor: 'Profissional',
        dataUpload: DateTime(2026, 11, 8),
      );

      expect(anexo.ehPdf, true);
      expect(anexo.ehImagem, false);
    });

    test('deve formatar o tamanho do arquivo', () {
      final anexoBytes = AnexoModel(
        id: '1',
        nomeArquivo: 'arquivo.txt',
        arquivoGridFsId: 'grid1',
        tipoConteudo: 'text/plain',
        tamanhoBytes: 500,
        enviadoPor: 'Profissional',
        dataUpload: DateTime(2026, 11, 8),
      );

      expect(anexoBytes.tamanhoFormatado, '500 B');
    });
  });
}
