import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import 'nouveau_palette.dart';
import 'nouveau_theme.dart';

/// The Shiori ribbon mark, with the same 34 × 40 design grid at every size.
///
/// The regular mark uses the wordmark's calligraphic glyph. [ShioriBookmark.launch]
/// draws every stroke as a vector, so the first frame needs no fonts or assets.
class ShioriBookmark extends StatelessWidget {
  const ShioriBookmark({super.key, this.height = 40, this.color})
    : _launch = false,
      assert(height > 0);

  const ShioriBookmark.launch({super.key, this.height = 80, this.color})
    : _launch = true,
      assert(height > 0);

  final double height;
  final Color? color;
  final bool _launch;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final tokens = palette.tokens;
    final override = color;
    return SizedBox(
      width: height * 34 / 40,
      height: height,
      child: FittedBox(
        child: CustomPaint(
          size: const Size(34, 40),
          painter: _BookmarkPainter(
            fill: override?.withValues(alpha: 0.14) ?? tokens.primarySoft,
            highlight:
                override?.withValues(alpha: 0.22) ?? tokens.secondarySoft,
            edge: override ?? palette.scheme.primary,
            leafColor: override ?? palette.companionAccent,
            launch: _launch,
          ),
          child: _launch
              ? null
              : SizedBox(
                  width: 34,
                  height: 40,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 2),
                      child: Text(
                        '栞',
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontFamily: kNouveauCjkFont,
                          color: override ?? palette.accentInk,
                          fontWeight: FontWeight.w500,
                          fontSize: 21,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// A glass bookmark and matching wordmark for the masthead and navigation rail.
class ShioriWordmark extends StatelessWidget {
  const ShioriWordmark({super.key, this.color});

  /// Optional ink override for vivid or custom-tinted poster canvases.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final ink = color ?? palette.accentInk;
    return Semantics(
      label: 'Shiori 栞',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: [
            ShioriBookmark(color: color),
            const SizedBox(width: 7),
            CustomPaint(
              painter: _ShioriScriptPainter(
                color ?? Color.lerp(ink, palette.scheme.onSurface, .35)!,
              ),
              size: _ShioriScriptPainter.designSize,
            ),
          ],
        ),
      ),
    );
  }
}

/// Drawn as a single signature, with broad downstrokes and fine joins.
class _ShioriScriptPainter extends CustomPainter {
  const _ShioriScriptPainter(this.ink);
  final Color ink;
  static const designSize = Size(114, 40);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / designSize.width,
      size.height / designSize.height,
    );
    final pen = Paint()..color = ink;
    void draw(Path shape) => canvas.drawPath(shape, pen);

    // S. The return stroke of the lower bowl leads into the ascender.
    draw(
      Path()
        ..moveTo(20.9, 13.7)
        ..cubicTo(24.6, 11.7, 29.3, 6.6, 25.7, 5.35)
        ..cubicTo(21.8, 4, 12.75, 7.1, 12.6, 10.55)
        ..cubicTo(12.4, 13.55, 20.1, 15.7, 23.55, 20)
        ..cubicTo(29.15, 26.9, 21.5, 33.45, 10.9, 33.45)
        ..cubicTo(.75, 33.45, -2.35, 26.65, 6.25, 23.55)
        ..cubicTo(9.95, 22.19, 15.75, 23.2, 20, 23.4)
        ..cubicTo(24.1, 23.7, 28, 23.1, 32.5, 20.6)
        ..lineTo(32.6, 21.7)
        ..cubicTo(28.9, 24.7, 22.9, 24.95, 19.9, 24.7)
        ..cubicTo(15.7, 24.35, 9.2, 23.5, 6.8, 24.8)
        ..cubicTo(.92, 27.4, 3.08, 32.1, 10.65, 32.05)
        ..cubicTo(18.6, 32, 24.5, 27.1, 20.5, 22.8)
        ..cubicTo(16.5, 18.55, 7.05, 16.1, 8.5, 10.78)
        ..cubicTo(10.04, 5.25, 21.85, 1.58, 27.17, 4.1)
        ..cubicTo(32.9, 6.8, 25.7, 14.3, 20.85, 14.15)
        ..quadraticBezierTo(20.25, 13.95, 20.9, 13.7)
        ..close(),
    );

    // h
    draw(
      Path()
        ..moveTo(30.2, 22)
        ..cubicTo(36.8, 18.5, 46.2, 4.75, 43.45, 4.75)
        ..cubicTo(40.8, 4.75, 34.5, 24.2, 31.5, 30)
        ..cubicTo(30.95, 31.3, 30.7, 31.5, 29.97, 31.5)
        ..lineTo(27.6, 31.5)
        ..cubicTo(29.45, 27.65, 31, 21.38, 33.4, 16.7)
        ..cubicTo(36.9, 8.15, 40.3, 3.45, 43.7, 3.45)
        ..cubicTo(50.5, 3.45, 37.15, 20.25, 30.45, 23.2)
        ..close(),
    );
    draw(
      Path()
        ..moveTo(30.5, 27.9)
        ..cubicTo(36.25, 19.5, 42.35, 14.25, 45.3, 17.45)
        ..cubicTo(48.25, 20.5, 39.5, 29.75, 43.55, 30.35)
        ..cubicTo(46.9, 30.85, 53.15, 21.4, 54.35, 19.4)
        ..lineTo(54.95, 20.6)
        ..cubicTo(52.65, 24.35, 46.95, 32.6, 42.55, 31.85)
        ..cubicTo(34.15, 30.5, 45.6, 17.85, 41.85, 18.2)
        ..cubicTo(39.35, 18.45, 33.45, 25.3, 30.95, 30.75)
        ..close(),
    );

    // i
    draw(
      Path()
        ..moveTo(58.35, 17.15)
        ..cubicTo(55.2, 24.15, 51.3, 30.25, 54.95, 30.35)
        ..cubicTo(57.3, 30.45, 61.95, 25.1, 64.25, 21.6)
        ..lineTo(64.8, 22.6)
        ..cubicTo(63.2, 25.5, 57.9, 32.15, 53.8, 31.95)
        ..cubicTo(47.05, 31.65, 51.6, 22.85, 54.35, 18.3)
        ..quadraticBezierTo(55.6, 16.25, 58.35, 17.15)
        ..close(),
    );

    // o
    draw(
      Path()
        ..moveTo(72.45, 16.45)
        ..cubicTo(80.95, 16.45, 74.65, 32, 66.15, 32)
        ..cubicTo(56.4, 32, 63, 16.45, 72.45, 16.45)
        ..close()
        ..moveTo(72.6, 17.9)
        ..cubicTo(67.6, 17.9, 62.1, 30.55, 66.85, 30.55)
        ..cubicTo(72.1, 30.55, 78, 17.9, 72.6, 17.9)
        ..close(),
    );

    // The o ends in a small bow that lifts the r.
    draw(
      Path()
        ..moveTo(72.1, 18.2)
        ..cubicTo(73.4, 23.4, 81.2, 21.3, 83.2, 16.45)
        ..cubicTo(84.75, 12.7, 88.35, 14.6, 85.2, 17.75)
        ..cubicTo(84.25, 18.7, 86.4, 18.75, 90.35, 18.25)
        ..quadraticBezierTo(92.65, 17.95, 91.55, 20.05)
        ..cubicTo(89.4, 24.2, 85.4, 30.35, 88.6, 30.35)
        ..cubicTo(91.05, 30.35, 97.5, 22.6, 99.15, 19.55)
        ..lineTo(99.6, 20.95)
        ..cubicTo(97, 25.05, 91.75, 31.95, 87.5, 31.95)
        ..cubicTo(80.45, 31.95, 84.9, 23.65, 87.85, 20.05)
        ..quadraticBezierTo(83.7, 20.5, 83.25, 18.55)
        ..cubicTo(79.55, 23.55, 71.55, 23.95, 70.75, 18.85)
        ..close(),
    );

    // i and its tapered exit.
    draw(
      Path()
        ..moveTo(103.1, 17.15)
        ..cubicTo(99.45, 24.95, 96.6, 30.2, 100.25, 30.2)
        ..cubicTo(103.4, 30.2, 108.35, 26.5, 112.7, 21.85)
        ..quadraticBezierTo(113.5, 21.3, 112.95, 22.4)
        ..cubicTo(110.2, 26.35, 103.4, 32.05, 98.8, 32.05)
        ..cubicTo(92.1, 32.05, 96.1, 23.4, 99.1, 18.3)
        ..quadraticBezierTo(100.15, 16.4, 103.1, 17.15)
        ..close(),
    );

    // A pair of slanted pen marks, echoing the bookmark's bud.
    for (final x in [56.6, 101.35]) {
      draw(
        Path()
          ..moveTo(x + 4.95, 8.95)
          ..cubicTo(x + 4.9, 11.15, x + 3.25, 13.6, x + 1.35, 13.45)
          ..cubicTo(x - 1.35, 13.25, x + .6, 9.25, x + 4.95, 8.95)
          ..close(),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShioriScriptPainter oldDelegate) =>
      ink != oldDelegate.ink;
}

class _BookmarkPainter extends CustomPainter {
  const _BookmarkPainter({
    required this.fill,
    required this.highlight,
    required this.edge,
    required this.leafColor,
    required this.launch,
  });

  final Color fill;
  final Color highlight;
  final Color edge;
  final Color leafColor;
  final bool launch;

  @override
  void paint(Canvas canvas, Size size) {
    // The open shoulder leaves room for a shoot growing out of the arch.
    final ribbon = Path()
      ..moveTo(21.5, 4.5)
      ..cubicTo(12.8, 1.6, 2.5, 5.1, 2.5, 15)
      ..quadraticBezierTo(2.5, 28, 1.7, 35.6)
      ..quadraticBezierTo(1.4, 38.5, 4.4, 37)
      ..quadraticBezierTo(10.2, 33.7, 16, 32.5)
      ..quadraticBezierTo(21.8, 33.7, 27.6, 37)
      ..quadraticBezierTo(30.6, 38.5, 30.3, 35.6)
      ..quadraticBezierTo(29.5, 28, 29.5, 13);
    final paper = Paint();
    if (launch) {
      paper.color = edge.withValues(alpha: .10);
    } else {
      paper.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [fill.withValues(alpha: .35), fill, highlight],
      ).createShader(Offset.zero & size);
    }
    final ink = Paint()
      ..color = launch ? edge : edge.withValues(alpha: .72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = launch ? 1.35 : 1.4
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(ribbon, paper);
    canvas.drawPath(ribbon, ink);

    final leaf = Path()
      ..moveTo(22.5, 9.5)
      ..cubicTo(22.9, 4.7, 27.1, 2, 33, 1.5)
      ..cubicTo(31.6, 7.1, 28.5, 9.5, 22.5, 9.5);
    canvas.drawPath(
      leaf,
      Paint()..color = launch ? edge : leafColor.withValues(alpha: .88),
    );
    canvas.drawCircle(
      const Offset(32, 10.5),
      1.35,
      Paint()..color = launch ? const Color(0xFFE6B569) : NouveauColors.gold,
    );
    if (!launch) return;
    // Match the native launch drawable without decoding the CJK font.
    canvas.drawPoints(PointMode.lines, const [
      Offset(8, 11.5),
      Offset(14, 11.5),
      Offset(18, 11.5),
      Offset(24, 11.5),
      Offset(7, 15.5),
      Offset(15, 15.5),
      Offset(17, 15.5),
      Offset(25, 15.5),
      Offset(11, 12),
      Offset(11, 18),
      Offset(21, 12),
      Offset(21, 18),
      Offset(7, 21),
      Offset(25, 21),
      Offset(16, 18),
      Offset(16, 29.5),
    ], ink);
    canvas.drawPath(
      Path()
        ..moveTo(15.5, 21)
        ..quadraticBezierTo(12, 25, 7, 27)
        ..moveTo(16.5, 21)
        ..quadraticBezierTo(20, 25, 25, 27),
      ink,
    );
  }

  @override
  bool shouldRepaint(_BookmarkPainter oldDelegate) =>
      launch != oldDelegate.launch ||
      fill != oldDelegate.fill ||
      highlight != oldDelegate.highlight ||
      edge != oldDelegate.edge ||
      leafColor != oldDelegate.leafColor;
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
