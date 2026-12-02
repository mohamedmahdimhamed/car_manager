import 'package:flutter/material.dart';

/// Vector car illustration drawn in code: follows the light/dark theme.
class CarIllustration extends StatelessWidget {
  const CarIllustration({super.key, this.size = 140, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return CustomPaint(
      size: Size(size, size * 0.55),
      painter: _CarPainter(color ?? cs.primary, cs.surface, cs.onSurface),
    );
  }
}

class _CarPainter extends CustomPainter {
  _CarPainter(this.body, this.glass, this.tire);
  final Color body, glass, tire;

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final bodyP = Paint()..color = body;
    final glassP = Paint()..color = glass.withValues(alpha: 0.85);
    // cabin + body
    c.drawPath(
      Path()
        ..moveTo(0.20 * w, 0.42 * h)
        ..lineTo(0.33 * w, 0.12 * h)
        ..lineTo(0.67 * w, 0.12 * h)
        ..lineTo(0.82 * w, 0.42 * h)
        ..close(),
      bodyP,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(0.03 * w, 0.40 * h, 0.94 * w, 0.32 * h),
          Radius.circular(0.12 * h)),
      bodyP,
    );
    // windows
    c.drawPath(
      Path()
        ..moveTo(0.27 * w, 0.39 * h)
        ..lineTo(0.37 * w, 0.18 * h)
        ..lineTo(0.49 * w, 0.18 * h)
        ..lineTo(0.49 * w, 0.39 * h)
        ..close(),
      glassP,
    );
    c.drawPath(
      Path()
        ..moveTo(0.53 * w, 0.18 * h)
        ..lineTo(0.63 * w, 0.18 * h)
        ..lineTo(0.74 * w, 0.39 * h)
        ..lineTo(0.53 * w, 0.39 * h)
        ..close(),
      glassP,
    );
    // headlight
    c.drawCircle(Offset(0.93 * w, 0.52 * h), 0.04 * h,
        Paint()..color = const Color(0xFFFFC107));
    // wheels
    for (final x in [0.26, 0.74]) {
      c.drawCircle(Offset(x * w, 0.72 * h), 0.14 * h,
          Paint()..color = tire.withValues(alpha: 0.85));
      c.drawCircle(Offset(x * w, 0.72 * h), 0.06 * h, glassP);
    }
    // road
    c.drawLine(
      Offset(0, 0.90 * h),
      Offset(w, 0.90 * h),
      Paint()
        ..color = body.withValues(alpha: 0.35)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_CarPainter o) =>
      o.body != body || o.glass != glass || o.tire != tire;
}
