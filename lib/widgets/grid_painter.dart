import 'package:flutter/material.dart';

/// Sirf white background — koi grid lines nahi.
class GridPainter extends CustomPainter {
  final int size;
  final double cell;

  const GridPainter({required this.size, required this.cell});

  @override
  void paint(Canvas canvas, Size canvasSize) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, cell * size, cell * size),
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(GridPainter old) => false;
}
