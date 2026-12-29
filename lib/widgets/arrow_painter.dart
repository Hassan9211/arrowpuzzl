import 'dart:math';
import 'package:flutter/material.dart';
import '../models/arrow.dart';

class ArrowPainter extends CustomPainter {
  final Dir dir;
  final bool blocked;
  final bool highlighted;

  const ArrowPainter({
    required this.dir,
    this.blocked = false,
    this.highlighted = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    final Color ink;
    if (blocked) {
      ink = const Color(0xFFD32F2F);
    } else if (highlighted) {
      ink = const Color(0xFF1565C0);
    } else {
      ink = const Color(0xFF111111);
    }

    // Bareek stroke
    final sw = w * 0.045;

    canvas.clipRect(Rect.fromLTWH(0, 0, w, h));

    // Tail edge (opposite side) — butt cap so adjacent tails merge
    final Offset tailEdge;
    // barbRoot — where barbs start, also where stem ends
    // 20% inside from tip edge
    final Offset barbRoot;

    switch (dir) {
      case Dir.up:
        tailEdge = Offset(cx, h);
        barbRoot = Offset(cx, h * 0.20);
      case Dir.down:
        tailEdge = Offset(cx, 0);
        barbRoot = Offset(cx, h * 0.80);
      case Dir.left:
        tailEdge = Offset(w, cy);
        barbRoot = Offset(w * 0.20, cy);
      case Dir.right:
        tailEdge = Offset(0, cy);
        barbRoot = Offset(w * 0.80, cy);
    }

    // Stem: tail edge → barbRoot only (NOT to tip edge)
    // Butt cap on tail side so adjacent lines merge
    // Round cap on head side for clean join with barbs
    final stemPaint = Paint()
      ..color = ink
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.butt
      ..style = PaintingStyle.stroke;

    canvas.drawLine(tailEdge, barbRoot, stemPaint);

    // Barbs from barbRoot toward tip direction
    final double angle;
    switch (dir) {
      case Dir.up:    angle = -pi / 2;
      case Dir.down:  angle = pi / 2;
      case Dir.left:  angle = pi;
      case Dir.right: angle = 0;
    }

    final headLen = w * 0.22;
    const headAngle = 0.52; // ~30°

    final barb1 = Offset(
      barbRoot.dx - headLen * cos(angle - headAngle),
      barbRoot.dy - headLen * sin(angle - headAngle),
    );
    final barb2 = Offset(
      barbRoot.dx - headLen * cos(angle + headAngle),
      barbRoot.dy - headLen * sin(angle + headAngle),
    );

    final barbPaint = Paint()
      ..color = ink
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(barbRoot, barb1, barbPaint);
    canvas.drawLine(barbRoot, barb2, barbPaint);
  }

  @override
  bool shouldRepaint(ArrowPainter old) =>
      old.dir != dir ||
      old.blocked != blocked ||
      old.highlighted != highlighted;
}
