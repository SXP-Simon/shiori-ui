import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'nouveau_palette.dart';
import 'nouveau_theme.dart';

/// Compact ribbon and display type for a masthead or navigation rail.
class ShioriWordmark extends StatelessWidget {
  const ShioriWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.nouveau.scheme;
    return Semantics(
      label: 'Shiori 栞',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              painter: _BookmarkPainter(scheme.primary),
              child: SizedBox(
                width: 31,
                height: 40,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '栞',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontFamily: kNouveauCjkFont,
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 21,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Shiori',
              textScaler: TextScaler.noScaling,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: scheme.primary,
                letterSpacing: -0.8,
                fontSize: 28,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookmarkPainter extends CustomPainter {
  const _BookmarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final ribbon = Path()
      ..moveTo(0, h - 2)
      ..lineTo(0, 6)
      ..quadraticBezierTo(0, 0, 6, 0)
      ..lineTo(w - 6, 0)
      ..quadraticBezierTo(w, 0, w, 6)
      ..lineTo(w, h - 2)
      ..quadraticBezierTo(w, h, w - 2, h - 1)
      ..lineTo(w / 2, h - 7)
      ..lineTo(2, h - 1)
      ..quadraticBezierTo(0, h, 0, h - 2)
      ..close();
    canvas.drawPath(ribbon, Paint()..color = color);
    canvas.drawLine(
      Offset(7, 4),
      Offset(w - 7, 4),
      Paint()
        ..color = const Color(0xFFE0BB76)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_BookmarkPainter oldDelegate) =>
      color != oldDelegate.color;
}

/// A pressed flower drawn with the active palette, without bitmap assets.
class NouveauSprig extends StatelessWidget {
  const NouveauSprig({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    return ExcludeSemantics(
      child: FittedBox(
        alignment: Alignment.bottomLeft,
        fit: BoxFit.contain,
        child: CustomPaint(
          size: const Size(196, 224),
          painter: _SprigPainter(palette.scheme.primary, palette.brightness),
        ),
      ),
    );
  }
}

class _SprigPainter extends CustomPainter {
  const _SprigPainter(this.color, this.brightness);

  final Color color;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = color.withValues(
        alpha: brightness == Brightness.dark ? 0.31 : 0.42,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round;
    final tint = Paint()..color = color.withValues(alpha: 0.09);
    final pollen = Paint()..color = NouveauColors.gold.withValues(alpha: 0.69);

    void leaf(double x, double y, double angle, double length, double width) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      final outline = Path()
        ..moveTo(0, 0)
        ..cubicTo(-width, -length * .3, -width * .45, -length * .72, 0, -length)
        ..cubicTo(width * .2, -length * .64, width, -length * .4, 0, 0);
      canvas.drawPath(outline, tint);
      canvas.drawPath(outline, ink);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-width * .19, -length * .43, 0, -length * .79),
        ink,
      );
      canvas.restore();
    }

    void flower(double x, double y, double radius) {
      canvas.save();
      canvas.translate(x, y);
      for (int i = 0; i < 5; i++) {
        canvas.rotate(math.pi * 2 / 5);
        final petal = Path()
          ..moveTo(0, 0)
          ..cubicTo(
            -radius * .89,
            -radius * .95,
            -radius * .25,
            -radius * 1.2,
            0,
            -radius,
          )
          ..cubicTo(
            radius * .26,
            -radius * 1.18,
            radius * .75,
            -radius * .7,
            0,
            0,
          );
        canvas.drawPath(petal, tint);
        canvas.drawPath(petal, ink);
      }
      canvas.drawCircle(Offset.zero, radius * .21, pollen);
      canvas.restore();
    }

    final stem = Path()
      ..moveTo(-5, 221)
      ..cubicTo(87, 193, 53, 100, 137, 54)
      ..moveTo(55, 177)
      ..cubicTo(87, 133, 128, 164, 162, 105)
      ..moveTo(65, 152)
      ..cubicTo(79, 109, 25, 89, 57, 41)
      ..moveTo(87, 99)
      ..quadraticBezierTo(101, 77, 97, 39)
      ..moveTo(51, 182)
      ..quadraticBezierTo(37, 170, 28, 145);
    canvas.drawPath(stem, ink);
    leaf(41, 193, -1.23, 60, 16);
    leaf(32, 201, 1.52, 62, 19);
    leaf(67, 164, 1.84, 46, 12);
    leaf(65, 139, 0.84, 48, 14);
    leaf(63, 115, -1.05, 55, 16);
    leaf(51, 81, 0.35, 44, 12);
    leaf(91, 149, 0.29, 36, 10);
    leaf(122, 140, 1.64, 45, 13);
    leaf(146, 125, -0.19, 35, 10);
    leaf(95, 78, -0.42, 42, 13);
    leaf(112, 73, 1.68, 37, 10);
    leaf(126, 61, 0.14, 29, 9);
    flower(139, 51, 18);
    flower(58, 39, 12);
    flower(163, 104, 10);
    flower(27, 143, 9);
    for (final center in const [
      Offset(97, 37),
      Offset(108, 25),
      Offset(22, 73),
      Offset(84, 184),
      Offset(170, 67),
      Offset(133, 107),
    ]) {
      canvas.drawCircle(center, 2.8, pollen);
    }
  }

  @override
  bool shouldRepaint(_SprigPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.brightness != brightness;
}
