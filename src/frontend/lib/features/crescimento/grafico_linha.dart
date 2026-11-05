import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Ponto do gráfico: [x] = idade em meses, [y] = valor medido.
class PontoGrafico {
  const PontoGrafico(this.x, this.y);

  final int x;
  final double y;
}

/// Gráfico de linha simples (eixo X = idade em meses).
class GraficoLinha extends StatelessWidget {
  const GraficoLinha({
    super.key,
    required this.pontos,
    required this.cor,
    required this.corGrade,
    required this.corTexto,
    this.altura = 220,
  });

  final List<PontoGrafico> pontos;
  final Color cor;
  final Color corGrade;
  final Color corTexto;
  final double altura;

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
        painter: _GraficoLinhaPainter(pontos: pontos, cor: cor, corGrade: corGrade, corTexto: corTexto),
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
  });

  final List<PontoGrafico> pontos;
  final Color cor;
  final Color corGrade;
  final Color corTexto;

  static const double _esquerda = 46;
  static const double _direita = 14;
  static const double _topo = 12;
  static const double _base = 48;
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

    var minX = pontos.map((p) => p.x).reduce(math.min).toDouble();
    var maxX = pontos.map((p) => p.x).reduce(math.max).toDouble();
    if (minX == maxX) {
      minX -= 1;
      maxX += 1;
    }

    var minY = pontos.map((p) => p.y).reduce(math.min);
    var maxY = pontos.map((p) => p.y).reduce(math.max);
    var folga = (maxY - minY) * 0.15;
    if (folga == 0) folga = math.max(maxY.abs() * 0.1, 1);
    minY -= folga;
    maxY += folga;

    double dx(num x) => area.left + (x - minX) / (maxX - minX) * area.width;
    double dy(double y) => area.bottom - (y - minY) / (maxY - minY) * area.height;

    // Grade horizontal e rótulos do eixo Y
    final gradePaint = Paint()
      ..color = corGrade
      ..strokeWidth = 1;
    for (var i = 0; i <= _divisoesY; i++) {
      final valor = minY + (maxY - minY) * i / _divisoesY;
      final y = dy(valor);
      canvas.drawLine(Offset(area.left, y), Offset(area.right, y), gradePaint);
      _texto(canvas, _formata(valor), Offset(area.left - 6, y), centralizado: false);
    }

    // Rótulos do eixo X
    final idades = pontos.map((p) => p.x).toSet().toList()..sort();
    final passo = (idades.length / 6).ceil().clamp(1, idades.length);
    for (var i = 0; i < idades.length; i += passo) {
      _texto(canvas, '${idades[i]}', Offset(dx(idades[i]), area.bottom + 8), centralizado: true);
    }

    _texto(canvas, 'Idade (meses)', Offset(area.center.dx, area.bottom + 28), centralizado: true);

    // Linha
    final ordenados = [...pontos]..sort((a, b) => a.x.compareTo(b.x));
    if (ordenados.length > 1) {
      final caminho = Path()..moveTo(dx(ordenados.first.x), dy(ordenados.first.y));
      for (final p in ordenados.skip(1)) {
        caminho.lineTo(dx(p.x), dy(p.y));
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

    // Pontos
    final preenchimento = Paint()..color = cor;
    final contorno = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final p in ordenados) {
      final centro = Offset(dx(p.x), dy(p.y));
      canvas.drawCircle(centro, 4.5, preenchimento);
      canvas.drawCircle(centro, 4.5, contorno);
    }
  }

  @override
  bool shouldRepaint(covariant _GraficoLinhaPainter old) =>
      old.pontos != pontos || old.cor != cor || old.corGrade != corGrade || old.corTexto != corTexto;
}