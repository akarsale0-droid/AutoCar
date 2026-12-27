import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Draws a premium metallic-orange crossover SUV in side view for the
/// splash screen: sculpted bodywork with painted reflections, glazed cabin
/// with chrome trim, LED lighting signatures, roof rails and detailed
/// multi-spoke alloy wheels that rotate with [wheelAngle] while the car
/// drives in. Pure canvas — crisp at any density, no raster asset needed.
class SplashCarPainter extends CustomPainter {
  const SplashCarPainter({this.wheelAngle = 0});

  /// Current wheel rotation in radians (driven by the drive animation).
  final double wheelAngle;

  static const _orangeLight = Color(0xFFFF8A2A);
  static const _orange = Color(0xFFFF5F0A);
  static const _orangeDark = Color(0xFFC74300);
  static const _glassLight = Color(0xFF4A7FB5);
  static const _glassDark = Color(0xFF0B1728);
  static const _tire = Color(0xFF12151A);
  static const _well = Color(0xFF0D1014);
  static const _chrome = Color(0xFFE8EEF6);
  static const _cladding = Color(0xFF23272F);

  @override
  void paint(Canvas canvas, Size size) {
    // Design space: 440 x 200 (ground line at y=170, wheels bottom at 170).
    final u = size.width / 440.0;
    Offset pt(double x, double y) => Offset(x * u, y * u);

    final paint = Paint()..style = PaintingStyle.fill;

    // ── Soft ground shadow ──────────────────────────────────────────────
    paint
      ..color = Colors.black.withValues(alpha: 0.38)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawOval(
      Rect.fromCenter(
        center: pt(220, 176),
        width: 392 * u,
        height: 22 * u,
      ),
      paint,
    );
    paint.maskFilter = null;

    // ── Body silhouette (modern crossover: sloping hatch, long hood) ───
    Path bodyPath() {
      final p = Path();
      p.moveTo(30 * u, 150 * u); // rear bumper bottom
      p.quadraticBezierTo(20 * u, 126 * u, 26 * u, 106 * u); // rear face
      p.quadraticBezierTo(34 * u, 88 * u, 58 * u, 70 * u); // hatch slope
      p.quadraticBezierTo(88 * u, 44 * u, 128 * u, 34 * u); // rear roof
      p.quadraticBezierTo(180 * u, 25 * u, 258 * u, 27 * u); // roofline
      p.quadraticBezierTo(312 * u, 31 * u, 350 * u, 64 * u); // windshield
      p.quadraticBezierTo(392 * u, 88 * u, 416 * u, 100 * u); // hood
      p.quadraticBezierTo(430 * u, 108 * u, 430 * u, 126 * u); // nose
      p.quadraticBezierTo(430 * u, 146 * u, 416 * u, 152 * u); // front bumper
      p.lineTo(384 * u, 152 * u);
      // Front wheel arch.
      p.quadraticBezierTo(338 * u, 82 * u, 292 * u, 152 * u);
      p.lineTo(148 * u, 152 * u);
      // Rear wheel arch.
      p.quadraticBezierTo(102 * u, 82 * u, 56 * u, 152 * u);
      p.lineTo(30 * u, 150 * u);
      p.close();
      return p;
    }

    final body = bodyPath();

    // Base metallic paint.
    paint.shader = ui.Gradient.linear(
      pt(0, 20),
      pt(0, 155),
      const [_orangeLight, _orange, _orangeDark],
      [0.0, 0.45, 1.0],
    );
    canvas.drawPath(body, paint);
    paint.shader = null;

    // Painted shading clipped to the body: darker lower half, a bright
    // shoulder highlight and two soft diagonal reflections.
    canvas.save();
    canvas.clipPath(body);
    paint.shader = ui.Gradient.linear(
      pt(0, 96),
      pt(0, 156),
      [
        Colors.black.withValues(alpha: 0.0),
        Colors.black.withValues(alpha: 0.22),
      ],
    );
    canvas.drawRect(Rect.fromLTWH(0, 90 * u, 440 * u, 70 * u), paint);
    paint.shader = null;

    paint.color = Colors.white.withValues(alpha: 0.05);
    final shoulder = Path()
      ..moveTo(24 * u, 92 * u)
      ..quadraticBezierTo(220 * u, 78 * u, 424 * u, 104 * u)
      ..lineTo(424 * u, 116 * u)
      ..quadraticBezierTo(220 * u, 92 * u, 24 * u, 104 * u)
      ..close();
    canvas.drawPath(shoulder, paint);

    paint.color = Colors.white.withValues(alpha: 0.05);
    for (final dx in [120.0, 250.0]) {
      final shine = Path()
        ..moveTo((dx + 46) * u, 24 * u)
        ..lineTo((dx + 84) * u, 24 * u)
        ..lineTo((dx + 10) * u, 156 * u)
        ..lineTo((dx - 28) * u, 156 * u)
        ..close();
      canvas.drawPath(shine, paint);
    }
    canvas.restore();

    // ── Lower cladding between the wheels (slim rocker panel) ──────────
    paint.color = _cladding;
    final cladding = Path()
      ..moveTo(158 * u, 144 * u)
      ..lineTo(282 * u, 144 * u)
      ..lineTo(280 * u, 153 * u)
      ..lineTo(162 * u, 153 * u)
      ..close();
    canvas.drawPath(cladding, paint);

    // ── Glass cabin ─────────────────────────────────────────────────────
    paint.shader = ui.Gradient.linear(
      pt(90, 38),
      pt(310, 88),
      const [_glassLight, Color(0xFF16324F), _glassDark],
      [0.0, 0.55, 1.0],
    );
    final glass = Path()
      ..moveTo(88 * u, 84 * u)
      ..quadraticBezierTo(108 * u, 56 * u, 136 * u, 46 * u)
      ..lineTo(198 * u, 42 * u)
      ..lineTo(198 * u, 84 * u)
      ..close()
      ..moveTo(208 * u, 42 * u)
      ..lineTo(252 * u, 42 * u)
      ..quadraticBezierTo(292 * u, 50 * u, 314 * u, 80 * u)
      ..lineTo(314 * u, 84 * u)
      ..lineTo(208 * u, 84 * u)
      ..close();
    canvas.drawPath(glass, paint);
    paint.shader = null;

    // Diagonal glass reflections.
    canvas.save();
    canvas.clipPath(glass);
    paint.color = Colors.white.withValues(alpha: 0.16);
    for (final dx in [150.0, 235.0]) {
      final streak = Path()
        ..moveTo((dx + 26) * u, 38 * u)
        ..lineTo((dx + 44) * u, 38 * u)
        ..lineTo((dx + 6) * u, 88 * u)
        ..lineTo((dx - 12) * u, 88 * u)
        ..close();
      canvas.drawPath(streak, paint);
    }
    canvas.restore();

    // Chrome beltline trim under the glass.
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * u
      ..strokeCap = StrokeCap.round
      ..color = _chrome.withValues(alpha: 0.75);
    final beltline = Path()
      ..moveTo(84 * u, 87 * u)
      ..lineTo(318 * u, 87 * u);
    canvas.drawPath(beltline, paint);

    // Roof rails.
    paint
      ..strokeWidth = 4.5 * u
      ..color = _chrome.withValues(alpha: 0.55);
    final rail = Path()
      ..moveTo(146 * u, 31 * u)
      ..quadraticBezierTo(204 * u, 24 * u, 262 * u, 30 * u);
    canvas.drawPath(rail, paint);
    paint.style = PaintingStyle.fill;

    // ── Panel seams, character line and handles ─────────────────────────
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 * u
      ..color = Colors.black.withValues(alpha: 0.28);
    final rearDoor = Path()
      ..moveTo(204 * u, 88 * u)
      ..lineTo(204 * u, 136 * u)
      ..quadraticBezierTo(204 * u, 144 * u, 212 * u, 144 * u);
    canvas.drawPath(rearDoor, paint);
    final frontDoor = Path()
      ..moveTo(300 * u, 88 * u)
      ..lineTo(300 * u, 122 * u)
      ..quadraticBezierTo(300 * u, 140 * u, 290 * u, 146 * u);
    canvas.drawPath(frontDoor, paint);

    paint
      ..strokeWidth = 3 * u
      ..color = Colors.white.withValues(alpha: 0.45);
    final character = Path()
      ..moveTo(38 * u, 100 * u)
      ..quadraticBezierTo(220 * u, 90 * u, 406 * u, 106 * u);
    canvas.drawPath(character, paint);
    paint.style = PaintingStyle.fill;

    paint.color = _chrome.withValues(alpha: 0.95);
    for (final hx in [166.0, 262.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(hx * u, 94 * u, 30 * u, 6 * u),
          Radius.circular(3 * u),
        ),
        paint,
      );
    }

