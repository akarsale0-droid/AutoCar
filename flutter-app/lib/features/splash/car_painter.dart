import 'dart:math' as math;

import 'package:flutter/material.dart';

/// White line-art luxury sports sedan (front pointing LEFT, direction of
/// travel), ported 1:1 from the provided SVG design (viewBox 900x360):
/// long hood, coupe roofline flowing into a short deck, glazed cabin with
/// Hofmeister kink, sharp LED headlight/taillight, flush handles and large
/// multi-spoke wheels that rotate with [wheelAngle] while driving.
///
/// Drawn on a transparent canvas over the solid navy splash background;
/// strokes are pure white with the same widths/opacity as the design.
class SplashCarPainter extends CustomPainter {
  const SplashCarPainter({this.wheelAngle = 0});

  /// Current wheel rotation in radians (driven by the drive animation).
  final double wheelAngle;

  static const _white = Color(0xFFFFFFFF);
  static const _navy = Color(0xFF0A0A6E);

  @override
  void paint(Canvas canvas, Size size) {
    // Design space: 900 x 360 (wheels bottom at y=338).
    final u = size.width / 900.0;
    Offset pt(double x, double y) => Offset(x * u, y * u);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void strokePath(Path path, double width, [double opacity = 1.0]) {
      paint
        ..color = _white.withValues(alpha: opacity)
        ..strokeWidth = width * u;
      canvas.drawPath(path, paint);
    }

    Path cubic(List<List<double>> pts) {
      final p = Path()..moveTo(pts[0][0] * u, pts[0][1] * u);
      for (var i = 1; i < pts.length; i += 3) {
        p.cubicTo(
          pts[i][0] * u,
          pts[i][1] * u,
          pts[i + 1][0] * u,
          pts[i + 1][1] * u,
          pts[i + 2][0] * u,
          pts[i + 2][1] * u,
        );
      }
      return p;
    }

    // ── Body outline: long hood, coupe roof into short deck ────────────
    final body = Path()
      ..moveTo(64 * u, 244 * u)
      ..cubicTo(58 * u, 222 * u, 76 * u, 208 * u, 118 * u, 200 * u)
      ..lineTo(318 * u, 184 * u)
      ..cubicTo(368 * u, 128 * u, 420 * u, 102 * u, 500 * u, 100 * u)
      ..cubicTo(580 * u, 100 * u, 648 * u, 128 * u, 716 * u, 172 * u)
      ..lineTo(812 * u, 188 * u)
      ..cubicTo(842 * u, 194 * u, 856 * u, 212 * u, 852 * u, 240 * u)
      ..cubicTo(848 * u, 264 * u, 832 * u, 276 * u, 802 * u, 278 * u)
      ..lineTo(762 * u, 278 * u)
      ..arcTo(
        Rect.fromCenter(center: pt(690, 278), width: 144 * u, height: 144 * u),
        0,
        -math.pi,
        false,
      )
      ..lineTo(282 * u, 278 * u)
      ..arcTo(
        Rect.fromCenter(center: pt(210, 278), width: 144 * u, height: 144 * u),
        -math.pi,
        math.pi,
        false,
      )
      ..lineTo(98 * u, 278 * u)
      ..cubicTo(76 * u, 278 * u, 66 * u, 264 * u, 64 * u, 244 * u)
      ..close();
    strokePath(body, 13);

    // ── Glasshouse with Hofmeister kink ─────────────────────────────────
    strokePath(
      cubic([
        [342, 182],
        [384, 132],
        [430, 116],
        [498, 115],
        [564, 116],
        [618, 140],
        [674, 180],
      ]),
      10,
    );
    strokePath(
      Path()
        ..moveTo(514 * u, 116 * u)
        ..lineTo(518 * u, 182 * u),
      9,
    );

    // ── Shoulder character line + lower sculpting ───────────────────────
    strokePath(
      cubic([
        [132, 224],
        [360, 205],
        [640, 205],
        [830, 230],
      ]),
      8,
      0.85,
    );
    strokePath(
      Path()
        ..moveTo(296 * u, 260 * u)
        ..lineTo(604 * u, 260 * u),
      6,
      0.55,
    );

    // ── Door cuts + flush handles ───────────────────────────────────────
    strokePath(
      cubic([
        [474, 198],
        [480, 226],
        [482, 252],
        [480, 274],
      ]),
      7,
      0.7,
    );
    strokePath(
      cubic([
        [596, 200],
        [602, 226],
        [606, 250],
        [606, 272],
      ]),
      7,
      0.7,
    );
    strokePath(
      Path()
        ..moveTo(422 * u, 226 * u)
        ..lineTo(464 * u, 226 * u),
      8,
    );
    strokePath(
      Path()
        ..moveTo(544 * u, 226 * u)
        ..lineTo(586 * u, 226 * u),
      8,
    );

    // ── Side gill vent behind the front wheel + front intake ────────────
    final gill = Path()
      ..moveTo(304 * u, 212 * u)
      ..lineTo(348 * u, 206 * u)
      ..lineTo(340 * u, 226 * u)
      ..lineTo(302 * u, 230 * u)
      ..close();
    strokePath(gill, 7);
    strokePath(
      Path()
        ..moveTo(74 * u, 254 * u)
        ..lineTo(132 * u, 250 * u),
      7,
      0.8,
    );

    // ── Mirror on the A-pillar ──────────────────────────────────────────
    strokePath(
      Path()
        ..moveTo(332 * u, 172 * u)
        ..quadraticBezierTo(292 * u, 162 * u, 282 * u, 182 * u)
        ..quadraticBezierTo(302 * u, 198 * u, 334 * u, 180 * u),
      9,
    );

    // ── Headlight (filled) with navy slash ──────────────────────────────
    final fill = Paint()..style = PaintingStyle.fill;
    fill.color = _white;
    final headlight = Path()
      ..moveTo(78 * u, 218 * u)
      ..lineTo(170 * u, 205 * u)
      ..lineTo(152 * u, 227 * u)
      ..lineTo(84 * u, 235 * u)
      ..close();
    canvas.drawPath(headlight, fill);
    strokePath(
      Path()
        ..moveTo(92 * u, 223 * u)
        ..lineTo(148 * u, 214 * u),
      6,
    );
    paint.color = _navy;
    canvas.drawPath(
      Path()
        ..moveTo(92 * u, 223 * u)
        ..lineTo(148 * u, 214 * u),
      paint,
    );

    // ── L-shaped taillight (filled) ─────────────────────────────────────
    fill.color = _white.withValues(alpha: 0.92);
    final taillight = Path()
      ..moveTo(782 * u, 213 * u)
      ..lineTo(836 * u, 224 * u)
      ..lineTo(833 * u, 239 * u)
      ..lineTo(788 * u, 234 * u)
      ..lineTo(784 * u, 224 * u)
      ..close();
    canvas.drawPath(taillight, fill);

    // ── Multi-spoke wheels ──────────────────────────────────────────────
    void wheel(Offset c) {
      final r = 60 * u;
      // Tire: navy fill (matches background) with white outline.
      fill.color = _navy;
      canvas.drawCircle(c, r, fill);
      paint
        ..style = PaintingStyle.stroke
        ..color = _white
        ..strokeWidth = 12 * u;
      canvas.drawCircle(c, r, paint);
      paint
        ..strokeWidth = 5 * u
        ..color = _white.withValues(alpha: 0.9);
      canvas.drawCircle(c, 44 * u, paint);

      // 10 spokes rotating with wheelAngle.
      paint
        ..strokeWidth = 6 * u
        ..strokeCap = StrokeCap.round
        ..color = _white;
      for (var i = 0; i < 10; i++) {
        final a = wheelAngle + i * (math.pi / 5);
        canvas.drawLine(
          c,
          c + Offset(40 * u * math.cos(a), 40 * u * math.sin(a)),
          paint,
        );
      }
      fill.color = _white;
      canvas.drawCircle(c, 10 * u, fill);
      paint.style = PaintingStyle.stroke;
    }

    wheel(pt(210, 278));
    wheel(pt(690, 278));
  }

  @override
  bool shouldRepaint(covariant SplashCarPainter oldDelegate) =>
      oldDelegate.wheelAngle != wheelAngle;
}
