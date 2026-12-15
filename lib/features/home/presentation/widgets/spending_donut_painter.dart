import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../finance/domain/models/category_spending.dart';

/// Dibuja el donut de gastos del mes con los segmentos ya calculados (S6).
class SpendingDonutPainter extends CustomPainter {
  const SpendingDonutPainter({
    required this.slices,
    required this.colors,
    required this.totalCents,
    required this.emptyColor,
    this.strokeWidth = 16,
  });

  final List<DonutSlice> slices;

  /// Color de cada categoría indexado por identificador.
  final Map<String, Color> colors;
  final int totalCents;
  final Color emptyColor;
  final double strokeWidth;

  static const Color _fallbackColor = Color(0xFF90A4AE);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    if (totalCents <= 0 || slices.isEmpty) {
      canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = emptyColor);
      return;
    }

    for (final slice in slices) {
      paint.color = colors[slice.categoryId] ?? _fallbackColor;
      canvas.drawArc(
        rect,
        slice.startDegrees * math.pi / 180,
        slice.sweepDegrees * math.pi / 180,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant SpendingDonutPainter oldDelegate) =>
      oldDelegate.totalCents != totalCents ||
      oldDelegate.emptyColor != emptyColor ||
      oldDelegate.strokeWidth != strokeWidth ||
      !mapEquals(oldDelegate.colors, colors) ||
      !listEquals(oldDelegate.slices, slices);
}