    // ── Front: grille, LED headlight, intake ────────────────────────────
    // Slim grille panel tucked under the hood line, fully inset.
    paint.color = const Color(0xFF1B1F26);
    final grille = Path()
      ..moveTo(410 * u, 109 * u)
      ..quadraticBezierTo(421 * u, 111 * u, 422 * u, 118 * u)
      ..quadraticBezierTo(421 * u, 124 * u, 413 * u, 123 * u)
      ..close();
    canvas.drawPath(grille, paint);
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * u
      ..color = _chrome.withValues(alpha: 0.85);
    for (final gy in [115.0, 120.0]) {
      final slat = Path()
        ..moveTo(413 * u, gy * u)
        ..lineTo(420 * u, (gy + 0.8) * u);
      canvas.drawPath(slat, paint);
    }
    paint.style = PaintingStyle.fill;

    // Headlight glow + sleek LED signature.
    paint
      ..color = const Color(0xFFFFE9A8).withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawOval(
      Rect.fromCenter(center: pt(388, 103), width: 44 * u, height: 17 * u),
      paint,
    );
    paint.maskFilter = null;
    paint.color = const Color(0xFFFFF3C4);
    final headlight = Path()
      ..moveTo(366 * u, 99 * u)
      ..quadraticBezierTo(390 * u, 96 * u, 404 * u, 102 * u)
      ..quadraticBezierTo(402 * u, 109 * u, 384 * u, 109 * u)
      ..quadraticBezierTo(371 * u, 107 * u, 366 * u, 99 * u)
      ..close();
    canvas.drawPath(headlight, paint);
    paint.color = const Color(0xFF7FC4FF);
    canvas.drawOval(
      Rect.fromCenter(center: pt(374, 102), width: 11 * u, height: 3.4 * u),
      paint,
    );

