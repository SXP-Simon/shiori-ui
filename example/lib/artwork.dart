import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

/// Shared museum-grade passe-partout framing for all three botanical plates:
/// soft architectural backdrop gradient, ultra-fine ink hairline frame, and
/// whisper-soft single-accent radial wash.
void _paintEngravingPlate(
  Canvas canvas,
  Size size,
  ShioriColorScheme colors, {
  Offset spotlightCenter = const Offset(0.5, 0.44),
  double spotlightRadius = 0.56,
}) {
  final Rect bounds = Offset.zero & size;
  final double w = size.width;
  final double h = size.height;
  final bool isDark = colors.isDark;

  final Color topTone = isDark
      ? Color.lerp(colors.surface, colors.background, 0.25)!
      : Color.lerp(colors.surface, colors.background, 0.35)!;
  final Color bottomTone = isDark
      ? Color.lerp(colors.background, colors.primaryContainer, 0.22)!
      : Color.lerp(colors.surfaceAlcove, colors.primaryContainer, 0.18)!;

  canvas.drawRect(
    bounds,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[topTone, bottomTone],
      ).createShader(bounds),
  );

  // Single restrained translucent focal accent glow (85/12/3 discipline).
  final Offset spot = Offset(w * spotlightCenter.dx, h * spotlightCenter.dy);
  final double r = math.min(w, h) * spotlightRadius * 1.4;
  canvas.drawCircle(
    spot,
    r,
    Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          colors.primary.withValues(alpha: isDark ? 0.20 : 0.11),
          colors.primary.withValues(alpha: isDark ? 0.06 : 0.03),
          colors.primary.withValues(alpha: 0.0),
        ],
        stops: const <double>[0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: spot, radius: r)),
  );

  // Subtle architectural inner engraving border.
  final Rect mat = bounds.deflate(12.0);
  canvas.drawRect(
    mat,
    Paint()
      ..color = colors.ink.withValues(alpha: isDark ? 0.16 : 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75,
  );
  // Subtle champagne corner ticks.
  final Paint tickPaint = Paint()
    ..color = colors.gold.withValues(alpha: isDark ? 0.52 : 0.45)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.85;
  const double tick = 7.0;
  canvas
    ..drawLine(mat.topLeft, mat.topLeft + const Offset(tick, 0), tickPaint)
    ..drawLine(mat.topLeft, mat.topLeft + const Offset(0, tick), tickPaint)
    ..drawLine(mat.topRight, mat.topRight + const Offset(-tick, 0), tickPaint)
    ..drawLine(mat.topRight, mat.topRight + const Offset(0, tick), tickPaint)
    ..drawLine(mat.bottomLeft, mat.bottomLeft + const Offset(tick, 0), tickPaint)
    ..drawLine(mat.bottomLeft, mat.bottomLeft + const Offset(0, -tick), tickPaint)
    ..drawLine(mat.bottomRight, mat.bottomRight + const Offset(-tick, 0), tickPaint)
    ..drawLine(mat.bottomRight, mat.bottomRight + const Offset(0, -tick), tickPaint);
}

void _paintFineStar(Canvas canvas, Offset c, double r, Paint paint) {
  final double p = r * 0.18;
  final Path star = Path()
    ..moveTo(c.dx, c.dy - r)
    ..quadraticBezierTo(c.dx + p, c.dy - p, c.dx + r, c.dy)
    ..quadraticBezierTo(c.dx + p, c.dy + p, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx - p, c.dy + p, c.dx - r, c.dy)
    ..quadraticBezierTo(c.dx - p, c.dy - p, c.dx, c.dy - r)
    ..close();
  canvas.drawPath(star, paint);
}

/// 1. *La Lune & Iris (月光鸢尾)*
///
/// Museum-grade monochrome + single-accent fine-line botanical engraving:
/// celestial astrolabe rings, slender crescent moon, and sweeping *AtelierIris*
/// silhouette washed delicately with `colors.primary`.
class MuchaMoonIrisArtwork extends StatelessWidget {
  const MuchaMoonIrisArtwork({super.key});

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    return CustomPaint(
      painter: _MoonIrisPainter(colors: colors),
      child: const SizedBox.expand(),
    );
  }
}

class _MoonIrisPainter extends CustomPainter {
  const _MoonIrisPainter({required this.colors});

