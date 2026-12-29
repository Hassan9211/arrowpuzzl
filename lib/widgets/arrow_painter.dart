import 'dart:math';
import 'package:flutter/material.dart';
import '../models/arrow.dart';

/// Image jaisa arrow: thin line jo cell edge se edge tak jaati hai.
/// Tail cell ke dusre kinare se shuru hoti hai, tip cell ke apne kinare tak.
/// Is tarah adjacent arrows ke tails ek continuous line lagti hain — maze effect.
class ArrowPainter extends CustomPainter {
  final Dir dir;
  final Color color;
  final bool blocked;

  const ArrowPainter({
    required this.dir,
    required this.color,
    required this.blocked,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // Stroke: thin like image (about 6-7% of cell)
    final strokeW = w * 0.07;
    final paint = Paint()
      ..color = blocked ? Colors.redAccent : color
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.butt   // flat ends so adjacent lines merge cleanly
      ..style = PaintingStyle.stroke;

    // Arrow goes from one edge to the other edge of the cell.
    // Tail = opposite edge, Tip = direction edge.
    // This makes the stem span the full cell width/height.
    // We leave a small gap (3%) at each end so the line doesn't clip weirdly.
    const gap = 0.03;
    final Offset tail;
    final Offset tip;

    switch (dir) {
      case Dir.up:
        tail = Offset(cx, h * (1 - gap));
        tip  = Offset(cx, h * gap);
      case Dir.down:
        tail = Offset(cx, h * gap);
        tip  = Offset(cx, h * (1 - gap));
      case Dir.left:
        tail = Offset(w * (1 - gap), cy);
        tip  = Offset(w * gap, cy);
      case Dir.right:
        tail = Offset(w * gap, cy);
        tip  = Offset(w * (1 - gap), cy);
    }

    // Clip strictly inside cell
    canvas.clipRect(Rect.fromLTWH(0, 0, w, h));

    // Draw stem
    canvas.drawLine(tail, tip, paint);

    // Arrowhead barbs — small and sharp, only near the tip
    // Head length: 18% of cell, angle: 35 degrees
    final headLen = w * 0.20;
    const headAngle = 0.61; // ~35 degrees in radians

    final angle = atan2(tip.dy - tail.dy, tip.dx - tail.dx);
    final barb1 = Offset(
      tip.dx - headLen * cos(angle - headAngle),
      tip.dy - headLen * sin(angle - headAngle),
    );
    final barb2 = Offset(
      tip.dx - headLen * cos(angle + headAngle),
      tip.dy - headLen * sin(angle + headAngle),
    );

    // Barbs with round cap for cleaner look
    final headPaint = Paint()
      ..color = blocked ? Colors.redAccent : color
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(tip, barb1, headPaint);
    canvas.drawLine(tip, barb2, headPaint);
  }

  @override
  bool shouldRepaint(ArrowPainter old) =>
      old.dir != dir || old.color != color || old.blocked != blocked;
}