    // Front intake + plate.
    paint.color = const Color(0xFF1B1F26);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(398 * u, 130 * u, 24 * u, 9 * u),
        Radius.circular(5 * u),
      ),
      paint,
    );

    // ── Rear: LED taillight strip, plate, exhaust ───────────────────────
    paint
      ..color = const Color(0xFFFF2D2D).withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawOval(
      Rect.fromCenter(center: pt(38, 102), width: 36 * u, height: 15 * u),
      paint,
    );
    paint.maskFilter = null;
    paint.color = const Color(0xFFFF3B30);
    final taillight = Path()
      ..moveTo(32 * u, 100 * u)
      ..lineTo(52 * u, 102 * u)
      ..quadraticBezierTo(55 * u, 104 * u, 52 * u, 107 * u)
      ..lineTo(34 * u, 107 * u)
      ..quadraticBezierTo(30 * u, 104 * u, 32 * u, 100 * u)
      ..close();
    canvas.drawPath(taillight, paint);

    paint.color = Colors.white.withValues(alpha: 0.92);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(30 * u, 120 * u, 22 * u, 9 * u),
        Radius.circular(2 * u),
      ),
      paint,
    );
    paint.color = _chrome;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(34 * u, 142 * u, 16 * u, 6 * u),
        Radius.circular(3.5 * u),
      ),
      paint,
    );

    // ── Wheel wells + wheels ────────────────────────────────────────────
    final rearWheel = pt(102, 136);
    final frontWheel = pt(338, 136);
    paint.color = _well;
    canvas.drawCircle(rearWheel, 41 * u, paint);
    canvas.drawCircle(frontWheel, 41 * u, paint);

    // Arch trim lip.
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5 * u
      ..color = Colors.black.withValues(alpha: 0.4);
    for (final c in [rearWheel, frontWheel]) {
      canvas.drawArc(
        Rect.fromCenter(center: c, width: 84 * u, height: 84 * u),
        math.pi * 1.08,
        math.pi * 0.84,
        false,
        paint,
      );
    }
    paint.style = PaintingStyle.fill;

    void wheel(Offset c) {
      final r = 34 * u;
      // Tire.
      paint.color = _tire;
      canvas.drawCircle(c, r, paint);
      // Rotating tread blocks.
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4 * u
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF39414E);
      for (var i = 0; i < 14; i++) {
        final a = wheelAngle + i * (math.pi * 2 / 14);
        canvas.drawLine(
          c + Offset(r * 0.86 * math.cos(a), r * 0.86 * math.sin(a)),
          c + Offset(r * 0.99 * math.cos(a), r * 0.99 * math.sin(a)),
          paint,
        );
      }
      paint.style = PaintingStyle.fill;
      // Sidewall ring.
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4 * u
        ..color = const Color(0xFF2B323D);
      canvas.drawCircle(c, r * 0.82, paint);
      paint.style = PaintingStyle.fill;

      // Alloy rim with radial shading.
      paint.shader = ui.Gradient.radial(
        c,
        r * 0.62,
        const [Color(0xFFF4F7FB), Color(0xFFC3CEDD), Color(0xFF8494AA)],
        [0.0, 0.7, 1.0],
      );
      canvas.drawCircle(c, r * 0.60, paint);
      paint.shader = null;

      // Five spokes rotating with the wheel.
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.2 * u
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF6E7D92);
      for (var i = 0; i < 5; i++) {
        final a = wheelAngle + i * (math.pi * 2 / 5) + 0.4;
        canvas.drawLine(
          c,
          c + Offset(r * 0.50 * math.cos(a), r * 0.50 * math.sin(a)),
          paint,
        );
      }
      paint.style = PaintingStyle.fill;

      // Rim lip + hub.
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6 * u
        ..color = Colors.white.withValues(alpha: 0.9);
      canvas.drawCircle(c, r * 0.60, paint);
      paint.style = PaintingStyle.fill;
      paint.color = const Color(0xFF2E3949);
      canvas.drawCircle(c, r * 0.20, paint);
      paint.color = _chrome;
      canvas.drawCircle(c, r * 0.08, paint);
    }

    wheel(rearWheel);
    wheel(frontWheel);
  }

  @override
  bool shouldRepaint(covariant SplashCarPainter oldDelegate) =>
      oldDelegate.wheelAngle != wheelAngle;
}
