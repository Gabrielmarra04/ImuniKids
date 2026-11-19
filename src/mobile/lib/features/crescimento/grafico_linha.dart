import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Ponto do gráfico: [rotulo] = texto embaixo do ponto (data), [y] = valor medido.
class PontoGrafico {
  const PontoGrafico(this.rotulo, this.y);

  final String rotulo;
  final double y;
}

/// Gráfico de linha simples: um ponto por medição, na ordem em que foram registradas.
///
/// Desenhado com `CustomPaint` para não adicionar dependências ao projeto.
class GraficoLinha extends StatelessWidget {
  const GraficoLinha({
    super.key,
    required this.pontos,
    required this.cor,
    required this.corGrade,
    required this.corTexto,
    this.altura = 220,
    this.maxRotulos = 6,
  });

  final List<PontoGrafico> pontos;
  final Color cor;
  final Color corGrade;
  final Color corTexto;
  final double altura;
  final int maxRotulos;

  @override
  Widget build(BuildContext context) {
    if (pontos.isEmpty) {
      return SizedBox(
        height: altura,
        child: Center(
          child: Text('Sem dados para este indicador.', style: TextStyle(color: corTexto)),
        ),
      );
    }
    return SizedBox(
      height: altura,
      width: double.infinity,
      child: CustomPaint(
        painter: _GraficoLinhaPainter(
          pontos: pontos,
          cor: cor,
          corGrade: corGrade,
          corTexto: corTexto,
          maxRotulos: maxRotulos,
        ),
      ),
    );
  }
}

class _GraficoLinhaPainter extends CustomPainter {
  _GraficoLinhaPainter({
    required this.pontos,
    required this.cor,
    required this.corGrade,
    required this.corTexto,
    required this.maxRotulos,
  });

  final List<PontoGrafico> pontos;
  final Color cor;
  final Color corGrade;
  final Color corTexto;
  final int maxRotulos;

  static const double _esquerda = 46;
  static const double _direita = 14;
  static const double _topo = 12;
  static const double _base = 48;
  static const double _margemX = 24;
  static const int _divisoesY = 4;

  String _formata(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

  void _texto(Canvas canvas, String texto, Offset ancora, {required bool centralizado}) {
    final tp = TextPainter(
      text: TextSpan(text: texto, style: TextStyle(color: corTexto, fontSize: 11)),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = centralizado ? ancora.dx - tp.width / 2 : ancora.dx - tp.width;
    tp.paint(canvas, Offset(dx, ancora.dy - (centralizado ? 0 : tp.height / 2)));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final area = Rect.fromLTRB(_esquerda, _topo, size.width - _direita, size.height - _base);
    if (area.width <= 0 || area.height <= 0) return;

    final n = pontos.length;

    var minY = pontos.map((p) => p.y).reduce(math.min);
    var maxY = pontos.map((p) => p.y).reduce(math.max);
    var folga = (maxY - minY) * 0.15;
    if (folga == 0) folga = math.max(maxY.abs() * 0.1, 1);
    minY -= folga;
    maxY += folga;

    // Os pontos ficam igualmente espaçados, na ordem em que foram registrados.
    final inicioX = area.left + _margemX;
    final fimX = area.right - _margemX;
    double dx(int i) => n == 1 ? area.center.dx : inicioX + i / (n - 1) * (fimX - inicioX);
    double dy(double y) => area.bottom - (y - minY) / (maxY - minY) * area.height;

    // Grade horizontal e rótulos do eixo Y.
    final gradePaint = Paint()
      ..color = corGrade
      ..strokeWidth = 1;
    for (var i = 0; i <= _divisoesY; i++) {
      final valor = minY + (maxY - minY) * i / _divisoesY;
      final y = dy(valor);
      canvas.drawLine(Offset(area.left, y), Offset(area.right, y), gradePaint);
      _texto(canvas, _formata(valor), Offset(area.left - 6, y), centralizado: false);
    }

    // Rótulos do eixo X (datas), no máximo [maxRotulos], sempre com o primeiro e o último.
    final indices = n <= maxRotulos
        ? List<int>.generate(n, (i) => i)
        : {for (var k = 0; k < maxRotulos; k++) (k * (n - 1) / (maxRotulos - 1)).round()}.toList();
    for (final i in indices) {
      _texto(canvas, pontos[i].rotulo, Offset(dx(i), area.bottom + 8), centralizado: true);
    }

    _texto(canvas, 'Medições (data da consulta)', Offset(area.center.dx, area.bottom + 28), centralizado: true);

    // Linha.
    if (n > 1) {
      final caminho = Path()..moveTo(dx(0), dy(pontos.first.y));
      for (var i = 1; i < n; i++) {
        caminho.lineTo(dx(i), dy(pontos[i].y));
      }
      canvas.drawPath(
        caminho,
        Paint()
          ..color = cor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Pontos.
    final preenchimento = Paint()..color = cor;
    final contorno = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var i = 0; i < n; i++) {
      final centro = Offset(dx(i), dy(pontos[i].y));
      canvas.drawCircle(centro, 4.5, preenchimento);
      canvas.drawCircle(centro, 4.5, contorno);
    }
  }

  @override
  bool shouldRepaint(covariant _GraficoLinhaPainter old) =>
      old.pontos != pontos || old.cor != cor || old.corGrade != corGrade || old.corTexto != corTexto || old.maxRotulos != maxRotulos;
}