  final ShioriColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    _paintEngravingPlate(
      canvas,
      size,
      colors,
      spotlightCenter: const Offset(0.50, 0.41),
      spotlightRadius: 0.48,
    );

    final double w = size.width;
    final double h = size.height;
    final bool isDark = colors.isDark;
    final Offset center = Offset(w * 0.50, h * 0.41);
    final double haloR = math.min(w, h) * 0.31;

    final Paint inkFine = Paint()
      ..color = colors.ink.withValues(alpha: isDark ? 0.62 : 0.58)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Paint inkWhisper = Paint()
      ..color = colors.ink.withValues(alpha: isDark ? 0.24 : 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;

    final Paint goldHair = Paint()
      ..color = colors.gold.withValues(alpha: isDark ? 0.68 : 0.62)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round;

    // Fine celestial astrolabe concentric broken arcs.
    final Rect outerRect = Rect.fromCircle(center: center, radius: haloR);
    final Rect midRect = Rect.fromCircle(center: center, radius: haloR * 0.82);
    canvas
      ..drawCircle(center, haloR * 1.12, inkWhisper)
      ..drawArc(outerRect, -math.pi * 0.46, math.pi * 0.84, false, inkFine)
      ..drawArc(outerRect, math.pi * 0.54, math.pi * 0.84, false, inkFine)
      ..drawArc(midRect, -math.pi * 0.80, math.pi * 0.65, false, goldHair)
      ..drawArc(midRect, math.pi * 0.20, math.pi * 0.65, false, goldHair);

    // Subtle astrolabe degree ticks along the outer ring.
    for (int i = 0; i < 24; i++) {
      final double a = (i / 24.0) * math.pi * 2.0;
      final double len = i % 6 == 0 ? 5.5 : 2.6;
      final Offset p0 = center + Offset(math.cos(a), math.sin(a)) * (haloR * 0.96);
      final Offset p1 =
          center + Offset(math.cos(a), math.sin(a)) * (haloR * 0.96 - len);
      canvas.drawLine(p0, p1, i % 6 == 0 ? goldHair : inkWhisper);
    }

    // Slender engraved crescent moon with whisper of primary translucency.
    final Offset moonCenter = center + Offset(haloR * 0.04, -haloR * 0.02);
    final double moonR = haloR * 0.44;
    final Path crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: moonCenter, radius: moonR)),
      Path()
        ..addOval(
          Rect.fromCircle(
            center: moonCenter + Offset(-moonR * 0.34, -moonR * 0.14),
            radius: moonR * 0.88,
          ),
        ),
    );
    canvas
      ..drawPath(
        crescent,
        Paint()..color = colors.primary.withValues(alpha: isDark ? 0.28 : 0.16),
      )
      ..drawPath(crescent, goldHair..strokeWidth = 0.95);

    // Delicate four-point engraved starlets.
    final Paint starPaint = Paint()
      ..color = colors.gold.withValues(alpha: isDark ? 0.80 : 0.72)
      ..style = PaintingStyle.fill;
    _paintFineStar(canvas, Offset(w * 0.25, h * 0.25), 5.0, starPaint);
    _paintFineStar(canvas, Offset(w * 0.76, h * 0.23), 4.0, starPaint);
    _paintFineStar(
      canvas,
      center + Offset(-haloR * 0.30, -haloR * 0.18),
      3.5,
      Paint()..color = colors.ink.withValues(alpha: isDark ? 0.55 : 0.46),
    );

    // Botanical iris engraving inspired by SXP-Simon/Panache's AtelierIris.
    final Offset irisBase = Offset(w * 0.50, h * 0.92);
    final Offset irisHead = Offset(w * 0.50, h * 0.67);
    final double s = math.min(w, h) * 0.16;

    // Graceful sweeping sword leaves.
    final Path leafLeft = Path()
      ..moveTo(irisBase.dx - 2.0, irisBase.dy)
      ..cubicTo(
        irisBase.dx - s * 1.15,
        h * 0.76,
        irisBase.dx - s * 1.65,
        h * 0.62,
        irisBase.dx - s * 1.40,
        h * 0.54,
      )
      ..cubicTo(
        irisBase.dx - s * 1.05,
        h * 0.65,
        irisBase.dx - s * 0.55,
        h * 0.78,
        irisBase.dx - 1.0,
        irisBase.dy,
      )
      ..close();
    final Path leafRight = Path()
      ..moveTo(irisBase.dx + 2.0, irisBase.dy)
      ..cubicTo(
        irisBase.dx + s * 1.05,
        h * 0.78,
        irisBase.dx + s * 1.50,
        h * 0.66,
        irisBase.dx + s * 1.32,
        h * 0.57,
      )
      ..cubicTo(
        irisBase.dx + s * 0.95,
        h * 0.68,
        irisBase.dx + s * 0.45,
        h * 0.80,
        irisBase.dx + 1.0,
        irisBase.dy,
      )
      ..close();
    canvas
      ..drawPath(
        leafLeft,
        Paint()..color = colors.primary.withValues(alpha: isDark ? 0.14 : 0.08),
      )
      ..drawPath(leafLeft, inkFine)
      ..drawPath(
        leafRight,
        Paint()..color = colors.primary.withValues(alpha: isDark ? 0.10 : 0.05),
      )
      ..drawPath(leafRight, inkFine);

    // Slender central stem.
    final Path stem = Path()
      ..moveTo(irisBase.dx, irisBase.dy)
      ..quadraticBezierTo(irisBase.dx - 3.5, h * 0.80, irisHead.dx, irisHead.dy);
    canvas.drawPath(stem, inkFine..strokeWidth = 1.05);

    // Three delicate iris petals with single-accent translucent watercolor wash.
    final Paint petalWash = Paint()
      ..color = colors.primary.withValues(alpha: isDark ? 0.30 : 0.17);
    final Paint petalLine = Paint()
      ..color = colors.ink.withValues(alpha: isDark ? 0.74 : 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeJoin = StrokeJoin.round;

    // Center upright standard petal.
    final Path standardPetal = Path()
      ..moveTo(irisHead.dx, irisHead.dy + s * 0.18)
      ..cubicTo(
        irisHead.dx - s * 0.42,
        irisHead.dy - s * 0.25,
        irisHead.dx - s * 0.22,
        irisHead.dy - s * 1.08,
        irisHead.dx,
        irisHead.dy - s * 1.18,
      )
      ..cubicTo(
        irisHead.dx + s * 0.22,
        irisHead.dy - s * 1.08,
        irisHead.dx + s * 0.42,
        irisHead.dy - s * 0.25,
        irisHead.dx,
        irisHead.dy + s * 0.18,
      )
      ..close();

    // Left & right drooping fall petals.
    for (final double side in <double>[-1.0, 1.0]) {
      final Path fallPetal = Path()
        ..moveTo(irisHead.dx, irisHead.dy + s * 0.08)
        ..cubicTo(
          irisHead.dx + side * s * 0.65,
          irisHead.dy - s * 0.25,
          irisHead.dx + side * s * 1.18,
          irisHead.dy + s * 0.18,
          irisHead.dx + side * s * 0.76,
          irisHead.dy + s * 0.64,
        )
        ..cubicTo(
          irisHead.dx + side * s * 0.44,
          irisHead.dy + s * 0.56,
          irisHead.dx + side * s * 0.18,
          irisHead.dy + s * 0.34,
          irisHead.dx,
          irisHead.dy + s * 0.08,
        )
        ..close();
      canvas
        ..drawPath(fallPetal, petalWash)
        ..drawPath(fallPetal, petalLine)
        // Delicate central midrib vein.
        ..drawLine(
          irisHead + Offset(side * s * 0.08, s * 0.08),
          irisHead + Offset(side * s * 0.62, s * 0.42),
          inkWhisper,
        );
    }

    canvas
      ..drawPath(standardPetal, petalWash)
      ..drawPath(standardPetal, petalLine)
      ..drawLine(
        irisHead + Offset(0.0, s * 0.10),
        irisHead + Offset(0.0, -s * 0.94),
        inkWhisper,
      )
      ..drawCircle(
        irisHead + Offset(0.0, s * 0.02),
        2.2,
        Paint()..color = colors.gold.withValues(alpha: 0.85),
      );
  }

  @override
  bool shouldRepaint(covariant _MoonIrisPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

/// 2. *Crystal Dragonfly (晴海蜻蜓花窗)*
///
/// Museum-grade architectural leaded rose window & fine-line dragonfly etching:
/// concentric hairline geometry, subtle horizontal ripple rules, and veined
/// translucent wings tinted with `colors.primary`.
class TiffanyDragonflyArtwork extends StatelessWidget {
  const TiffanyDragonflyArtwork({super.key});

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    return CustomPaint(
      painter: _TiffanyDragonflyPainter(colors: colors),
      child: const SizedBox.expand(),
    );
  }
}

