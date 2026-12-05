import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';

/// Strokes [path] as dashes of [dash] length separated by [gap].
void drawDashedPath(
  Canvas canvas,
  Path path,
  Paint paint, {
  double dash = 11,
  double gap = 11,
}) {
  for (final PathMetric metric in path.computeMetrics()) {
    for (var start = 0.0; start < metric.length; start += dash + gap) {
      canvas.drawPath(metric.extractPath(start, start + dash), paint);
    }
  }
}

/// The dashed wave from "Ayo Tebalkan", the signature mark of the design.
class WavyDashes extends StatelessWidget {
  final double width;
  final Color color;

  const WavyDashes({
    super.key,
    required this.width,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size(width, 14), painter: _WavePainter(color)),
  );
}

class _WavePainter extends CustomPainter {
  final Color color;

  const _WavePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 220 wide grid and stretched to the requested width.
    final x = size.width / 220;
    final path = Path()..moveTo(4 * x, 8);
    var control = const Offset(31, 0);
    for (final to in const [
      Offset(58, 7),
      Offset(112, 7),
      Offset(166, 7),
      Offset(216, 6),
    ]) {
      path.quadraticBezierTo(control.dx * x, control.dy, to.dx * x, to.dy);
      // Each following curve mirrors the previous control point.
      control = to * 2 - control;
    }
    drawDashedPath(
      canvas,
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => oldDelegate.color != color;
}
