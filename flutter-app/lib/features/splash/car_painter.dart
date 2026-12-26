import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Draws a clean side-view orange coupe facing right, used as the splash
/// car. This guarantees the animation always has a crisp car asset even if
/// the generated raster image is unavailable.
class SplashCarPainter extends CustomPainter {
  const SplashCarPainter();

  static const _body = Color(0xFFFF6B1A);
  static const _bodyDark = Color(0xFFE05200);
  static const _glass = Color(0xFF12233F);
  static const _tire = Color(0xFF15181D);
  static const _rim = Color(0xFFD7DEE8);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final u = w / 400.0; // design space: 400 x 160

    Path bodyPath() {
      final p = Path();
      p.moveTo(18 * u, 108 * u);
      p.quadraticBezierTo(14 * u, 88 * u, 34 * u, 82 * u);
      p.lineTo(78 * u, 76 * u);
      p.quadraticBezierTo(104 * u, 44 * u, 150 * u, 38 * u);
      p.quadraticBezierTo(196 * u, 32 * u, 238 * u, 40 * u);
      p.quadraticBezierTo(292 * u, 50 * u, 330 * u, 72 * u);
      p.lineTo(372 * u, 80 * u);
      p.quadraticBezierTo(390 * u, 84 * u, 388 * u, 104 * u);
      p.quadraticBezierTo(387 * u, 116 * u, 372 * u, 117 * u);
      p.lineTo(338 * u, 117 * u);
      p.arcTo(
        Rect.fromCenter(
          center: Offset(306 * u, 117 * u),
          width: 66 * u,
          height: 66 * u,
        ),
        0,
        -3.14159,
        false,
      );
      p.lineTo(128 * u, 117 * u);
      p.arcTo(
        Rect.fromCenter(
          center: Offset(94 * u, 117 * u),
          width: 66 * u,
          height: 66 * u,
        ),
        -3.14159,
        3.14159,
        false,
      );
      p.lineTo(36 * u, 117 * u);
      p.quadraticBezierTo(20 * u, 117 * u, 18 * u, 108 * u);
      p.close();
      return p;
    }

    final body = bodyPath();
    final paint = Paint()..style = PaintingStyle.fill;

    // Body with a subtle vertical gradient.
    paint.shader = ui.Gradient.linear(
      Offset(0, 30 * u),
      Offset(0, 120 * u),
      const [_body, _bodyDark],
    );
    canvas.drawPath(body, paint);
    paint.shader = null;

    // Cabin glass.
    final glass = Path()
      ..moveTo(112 * u, 72 * u)
      ..quadraticBezierTo(132 * u, 48 * u, 166 * u, 45 * u)
      ..lineTo(196 * u, 45 * u)
      ..lineTo(196 * u, 72 * u)
      ..close()
      ..moveTo(206 * u, 45 * u)
      ..lineTo(232 * u, 46 * u)
      ..quadraticBezierTo(268 * u, 52 * u, 298 * u, 70 * u)
      ..lineTo(206 * u, 72 * u)
      ..close();
    paint.color = _glass;
    canvas.drawPath(glass, paint);

    // Side character line + door handle.
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * u
      ..color = Colors.white.withValues(alpha: 0.35);
    final line = Path()
      ..moveTo(52 * u, 88 * u)
      ..quadraticBezierTo(200 * u, 76 * u, 352 * u, 88 * u);
    canvas.drawPath(line, paint);
    paint.style = PaintingStyle.fill;
    paint.color = _bodyDark;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(196 * u, 82 * u, 26 * u, 6 * u),
        Radius.circular(3 * u),
      ),
      paint,
    );

    // Headlight (front, right) and taillight (rear, left).
    paint.color = const Color(0xFFFFE9A8);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(376 * u, 92 * u),
        width: 20 * u,
        height: 9 * u,
      ),
      paint,
    );
    paint.color = const Color(0xFFD92B2B);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(26 * u, 94 * u),
        width: 14 * u,
        height: 9 * u,
      ),
      paint,
    );

    // Wheel arches (cut-out illusion: road-colored inner shadow ring).
    void arch(Offset c) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * u
        ..color = Colors.black.withValues(alpha: 0.35);
      canvas.drawArc(
        Rect.fromCenter(center: c, width: 70 * u, height: 70 * u),
        3.14159,
        3.14159,
        false,
        paint,
      );
      paint.style = PaintingStyle.fill;
    }

    final frontWheel = Offset(306 * u, 117 * u);
    final rearWheel = Offset(94 * u, 117 * u);
    arch(frontWheel);
    arch(rearWheel);

    // Wheels: tire, rim, spokes, hub.
    void wheel(Offset c) {
      final r = 30 * u;
      paint.color = _tire;
      canvas.drawCircle(c, r, paint);
      paint.color = _rim;
      canvas.drawCircle(c, r * 0.58, paint);
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5 * u
        ..color = const Color(0xFF5B6B82);
      for (var i = 0; i < 5; i++) {
        final a = i * (math.pi * 2 / 5) + 0.4;
        canvas.drawLine(
          c,
          c + Offset(r * 0.5 * math.cos(a), r * 0.5 * math.sin(a)),
          paint,
        );
      }
      paint.style = PaintingStyle.fill;
      paint.color = const Color(0xFF39465C);
      canvas.drawCircle(c, r * 0.18, paint);
    }

    wheel(frontWheel);
    wheel(rearWheel);

    // Soft ground shadow.
    paint.color = Colors.black.withValues(alpha: 0.25);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, h - 8 * u),
        width: w * 0.86,
        height: 14 * u,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant SplashCarPainter oldDelegate) => false;
}