class _TiffanyDragonflyPainter extends CustomPainter {
  const _TiffanyDragonflyPainter({required this.colors});

  final ShioriColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    _paintEngravingPlate(
      canvas,
      size,
      colors,
      spotlightCenter: const Offset(0.50, 0.40),
      spotlightRadius: 0.44,
    );

    final double w = size.width;
    final double h = size.height;
    final bool isDark = colors.isDark;

    final Paint inkLine = Paint()
      ..color = colors.ink.withValues(alpha: isDark ? 0.65 : 0.62)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Paint inkWhisper = Paint()
      ..color = colors.ink.withValues(alpha: isDark ? 0.22 : 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.65;

    final Paint goldHair = Paint()
      ..color = colors.gold.withValues(alpha: isDark ? 0.56 : 0.52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75;

    // Architectural concentric glass rose window centered high.
    final Offset center = Offset(w * 0.50, h * 0.36);
    final double r = math.min(w, h) * 0.30;
    const int sectors = 12;
    for (int i = 0; i < sectors; i++) {
      final double a0 = (i / sectors) * math.pi * 2.0 - math.pi * 0.5;
      final double a1 = ((i + 1) / sectors) * math.pi * 2.0 - math.pi * 0.5;
      final Offset pEdge = center + Offset(math.cos(a0), math.sin(a0)) * r;
      canvas.drawLine(center, pEdge, inkWhisper);
      if (i == 1 || i == 4 || i == 7 || i == 10) {
        final Path wedge = Path()
          ..moveTo(center.dx, center.dy)
          ..arcTo(Rect.fromCircle(center: center, radius: r), a0, a1 - a0, false)
          ..close();
        canvas.drawPath(
          wedge,
          Paint()..color = colors.primary.withValues(alpha: isDark ? 0.12 : 0.065),
        );
      }
    }
    canvas
      ..drawCircle(center, r, inkLine)
      ..drawCircle(center, r * 0.66, goldHair)
      ..drawCircle(center, r * 0.30, inkWhisper);

    // Calm engraved horizontal water ripples along lower third.
    final double waterY = h * 0.74;
    for (int i = 0; i < 4; i++) {
      final double y = waterY + i * 9.0;
      final double inset = 28.0 + i * 18.0;
      if (w - inset * 2.0 <= 24.0) continue;
      final Path ripple = buildSinusoidalVinePath(
        width: w - inset * 2.0,
        startX: inset,
        centerY: y,
        amplitude: 1.8,
        wavelength: 64.0,
        phase: i * 1.1,
      );
      canvas.drawPath(ripple, i == 0 ? goldHair : inkWhisper);
    }

    // Minimalist lotus bud arc resting on the horizon ripple.
    final Offset lotusPos = Offset(w * 0.50, waterY - 1.0);
    final Path lotusArc = Path()
      ..moveTo(lotusPos.dx - 16.0, lotusPos.dy)
      ..quadraticBezierTo(lotusPos.dx, lotusPos.dy - 14.0, lotusPos.dx + 16.0, lotusPos.dy);
    canvas
      ..drawPath(lotusArc, inkLine)
      ..drawCircle(
        lotusPos + const Offset(0.0, -5.0),
        2.0,
        Paint()..color = colors.primary.withValues(alpha: isDark ? 0.78 : 0.65),
      );

    // Fine-line symmetrical dragonfly engraving.
    final Offset origin = Offset(w * 0.50, h * 0.42);
    final double span = math.min(w * 0.36, h * 0.48);
    final Paint wingWash = Paint()
      ..color = colors.primary.withValues(alpha: isDark ? 0.24 : 0.14);

    for (final double side in <double>[-1.0, 1.0]) {
      final Path foreWing = Path()
        ..moveTo(origin.dx + side * 2.5, origin.dy - 3.0)
        ..cubicTo(
          origin.dx + side * span * 0.36,
          origin.dy - span * 0.30,
          origin.dx + side * span * 0.90,
          origin.dy - span * 0.32,
          origin.dx + side * span,
          origin.dy - span * 0.10,
        )
        ..cubicTo(
          origin.dx + side * span * 0.78,
          origin.dy + span * 0.06,
          origin.dx + side * span * 0.30,
          origin.dy + 3.0,
          origin.dx + side * 2.5,
          origin.dy - 3.0,
        )
        ..close();

      final Path hindWing = Path()
        ..moveTo(origin.dx + side * 2.5, origin.dy + 2.0)
        ..cubicTo(
          origin.dx + side * span * 0.32,
          origin.dy - span * 0.01,
          origin.dx + side * span * 0.74,
          origin.dy + span * 0.08,
          origin.dx + side * span * 0.70,
          origin.dy + span * 0.25,
        )
        ..cubicTo(
          origin.dx + side * span * 0.46,
          origin.dy + span * 0.29,
          origin.dx + side * span * 0.22,
          origin.dy + span * 0.15,
          origin.dx + side * 2.5,
          origin.dy + 2.0,
        )
        ..close();

      canvas
        ..drawPath(foreWing, wingWash)
        ..drawPath(foreWing, inkLine)
        ..drawPath(hindWing, wingWash)
        ..drawPath(hindWing, inkLine);

      // Etched wing venation lines.
      for (int k = 1; k <= 3; k++) {
        final double f = k * 0.24;
        canvas.drawLine(
          Offset(
            origin.dx + side * span * f,
            origin.dy - span * (0.12 + f * 0.10),
          ),
          Offset(
            origin.dx + side * span * (f + 0.08),
            origin.dy + 1.0,
          ),
          inkWhisper,
        );
      }
    }

    // Slender etched thorax & segmented abdomen.
    canvas
      ..drawOval(
        Rect.fromCenter(center: origin + const Offset(0, -10), width: 6.5, height: 7.5),
        Paint()..color = colors.ink.withValues(alpha: isDark ? 0.78 : 0.72),
      )
      ..drawLine(
        origin + const Offset(0, -3),
        origin + Offset(0, span * 0.56),
        Paint()
          ..color = colors.ink.withValues(alpha: isDark ? 0.80 : 0.76)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    for (int s = 1; s <= 4; s++) {
      final double y = origin.dy + span * 0.10 * s;
      canvas.drawLine(
        Offset(origin.dx - 2.6, y),
        Offset(origin.dx + 2.6, y),
        goldHair,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TiffanyDragonflyPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

/// 3. *Panache Scriptorium (羽笔手稿工坊)*
///
/// Museum-grade folio study homage to `SXP-Simon/Panache`: double-hairline
/// sheet, delicate drop-cap plate, ruled copperplate script lines, minimalist
/// inkwell with translucent `colors.primary` wash, and etched quill feather.
class PanacheScriptoriumArtwork extends StatelessWidget {
  const PanacheScriptoriumArtwork({super.key});

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    return CustomPaint(
      painter: _PanacheScriptoriumPainter(colors: colors),
      child: const SizedBox.expand(),
    );
  }
}

class _PanacheScriptoriumPainter extends CustomPainter {
  const _PanacheScriptoriumPainter({required this.colors});

  final ShioriColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    _paintEngravingPlate(
      canvas,
      size,
      colors,
      spotlightCenter: const Offset(0.60, 0.45),
      spotlightRadius: 0.48,
    );

    final double w = size.width;
    final double h = size.height;
    final bool isDark = colors.isDark;

    final Paint inkLine = Paint()
      ..color = colors.ink.withValues(alpha: isDark ? 0.65 : 0.62)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Paint inkWhisper = Paint()
      ..color = colors.ink.withValues(alpha: isDark ? 0.22 : 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round;

    final Paint goldHair = Paint()
      ..color = colors.gold.withValues(alpha: isDark ? 0.62 : 0.56)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    // Quiet architectural folio sheet with double passe-partout rule.
    final Rect folio = Rect.fromCenter(
      center: Offset(w * 0.44, h * 0.53),
      width: w * 0.56,
      height: h * 0.62,
    );
    final RRect folioRR = RRect.fromRectAndRadius(folio, const Radius.circular(8.0));
    canvas
      ..drawRRect(
        folioRR,
        Paint()..color = colors.surface.withValues(alpha: isDark ? 0.92 : 0.96),
      )
      ..drawRRect(folioRR, inkLine)
      ..drawRRect(folioRR.deflate(5.0), inkWhisper);

    // Delicate engraved drop-cap square inside top-left of folio.
    final Rect capRect = Rect.fromLTWH(
      folio.left + folio.width * 0.13,
      folio.top + folio.height * 0.15,
      folio.width * 0.22,
      folio.width * 0.22,
    );
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(capRect, const Radius.circular(4.0)),
        Paint()..color = colors.primary.withValues(alpha: isDark ? 0.18 : 0.10),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(capRect, const Radius.circular(4.0)),
        goldHair,
      )
      ..drawCircle(capRect.center, capRect.width * 0.22, inkLine);

    // Calm ruled manuscript lines.
    for (int i = 0; i < 6; i++) {
      final double y = folio.top + folio.height * (0.21 + i * 0.105);
      final double startX = i < 2
          ? capRect.right + folio.width * 0.08
          : folio.left + folio.width * 0.13;
      final double endX = folio.right - folio.width * (i == 5 ? 0.36 : 0.13);
      if (endX <= startX + 8.0) continue;
      canvas.drawLine(Offset(startX, y), Offset(endX, y), inkWhisper);
    }

    // Minimalist glass inkwell tinted solely with translucent primary pigment.
    final Offset wellCenter = Offset(w * 0.72, h * 0.69);
    final double wellW = math.min(w, h) * 0.16;
    final double wellH = wellW * 0.78;
    final RRect wellBody = RRect.fromRectAndRadius(
      Rect.fromCenter(center: wellCenter, width: wellW, height: wellH),
      Radius.circular(wellW * 0.22),
    );
    canvas
      ..drawRRect(
        wellBody,
        Paint()..color = colors.primary.withValues(alpha: isDark ? 0.30 : 0.18),
      )
      ..drawRRect(wellBody, inkLine)
      // Fine champagne collar cap.
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: wellCenter + Offset(0.0, -wellH * 0.62),
            width: wellW * 0.56,
            height: wellH * 0.26,
          ),
          const Radius.circular(3.0),
        ),
        goldHair,
      );

    // Slender etched quill feather rising diagonally from the inkwell.
    final Offset qBase = wellCenter + Offset(0.0, -wellH * 0.58);
    final Offset qTip = Offset(w * 0.85, h * 0.17);
    final Path quillVane = Path()
      ..moveTo(qBase.dx, qBase.dy)
      ..cubicTo(
        qBase.dx - wellW * 0.35,
        h * 0.42,
        w * 0.70,
        h * 0.26,
        qTip.dx,
        qTip.dy,
      )
      ..cubicTo(
        w * 0.88,
        h * 0.31,
        qBase.dx + wellW * 0.75,
        h * 0.48,
        qBase.dx,
        qBase.dy,
      )
      ..close();
    canvas
      ..drawPath(
        quillVane,
        Paint()..color = colors.surface.withValues(alpha: isDark ? 0.55 : 0.86),
      )
      ..drawPath(quillVane, inkLine);

    final Path rachis = Path()
      ..moveTo(qBase.dx, qBase.dy + 4.0)
      ..quadraticBezierTo(w * 0.77, h * 0.40, qTip.dx, qTip.dy);
    canvas.drawPath(rachis, goldHair..strokeWidth = 1.0);

    // Minimalist botanical branch along left margin.
    final Path branch = Path()
      ..moveTo(w * 0.12, h * 0.18)
      ..cubicTo(w * 0.16, h * 0.38, w * 0.10, h * 0.58, w * 0.17, h * 0.78);
    canvas.drawPath(branch, inkWhisper..strokeWidth = 0.85);
    for (final ({Offset base, Offset tip, double bend}) leaf
        in <({Offset base, Offset tip, double bend})>[
          (base: Offset(w * 0.14, h * 0.30), tip: Offset(w * 0.21, h * 0.25), bend: -0.14),
          (base: Offset(w * 0.14, h * 0.45), tip: Offset(w * 0.08, h * 0.42), bend: 0.14),
          (base: Offset(w * 0.13, h * 0.62), tip: Offset(w * 0.20, h * 0.58), bend: -0.12),
        ]) {
      final Path blade = buildNouveauLeafPath(
        base: leaf.base,
        tip: leaf.tip,
        widthFactor: 0.42,
        curveOffset: leaf.bend,
      );
      canvas
        ..drawPath(
          blade,
          Paint()..color = colors.primary.withValues(alpha: isDark ? 0.18 : 0.10),
        )
        ..drawPath(blade, inkLine..strokeWidth = 0.75);
    }
  }

  @override
  bool shouldRepaint(covariant _PanacheScriptoriumPainter oldDelegate) =>
      oldDelegate.colors != colors;
}
