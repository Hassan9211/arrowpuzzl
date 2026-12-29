import 'package:flutter/material.dart';

/// Very faint grid — barely visible background, arrows are the main visual.
class GridPainter extends CustomPainter {
  final int size;
  final double cell;

  const GridPainter({required this.size, required this.cell});

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final paint = Paint()
      ..color = Colors.white.withAlpha(12)
      ..strokeWidth = 0.5;

    for (var i = 0; i <= size; i++) {
      canvas.drawLine(
        Offset(i * cell, 0),
        Offset(i * cell, size * cell),
        paint,
      );
      canvas.drawLine(
        Offset(0, i * cell),
        Offset(size * cell, i * cell),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(GridPainter old) => old.size != size || old.cell != cell;
}
