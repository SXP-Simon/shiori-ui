import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

/// 1. *La Lune & Iris (月光鸢尾)*
///
/// Airy Neo-Nouveau crescent moon framed by a pearlescent mosaic halo,
/// jewel iris & sakura blossoms, and sweeping silk-like ribbons.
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
    final Rect bounds = Offset.zero & size;
    final double w = size.width;
    final double h = size.height;
    final bool isDark = colors.isDark;

    // Bright twilight-pastel aurora wash (or luminous midnight iris in dark mode).
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? <Color>[
                  const Color(0xFF10132E),
                  const Color(0xFF2B2466),
                  Color.lerp(colors.primaryContainer, const Color(0xFF2E1A47), 0.45)!,
                ]
              : const <Color>[
                  Color(0xFF5D50F0),
                  Color(0xFFB39DFF),
                  Color(0xFFFCE7F3),
                  Color(0xFFF6FAF8),
                ],
          stops: isDark
              ? const <double>[0.0, 0.54, 1.0]
              : const <double>[0.0, 0.42, 0.78, 1.0],
        ).createShader(bounds),
    );

    final Offset center = Offset(w * 0.5, h * 0.42);
    final double haloR = math.min(w, h) * 0.37;

    // Outer pearlescent & sky-aqua celestial bloom.
    canvas.drawCircle(
      center,
      haloR * 1.48,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFFFFF).withValues(alpha: isDark ? 0.34 : 0.62),
            const Color(0xFF38BDF8).withValues(alpha: 0.22),
            const Color(0xFFF472B6).withValues(alpha: 0.14),
            const Color(0x00000000),
          ],
          stops: const <double>[0.0, 0.38, 0.68, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: haloR * 1.48)),
    );

    // Translucent pearl zodiac mosaic halo ring.
    const int wedges = 16;
    const double step = (2.0 * math.pi) / wedges;
    final Rect outerRect = Rect.fromCircle(center: center, radius: haloR);
    final Rect innerRect = Rect.fromCircle(center: center, radius: haloR * 0.72);
    final Paint pearlLine = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: isDark ? 0.58 : 0.80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95;

    for (int i = 0; i < wedges; i++) {
      final double a0 = -math.pi * 0.5 + i * step;
      final Path tile = Path()
        ..arcTo(outerRect, a0, step, true)
        ..arcTo(innerRect, a0 + step, -step, false)
        ..close();
      final Color fill = switch (i % 4) {
        0 => const Color(0xFFFFFFFF).withValues(alpha: isDark ? 0.24 : 0.40),
        1 => const Color(0xFFA78BFA).withValues(alpha: 0.36),
        2 => const Color(0xFFF472B6).withValues(alpha: 0.30),
        _ => const Color(0xFF7DD3FC).withValues(alpha: 0.32),
      };
      canvas
        ..drawPath(tile, Paint()..color = fill)
        ..drawPath(tile, pearlLine);

      final Offset pearlPos =
          center +
          Offset(math.cos(a0 + step * 0.5), math.sin(a0 + step * 0.5)) *
              (haloR * 0.86);
      canvas.drawCircle(
        pearlPos,
        math.max(1.3, haloR * 0.044),
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.92),
      );
    }

    // Concentric luminous bezel rings.
    canvas
      ..drawCircle(
        center,
        haloR * 1.06,
        Paint()
          ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.52)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      )
      ..drawCircle(
        center,
        haloR * 0.68,
        Paint()
          ..shader = RadialGradient(
            colors: isDark
                ? const <Color>[Color(0xFF312E81), Color(0xFF1E1B4B)]
                : const <Color>[Color(0xFF6366F1), Color(0xFF4338CA)],
          ).createShader(Rect.fromCircle(center: center, radius: haloR * 0.68))
          ..style = PaintingStyle.fill,
      )
      ..drawCircle(
        center,
        haloR * 0.68,
        Paint()
          ..color = const Color(0xFFFDE68A).withValues(alpha: 0.92)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.35,
      );

    // Bright pearl-to-sunlit-honey crescent moon nestled inside the halo.
    final Offset moonCenter = center + Offset(haloR * 0.06, -haloR * 0.03);
    final double moonR = haloR * 0.44;
    final Path moonOuter = Path()
      ..addOval(Rect.fromCircle(center: moonCenter, radius: moonR));
    final Path moonCut = Path()
      ..addOval(
        Rect.fromCircle(
          center: moonCenter + Offset(-moonR * 0.42, -moonR * 0.16),
          radius: moonR * 0.84,
        ),
      );
    final Path crescent = Path.combine(
      PathOperation.difference,
      moonOuter,
      moonCut,
    );
    canvas.drawPath(
      crescent,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFFFFFFF),
            Color(0xFFFEF3C7),
            Color(0xFFFBBF24),
          ],
        ).createShader(Rect.fromCircle(center: moonCenter, radius: moonR)),
    );

    // Crisp four-point Neo-Nouveau sparkles.
    _paintStar(canvas, Offset(w * 0.19, h * 0.22), haloR * 0.13, const Color(0xFFFFFFFF));
    _paintStar(canvas, Offset(w * 0.82, h * 0.20), haloR * 0.11, const Color(0xFFFEF3C7));
    _paintStar(
      canvas,
      center + Offset(-haloR * 0.26, -haloR * 0.18),
      haloR * 0.085,
      const Color(0xFFE0F2FE),
    );
    _paintStar(canvas, Offset(w * 0.78, h * 0.46), haloR * 0.075, const Color(0xFFFBCFE8));

    // Flowing pearl & sunlit-honey silk ribbons framing the lower composition.
    final Paint ribbonPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFFFFF).withValues(alpha: isDark ? 0.65 : 0.86)
      ..strokeWidth = 1.7;
    final Paint ribbonAccent = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFDE68A).withValues(alpha: 0.72)
      ..strokeWidth = 0.9;

    for (final double side in <double>[-1.0, 1.0]) {
      final Path ribbonA = Path()
        ..moveTo(w * 0.5 + side * haloR * 0.28, h * 0.98)
        ..cubicTo(
          w * 0.5 + side * w * 0.34,
          h * 0.82,
          w * 0.5 + side * w * 0.14,
          h * 0.64,
          w * 0.5 + side * w * 0.38,
          h * 0.52,
        )
        ..cubicTo(
          w * 0.5 + side * w * 0.48,
          h * 0.46,
          w * 0.5 + side * w * 0.44,
          h * 0.30,
          w * 0.5 + side * w * 0.32,
          h * 0.26,
        );
      final Path ribbonB = Path()
        ..moveTo(w * 0.5 + side * w * 0.08, h * 0.99)
        ..cubicTo(
          w * 0.5 + side * w * 0.44,
          h * 0.88,
          w * 0.5 + side * w * 0.34,
          h * 0.68,
          w * 0.5 + side * w * 0.18,
          h * 0.60,
        );
      canvas
        ..drawPath(ribbonA, ribbonPaint)
        ..drawPath(ribbonA, ribbonAccent)
        ..drawPath(ribbonB, ribbonPaint..strokeWidth = 1.1);
    }

    // Layered foreground jewel iris & sakura blossoms with spring emerald leaves.
    final List<({Offset pos, double r, double rot, Color fill, Color rim})> irises =
        <({Offset pos, double r, double rot, Color fill, Color rim})>[
          (
            pos: Offset(w * 0.24, h * 0.82),
            r: math.min(w, h) * 0.175,
            rot: -0.35,
            fill: const Color(0xFFF472B6),
            rim: const Color(0xFFDB2777),
          ),
          (
            pos: Offset(w * 0.76, h * 0.84),
            r: math.min(w, h) * 0.165,
            rot: 0.35,
            fill: const Color(0xFF38BDF8),
            rim: const Color(0xFF0284C7),
          ),
          (
            pos: Offset(w * 0.50, h * 0.85),
            r: math.min(w, h) * 0.205,
            rot: -math.pi * 0.5,
            fill: const Color(0xFF8B5CF6),
            rim: const Color(0xFF6344F5),
          ),
        ];

    for (final iris in irises) {
      final Path leftLeaf = buildNouveauLeafPath(
        base: Offset(iris.pos.dx, h),
        tip: iris.pos + Offset(-iris.r * 1.12, -iris.r * 0.18),
        widthFactor: 0.36,
        curveOffset: 0.18,
      );
      final Path rightLeaf = buildNouveauLeafPath(
        base: Offset(iris.pos.dx, h),
        tip: iris.pos + Offset(iris.r * 1.08, -iris.r * 0.22),
        widthFactor: 0.36,
        curveOffset: -0.18,
      );
      canvas
        ..drawPath(
          leftLeaf,
          Paint()..color = const Color(0xFF10B981).withValues(alpha: 0.80),
        )
        ..drawPath(
          rightLeaf,
          Paint()..color = const Color(0xFF34D399).withValues(alpha: 0.78),
        );

      final Path blossom = buildBlossomPath(
        center: iris.pos,
        outerRadius: iris.r,
        petals: 5,
        innerRadiusRatio: 0.30,
        petalWidthRatio: 0.64,
        rotation: iris.rot,
      );
      canvas
        ..drawPath(
          blossom,
          Paint()
            ..shader = RadialGradient(
              colors: <Color>[
                const Color(0xFFFFFFFF),
                iris.fill,
                iris.rim,
              ],
              stops: const <double>[0.0, 0.55, 1.0],
            ).createShader(Rect.fromCircle(center: iris.pos, radius: iris.r)),
        )
        ..drawPath(
          blossom,
          Paint()
            ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.88)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1,
        )
        ..drawCircle(
          iris.pos,
          iris.r * 0.16,
          Paint()..color = const Color(0xFFFBBF24),
        );
    }
  }

  void _paintStar(Canvas canvas, Offset c, double r, Color color) {
    final double p = r * 0.24;
    final Path star = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + p, c.dy - p, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + p, c.dy + p, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - p, c.dy + p, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - p, c.dy - p, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(star, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _MoonIrisPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

/// 2. *Crystal Dragonfly (晴海蜻蜓花窗)*
///
/// Bright translucent aqua, mint emerald, iris violet, and sunlit honey
/// stained-glass dragonfly hovering over sparkling water ripples and sakura lotus.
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
    final Rect bounds = Offset.zero & size;
    final double w = size.width;
    final double h = size.height;

    const Color lagoonBlue = Color(0xFF0284C7);
    const Color aquaGlow = Color(0xFF06B6D4);
    const Color skyPearl = Color(0xFFBAE6FD);
    const Color mintJade = Color(0xFF34D399);
    const Color irisTint = Color(0xFFA78BFA);
    const Color sakuraTint = Color(0xFFF9A8D4);
    const Color honey = Color(0xFFFDE68A);
    const Color deepTealCame = Color(0xFF0C4A6E);

    // Backlit crystal lagoon stained-glass wash.
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[lagoonBlue, aquaGlow, mintJade, skyPearl],
          stops: <double>[0.0, 0.38, 0.72, 1.0],
        ).createShader(bounds),
    );

    // Translucent pearl & glass leaded sun rays.
    final Offset sunCenter = Offset(w * 0.50, h * 0.30);
    final double maxR = math.max(w, h) * 0.88;
    const int sectors = 12;
    final Paint tealCame = Paint()
      ..color = deepTealCame.withValues(alpha: 0.36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final Paint pearlCame = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    for (int i = 0; i < sectors; i++) {
      final double a0 = (i / sectors) * math.pi * 2.0;
      final double a1 = ((i + 1) / sectors) * math.pi * 2.0;
      final Path wedge = Path()
        ..moveTo(sunCenter.dx, sunCenter.dy)
        ..lineTo(
          sunCenter.dx + math.cos(a0) * maxR,
          sunCenter.dy + math.sin(a0) * maxR,
        )
        ..lineTo(
          sunCenter.dx + math.cos(a1) * maxR,
          sunCenter.dy + math.sin(a1) * maxR,
        )
        ..close();
      final Color paneColor = switch (i % 4) {
        0 => skyPearl.withValues(alpha: 0.34),
        1 => honey.withValues(alpha: 0.28),
        2 => mintJade.withValues(alpha: 0.24),
        _ => irisTint.withValues(alpha: 0.22),
      };
      canvas
        ..drawPath(wedge, Paint()..color = paneColor)
        ..drawPath(wedge, tealCame)
        ..drawPath(wedge, pearlCame);
    }

    // Concentric leaded crystal rings around the sun.
    for (final double factor in <double>[0.18, 0.34, 0.54]) {
      final double r = math.min(w, h) * factor;
      canvas
        ..drawCircle(sunCenter, r, tealCame)
        ..drawCircle(sunCenter, r, pearlCame);
    }

    // Clear shimmering lagoon water and sinusoidal ripples.
    final double waterY = h * 0.72;
    canvas.drawRect(
      Rect.fromLTRB(0.0, waterY, w, h),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xD90EA5E9), Color(0xFF0369A1)],
        ).createShader(Rect.fromLTRB(0.0, waterY, w, h)),
    );

    final Path ripple1 = buildSinusoidalVinePath(
      width: w,
      centerY: waterY + 4.0,
      amplitude: 3.5,
      wavelength: w * 0.48,
    );
    final Path ripple2 = buildSinusoidalVinePath(
      width: w,
      centerY: waterY + 18.0,
      amplitude: 2.8,
      wavelength: w * 0.36,
      phase: 1.4,
    );
    canvas
      ..drawPath(
        ripple1,
        Paint()
          ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      )
      ..drawPath(
        ripple2,
        Paint()
          ..color = honey.withValues(alpha: 0.78)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.15,
      );

    // Vibrant jade lotus pads floating on the water.
    for (final ({double cx, double cy, double rx, double ry}) pad
        in <({double cx, double cy, double rx, double ry})>[
          (cx: w * 0.22, cy: h * 0.86, rx: w * 0.14, ry: h * 0.065),
          (cx: w * 0.78, cy: h * 0.85, rx: w * 0.15, ry: h * 0.07),
        ]) {
      final Rect pr = Rect.fromCenter(
        center: Offset(pad.cx, pad.cy),
        width: pad.rx * 2.0,
        height: pad.ry * 2.0,
      );
      canvas
        ..drawOval(
          pr,
          Paint()
            ..shader = const LinearGradient(
              colors: <Color>[Color(0xFF34D399), Color(0xFF059669)],
            ).createShader(pr),
        )
        ..drawOval(pr, pearlCame);
    }

    // Arching emerald-teal lotus reeds on both flanks.
    final Paint reedPaint = Paint()
      ..color = const Color(0xFF047857).withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final Path leftReed = Path()
      ..moveTo(w * 0.10, h)
      ..cubicTo(w * 0.08, h * 0.70, w * 0.16, h * 0.52, w * 0.28, h * 0.42);
    final Path rightReed = Path()
      ..moveTo(w * 0.90, h)
      ..cubicTo(w * 0.92, h * 0.68, w * 0.84, h * 0.48, w * 0.72, h * 0.38);
    canvas
      ..drawPath(leftReed, reedPaint)
      ..drawPath(rightReed, reedPaint);

    // Sakura-pink & snow-white lotus blossom rising at the bottom.
    final Offset lotusPos = Offset(w * 0.50, h * 0.82);
    final double lotusR = math.min(w, h) * 0.145;
    final Path lotus = buildBlossomPath(
      center: lotusPos,
      outerRadius: lotusR,
      petals: 6,
      innerRadiusRatio: 0.34,
      petalWidthRatio: 0.62,
      rotation: -math.pi * 0.5,
    );
    canvas
      ..drawPath(
        lotus,
        Paint()
          ..shader = const RadialGradient(
            colors: <Color>[Color(0xFFFFFFFF), sakuraTint, Color(0xFFEC4899)],
            stops: <double>[0.0, 0.6, 1.0],
          ).createShader(Rect.fromCircle(center: lotusPos, radius: lotusR)),
      )
      ..drawPath(lotus, pearlCame..strokeWidth = 1.3)
      ..drawCircle(lotusPos, lotusR * 0.22, Paint()..color = const Color(0xFFFBBF24));

    // Iridescent jewel stained-glass dragonfly hovering gracefully.
    final Offset dfOrigin = Offset(w * 0.50, h * 0.43);
    final double wingSpan = math.min(w * 0.42, h * 0.56);

    for (final double side in <double>[-1.0, 1.0]) {
      final Path foreWing = Path()
        ..moveTo(dfOrigin.dx, dfOrigin.dy - 4.0)
        ..cubicTo(
          dfOrigin.dx + side * wingSpan * 0.36,
          dfOrigin.dy - wingSpan * 0.36,
          dfOrigin.dx + side * wingSpan * 0.88,
          dfOrigin.dy - wingSpan * 0.42,
          dfOrigin.dx + side * wingSpan,
          dfOrigin.dy - wingSpan * 0.14,
        )
        ..cubicTo(
          dfOrigin.dx + side * wingSpan * 0.82,
          dfOrigin.dy + wingSpan * 0.04,
          dfOrigin.dx + side * wingSpan * 0.34,
          dfOrigin.dy + 4.0,
          dfOrigin.dx,
          dfOrigin.dy - 4.0,
        )
        ..close();

      final Path hindWing = Path()
        ..moveTo(dfOrigin.dx, dfOrigin.dy + 2.0)
        ..cubicTo(
          dfOrigin.dx + side * wingSpan * 0.32,
          dfOrigin.dy - wingSpan * 0.02,
          dfOrigin.dx + side * wingSpan * 0.78,
          dfOrigin.dy + wingSpan * 0.06,
          dfOrigin.dx + side * wingSpan * 0.74,
          dfOrigin.dy + wingSpan * 0.28,
        )
        ..cubicTo(
          dfOrigin.dx + side * wingSpan * 0.52,
          dfOrigin.dy + wingSpan * 0.34,
          dfOrigin.dx + side * wingSpan * 0.22,
          dfOrigin.dy + wingSpan * 0.18,
          dfOrigin.dx,
          dfOrigin.dy + 2.0,
        )
        ..close();

      final Paint wingFillFore = Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            const Color(0xFFFFFFFF).withValues(alpha: 0.90),
            const Color(0xFF38BDF8).withValues(alpha: 0.82),
            irisTint.withValues(alpha: 0.84),
            sakuraTint.withValues(alpha: 0.78),
          ],
        ).createShader(
          Rect.fromCenter(center: dfOrigin, width: wingSpan * 2, height: wingSpan),
        );
      final Paint wingFillHind = Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            honey.withValues(alpha: 0.86),
            mintJade.withValues(alpha: 0.82),
            aquaGlow.withValues(alpha: 0.82),
          ],
        ).createShader(
          Rect.fromCenter(center: dfOrigin, width: wingSpan * 2, height: wingSpan),
        );

      canvas
        ..drawPath(foreWing, wingFillFore)
        ..drawPath(foreWing, tealCame..strokeWidth = 1.6)
        ..drawPath(foreWing, pearlCame..strokeWidth = 1.0)
        ..drawPath(hindWing, wingFillHind)
        ..drawPath(hindWing, tealCame..strokeWidth = 1.4)
        ..drawPath(hindWing, pearlCame..strokeWidth = 0.95);

      for (int k = 1; k <= 3; k++) {
        final double frac = k * 0.24;
        final Offset pStart = Offset(
          dfOrigin.dx + side * wingSpan * frac,
          dfOrigin.dy - wingSpan * (0.14 + frac * 0.12),
        );
        final Offset pEnd = Offset(
          dfOrigin.dx + side * wingSpan * (frac + 0.06),
          dfOrigin.dy + 1.0,
        );
        canvas.drawLine(pStart, pEnd, pearlCame..strokeWidth = 1.05);
      }
    }

    // Dragonfly jeweled thorax & glistening aqua-emerald abdomen.
    canvas
      ..drawOval(
        Rect.fromCenter(center: dfOrigin + const Offset(0, -14), width: 10, height: 10),
        Paint()..color = const Color(0xFF0F766E),
      )
      ..drawCircle(
        dfOrigin + const Offset(-3, -15),
        2.5,
        Paint()..color = const Color(0xFFFB7185),
      )
      ..drawCircle(
        dfOrigin + const Offset(3, -15),
        2.5,
        Paint()..color = const Color(0xFFFB7185),
      );
    final Path abdomen = Path()
      ..moveTo(dfOrigin.dx - 4.0, dfOrigin.dy - 6.0)
      ..quadraticBezierTo(dfOrigin.dx, dfOrigin.dy - 10.0, dfOrigin.dx + 4.0, dfOrigin.dy - 6.0)
      ..lineTo(dfOrigin.dx + 1.8, dfOrigin.dy + wingSpan * 0.56)
      ..quadraticBezierTo(
        dfOrigin.dx,
        dfOrigin.dy + wingSpan * 0.62,
        dfOrigin.dx - 1.8,
        dfOrigin.dy + wingSpan * 0.56,
      )
      ..close();
    canvas
      ..drawPath(
        abdomen,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFF67E8F9), Color(0xFF10B981), Color(0xFF6366F1)],
          ).createShader(abdomen.getBounds()),
      )
      ..drawPath(abdomen, pearlCame..strokeWidth = 1.15);
  }

  @override
  bool shouldRepaint(covariant _TiffanyDragonflyPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

/// 3. *Panache Scriptorium (羽笔手稿工坊)*
///
/// Homage to `SXP-Simon/Panache`: crisp snow-canvas folio, jewel emerald glass
/// inkwell, luminous pearl quill, and fresh mint-emerald ivy flourishes.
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
    final Rect bounds = Offset.zero & size;
    final double w = size.width;
    final double h = size.height;
    final bool isDark = colors.isDark;

    // Bright morning-mist snow/mint/iris backdrop (or clean slate in dark mode).
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.15, -0.25),
          radius: 1.15,
          colors: isDark
              ? const <Color>[
                  Color(0xFF192638),
                  Color(0xFF111827),
                  Color(0xFF0A0E13),
                ]
              : const <Color>[
                  Color(0xFFFFFFFF),
                  Color(0xFFECFDF5),
                  Color(0xFFE0F2FE),
                  Color(0xFFEDE9FE),
                ],
          stops: isDark
              ? const <double>[0.0, 0.55, 1.0]
              : const <double>[0.0, 0.42, 0.76, 1.0],
        ).createShader(bounds),
    );

    // Subtle concentric luminous halo rings behind the folio.
    final Offset focal = Offset(w * 0.50, h * 0.48);
    for (int idx = 0; idx < 3; idx++) {
      final double factor = 0.28 + idx * 0.11;
      canvas.drawCircle(
        focal,
        math.min(w, h) * factor,
        Paint()
          ..color = (idx.isEven ? colors.primary : colors.wisteria)
              .withValues(alpha: isDark ? 0.24 : 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }

    // Crisp open snow-canvas folio sheet.
    final Rect folio = Rect.fromCenter(
      center: Offset(w * 0.46, h * 0.56),
      width: w * 0.64,
      height: h * 0.66,
    );
    final RRect folioRR = RRect.fromRectAndRadius(folio, const Radius.circular(14.0));
    canvas
      ..drawRRect(
        folioRR.shift(const Offset(4.0, 8.0)),
        Paint()
          ..color = (isDark ? const Color(0xFF000000) : const Color(0xFF0F241C))
              .withValues(alpha: isDark ? 0.34 : 0.08),
      )
      ..drawRRect(
        folioRR,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const <Color>[Color(0xFF1F2B3B), Color(0xFF16202E)]
                : const <Color>[Color(0xFFFFFFFF), Color(0xFFF6FAF8)],
          ).createShader(folio),
      )
      ..drawRRect(
        folioRR,
        Paint()
          ..color = colors.primary.withValues(alpha: isDark ? 0.55 : 0.34)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.35,
      )
      ..drawRRect(
        folioRR.deflate(5.0),
        Paint()
          ..color = colors.wisteria.withValues(alpha: 0.24)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );

    // Illuminated drop-cap square on the folio.
    final Rect capRect = Rect.fromLTWH(
      folio.left + folio.width * 0.12,
      folio.top + folio.height * 0.16,
      folio.width * 0.24,
      folio.width * 0.24,
    );
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(capRect, const Radius.circular(7.0)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              colors.wisteria.withValues(alpha: 0.26),
              colors.primary.withValues(alpha: 0.20),
            ],
          ).createShader(capRect),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(capRect, const Radius.circular(7.0)),
        Paint()
          ..color = colors.wisteria.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.15,
      )
      ..drawCircle(
        capRect.center,
        capRect.width * 0.22,
        Paint()
          ..color = colors.primary.withValues(alpha: 0.88)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );

    // Crisp calligraphic ink lines across the sheet.
    final Paint inkLine = Paint()
      ..color = (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155))
          .withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 6; i++) {
      final double y = folio.top + folio.height * (0.22 + i * 0.105);
      final double startX =
          i < 2 ? capRect.right + folio.width * 0.08 : folio.left + folio.width * 0.12;
      final double endX =
          folio.right - folio.width * (i == 5 ? 0.34 : 0.12);
      if (endX <= startX + 8.0) continue;
      final Path line = buildSinusoidalVinePath(
        width: endX - startX,
        startX: startX,
        centerY: y,
        amplitude: 0.9,
        wavelength: 28.0,
        phase: i * 0.8,
      );
      canvas.drawPath(line, inkLine);
    }

    // Vibrant emerald-to-violet gradient flourish loop near bottom of folio.
    final Path flourish = Path()
      ..moveTo(folio.left + folio.width * 0.16, folio.bottom - folio.height * 0.16)
      ..cubicTo(
        folio.center.dx - 16.0,
        folio.bottom - folio.height * 0.25,
        folio.center.dx + 14.0,
        folio.bottom - folio.height * 0.08,
        folio.right - folio.width * 0.20,
        folio.bottom - folio.height * 0.18,
      );
    canvas.drawPath(
      flourish,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[colors.primary, colors.wisteria, const Color(0xFFF472B6)],
        ).createShader(folio)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.45
        ..strokeCap = StrokeCap.round,
    );

    // Jewel emerald & lagoon glass inkwell perched bottom-right.
    final Offset wellCenter = Offset(w * 0.74, h * 0.72);
    final double wellR = math.min(w, h) * 0.11;
    final RRect wellBody = RRect.fromRectAndRadius(
      Rect.fromCenter(center: wellCenter, width: wellR * 1.9, height: wellR * 1.45),
      Radius.circular(wellR * 0.45),
    );
    canvas
      ..drawOval(
        Rect.fromCenter(
          center: wellCenter + Offset(0, wellR * 0.58),
          width: wellR * 2.2,
          height: wellR * 0.65,
        ),
        Paint()..color = const Color(0xFF064E3B).withValues(alpha: 0.18),
      )
      ..drawRRect(
        wellBody,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFF34D399), Color(0xFF10855D), Color(0xFF037B96)],
          ).createShader(wellBody.outerRect),
      )
      ..drawRRect(
        wellBody,
        Paint()
          ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      )
      ..drawCircle(
        wellCenter + Offset(-wellR * 0.42, -wellR * 0.18),
        wellR * 0.22,
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.34),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: wellCenter + Offset(0, -wellR * 0.78),
            width: wellR * 1.15,
            height: wellR * 0.44,
          ),
          Radius.circular(wellR * 0.16),
        ),
        Paint()
          ..shader = const LinearGradient(
            colors: <Color>[Color(0xFFFEF08A), Color(0xFFFBBF24), Color(0xFFF59E0B)],
          ).createShader(Rect.fromCircle(center: wellCenter, radius: wellR)),
      );

    // Luminous pearl & iridescent iris quill feather rising out of the inkwell.
    final Offset quillBase = wellCenter + Offset(0, -wellR * 0.72);
    final Offset quillTip = Offset(w * 0.88, h * 0.14);
    final Path quillVane = Path()
      ..moveTo(quillBase.dx, quillBase.dy)
      ..cubicTo(
        quillBase.dx - wellR * 0.6,
        h * 0.42,
        w * 0.70,
        h * 0.24,
        quillTip.dx,
        quillTip.dy,
      )
      ..cubicTo(
        w * 0.90,
        h * 0.30,
        quillBase.dx + wellR * 1.2,
        h * 0.50,
        quillBase.dx,
        quillBase.dy,
      )
      ..close();
    canvas
      ..drawPath(
        quillVane,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: <Color>[Color(0xFFE0F2FE), Color(0xFFFFFFFF), Color(0xFFEDE9FE)],
          ).createShader(quillVane.getBounds()),
      )
      ..drawPath(
        quillVane,
        Paint()
          ..color = colors.primary.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );

    final Path quillShaft = Path()
      ..moveTo(quillBase.dx, quillBase.dy + 6.0)
      ..quadraticBezierTo(w * 0.78, h * 0.40, quillTip.dx, quillTip.dy);
    canvas.drawPath(
      quillShaft,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[const Color(0xFFFBBF24), colors.primary],
        ).createShader(quillVane.getBounds())
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round,
    );

    // Fresh spring emerald & mint-jade ivy vine hugging the top-left corner.
    final Path ivyStem = Path()
      ..moveTo(w * 0.04, h * 0.02)
      ..cubicTo(w * 0.14, h * 0.24, w * 0.06, h * 0.46, w * 0.18, h * 0.72);
    canvas.drawPath(
      ivyStem,
      Paint()
        ..color = const Color(0xFF10B981).withValues(alpha: 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round,
    );

    final List<({Offset base, Offset tip, double bend, Color fill})> ivyLeaves =
        <({Offset base, Offset tip, double bend, Color fill})>[
          (base: Offset(w * 0.08, h * 0.12), tip: Offset(w * 0.20, h * 0.14), bend: -0.15, fill: const Color(0xFF34D399)),
          (base: Offset(w * 0.10, h * 0.26), tip: Offset(w * 0.02, h * 0.34), bend: 0.14, fill: const Color(0xFF10B981)),
          (base: Offset(w * 0.09, h * 0.40), tip: Offset(w * 0.22, h * 0.46), bend: -0.16, fill: const Color(0xFF2DD4BF)),
          (base: Offset(w * 0.12, h * 0.54), tip: Offset(w * 0.04, h * 0.64), bend: 0.14, fill: const Color(0xFF34D399)),
          (base: Offset(w * 0.16, h * 0.66), tip: Offset(w * 0.26, h * 0.74), bend: -0.12, fill: const Color(0xFF10B981)),
        ];
    for (final leaf in ivyLeaves) {
      final Path blade = buildNouveauLeafPath(
        base: leaf.base,
        tip: leaf.tip,
        widthFactor: 0.50,
        curveOffset: leaf.bend,
      );
      canvas
        ..drawPath(blade, Paint()..color = leaf.fill.withValues(alpha: 0.86))
        ..drawPath(
          blade,
          Paint()
            ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.72)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.75,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _PanacheScriptoriumPainter oldDelegate) =>
      oldDelegate.colors != colors;
}
