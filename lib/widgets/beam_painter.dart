import 'package:flutter/material.dart';
import '../models/arrow.dart';

/// Sharp laser beam — arrow tip se straight line, koi blur/shadow nahi.
/// Clear path = red, blocked = red (ruk jaati hai blocker pe).
class BeamPainter extends CustomPainter {
  final Dir dir;
  final bool blocked;
  final double progress;
  final int beamCells;
  final double cellSize;
  final double originX;
  final double originY;

  const BeamPainter({
    required this.dir,
    required this.blocked,
    required this.progress,
    required this.beamCells,
    required this.cellSize,
    required this.originX,
    required this.originY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || beamCells <= 0) return;

    final double dx, dy;
    switch (dir) {
      case Dir.up:    dx = 0;  dy = -1;
      case Dir.down:  dx = 0;  dy = 1;
      case Dir.left:  dx = -1; dy = 0;
      case Dir.right: dx = 1;  dy = 0;
    }

    // Arrow tip: center of cell + push to direction edge
    final double tipX = originX + cellSize / 2 + dx * cellSize * 0.42;
    final double tipY = originY + cellSize / 2 + dy * cellSize * 0.42;

    // Beam end: tip + (beamCells * cellSize) * progress
    final double endX = tipX + dx * cellSize * beamCells * progress;
    final double endY = tipY + dy * cellSize * beamCells * progress;

    // Single sharp red laser line
    final paint = Paint()
      ..color = const Color(0xFFFF0000)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.butt
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(tipX, tipY), Offset(endX, endY), paint);
  }

  @override
  bool shouldRepaint(BeamPainter old) =>
      old.progress != progress ||
      old.blocked != blocked ||
      old.dir != dir ||
      old.beamCells != beamCells ||
      old.originX != originX ||
      old.originY != originY;
}
