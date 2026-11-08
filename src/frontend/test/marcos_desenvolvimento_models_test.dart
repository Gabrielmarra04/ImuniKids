import 'package:flutter_test/flutter_test.dart';

import 'package:imunikids_web/features/marcos_desenvolvimento/marcos_desenvolvimento_models.dart';

void main() {
  group('MarcoAvaliadoModel', () {
    test('deve converter JSON para MarcoAvaliadoModel', () {
      final json = {'descricao': 'Sustenta a cabeça', 'atingido': true};

      final marco = MarcoAvaliadoModel.fromJson(json);

      expect(marco.descricao, 'Sustenta a cabeça');
      expect(marco.atingido, true);
    });

    test('deve converter MarcoAvaliadoModel para JSON', () {
      const marco = MarcoAvaliadoModel(descricao: 'Engatinha', atingido: false);

      final json = marco.toJson();

      expect(json['descricao'], 'Engatinha');
      expect(json['atingido'], false);
    });
  });

  group('MarcoDesenvolvimentoModel', () {
    test('deve converter JSON para MarcoDesenvolvimentoModel', () {
      final json = {
        'id': '123',
        'faixaEtaria': '0 a 6 meses',
        'dataAvaliacao': '2026-11-08',
        'marcos': [
          {'descricao': 'Sustenta a cabeça', 'atingido': true},
          {'descricao': 'Engatinha', 'atingido': false},
        ],
        'observacoes': 'Desenvolvimento dentro do esperado.',
        'profissionalId': '456',
      };

      final avaliacao = MarcoDesenvolvimentoModel.fromJson(json);

      expect(avaliacao.id, '123');
      expect(avaliacao.faixaEtaria, '0 a 6 meses');
      expect(avaliacao.dataAvaliacao, DateTime(2026, 11, 8));
      expect(avaliacao.marcos.length, 2);
      expect(avaliacao.marcos.first.descricao, 'Sustenta a cabeça');
      expect(avaliacao.marcos.first.atingido, true);
      expect(avaliacao.marcos.last.atingido, false);
      expect(avaliacao.observacoes, 'Desenvolvimento dentro do esperado.');
      expect(avaliacao.profissionalId, '456');
    });

    test('deve converter MarcoDesenvolvimentoModel para JSON', () {
      final avaliacao = MarcoDesenvolvimentoModel(
        id: '123',
        faixaEtaria: '0 a 6 meses',
        dataAvaliacao: DateTime(2026, 11, 8),
        marcos: const [
          MarcoAvaliadoModel(descricao: 'Sustenta a cabeça', atingido: true),
          MarcoAvaliadoModel(descricao: 'Engatinha', atingido: false),
        ],
        observacoes: 'Avaliação de rotina.',
        profissionalId: '456',
      );

      final json = avaliacao.toJson();

      expect(json['faixaEtaria'], '0 a 6 meses');
      expect(json['dataAvaliacao'], '2026-11-08');
      expect(json['observacoes'], 'Avaliação de rotina.');

      final marcos = json['marcos'] as List<dynamic>;

      expect(marcos.length, 2);
      expect(marcos[0]['descricao'], 'Sustenta a cabeça');
      expect(marcos[0]['atingido'], true);
      expect(marcos[1]['descricao'], 'Engatinha');
      expect(marcos[1]['atingido'], false);
    });
  });
}
