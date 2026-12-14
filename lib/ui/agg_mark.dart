import 'package:flutter/material.dart';

/// Marca AGG: el vector exacto de `drawable/ic_agg_mark.xml` de la app Android
/// original (mismo viewport 108, mismos trazados, giros y colores).
class AggMark extends StatelessWidget {
  const AggMark({super.key, this.size = 46});

  /// Lado del cuadrado de la marca en píxeles lógicos (46dp en el original).
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logotipo AGG',
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          size: Size.square(size),
          painter: const _AggMarkPainter(),
        ),
      ),
    );
  }
}

/// Dibuja las tres hojas y el tallo del logotipo AGG.
class _AggMarkPainter extends CustomPainter {
  const _AggMarkPainter();

  // Colores exactos de ic_agg_mark.xml.
  static const Color _stemColor = Color(0xFF2E7D32);
  static const Color _leftLeafColor = Color(0xFF4CAF50);
  static const Color _rightLeafColor = Color(0xFF2E7D32);
  static const Color _centerLeafColor = Color(0xFF7CC47F);
  static const Color _veinColor = Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 108;
    canvas.save();
    canvas.scale(scale);

    // Tallo: M54,72 L54,80 (stroke 3, round cap).
    final stemPaint = Paint()
      ..color = _stemColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(54, 72), const Offset(54, 80), stemPaint);

    // Hoja izquierda: grupo pivote (54,74), rotación -42°, escala 0.85.
    _paintLeafGroup(
      canvas,
      rotationDegrees: -42,
      leafColor: _leftLeafColor,
      veinEndY: 40,
    );

    // Hoja derecha: grupo pivote (54,74), rotación 42°, escala 0.85.
    _paintLeafGroup(
      canvas,
      rotationDegrees: 42,
      leafColor: _rightLeafColor,
      veinEndY: 40,
    );

    // Hoja central (dibujada al final, encima).
    _paintLeaf(
      canvas,
      fillColor: _centerLeafColor,
      veinEndY: 38,
    );

    canvas.restore();
  }

  void _paintLeafGroup(
    Canvas canvas, {
    required double rotationDegrees,
    required Color leafColor,
    required double veinEndY,
  }) {
    const pivot = Offset(54, 74);
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(rotationDegrees * 3.1415926535897932 / 180);
    canvas.scale(0.85);
    canvas.translate(-pivot.dx, -pivot.dy);
    _paintLeaf(canvas, fillColor: leafColor, veinEndY: veinEndY);
    canvas.restore();
  }

  void _paintLeaf(
    Canvas canvas, {
    required Color fillColor,
    required double veinEndY,
  }) {
    final leaf = Path()
      ..moveTo(54, 74)
      ..cubicTo(44, 64, 42, 44, 54, 30)
      ..cubicTo(66, 44, 64, 64, 54, 74)
      ..close();
    canvas.drawPath(leaf, Paint()..color = fillColor);

    final veinPaint = Paint()
      ..color = _veinColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(54, 70), Offset(54, veinEndY), veinPaint);
  }

  @override
  bool shouldRepaint(covariant _AggMarkPainter oldDelegate) => false;
}
