import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

/// 1. *La Lune & Iris (月光鸢尾)*
///
/// Mucha-inspired crescent moon framed by a golden mosaic zodiac halo, layered
/// wisteria iris blooms, and sweeping whiplash hair-like ribbons.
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

    // Nocturnal-to-dawn parchment sky wash.
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? <Color>[
                  const Color(0xFF1A1630),
                  const Color(0xFF2B2448),
                  Color.lerp(colors.goldContainer, const Color(0xFF1C261E), 0.5)!,
                ]
              : <Color>[
                  const Color(0xFF2A2648),
                  const Color(0xFF6B5A94),
                  const Color(0xFFE8D9B5),
                ],
          stops: const <double>[0.0, 0.55, 1.0],
        ).createShader(bounds),
    );

    final Offset center = Offset(w * 0.5, h * 0.44);
    final double haloR = math.min(w, h) * 0.37;

    // Outer celestial glow.
    canvas.drawCircle(
      center,
      haloR * 1.45,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            colors.gold.withValues(alpha: 0.42),
            colors.wisteria.withValues(alpha: 0.16),
            const Color(0x00000000),
          ],
          stops: const <double>[0.0, 0.58, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: haloR * 1.45)),
    );

    // Zodiac mosaic wedge ring.
    const int wedges = 16;
    const double step = (2.0 * math.pi) / wedges;
    final Rect outerRect = Rect.fromCircle(center: center, radius: haloR);
    final Rect innerRect = Rect.fromCircle(center: center, radius: haloR * 0.72);
    final Paint leadPaint = Paint()
      ..color = colors.gold.withValues(alpha: 0.84)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    for (int i = 0; i < wedges; i++) {
      final double a0 = -math.pi * 0.5 + i * step;
      final Path tile = Path()
        ..arcTo(outerRect, a0, step, true)
        ..arcTo(innerRect, a0 + step, -step, false)
        ..close();
      final Color fill = switch (i % 3) {
        0 => colors.gold.withValues(alpha: 0.34),
        1 => colors.wisteria.withValues(alpha: 0.36),
        _ => const Color(0xFFF5ECD2).withValues(alpha: 0.24),
      };
      canvas
        ..drawPath(tile, Paint()..color = fill)
        ..drawPath(tile, leadPaint);

      final Offset pearlPos =
          center +
          Offset(math.cos(a0 + step * 0.5), math.sin(a0 + step * 0.5)) *
              (haloR * 0.86);
      canvas.drawCircle(
        pearlPos,
        math.max(1.2, haloR * 0.045),
        Paint()..color = const Color(0xFFFBF3D5).withValues(alpha: 0.85),
      );
    }

    // Concentric gilded bezel rings.
    canvas
      ..drawCircle(
        center,
        haloR * 1.06,
        Paint()
          ..color = colors.gold.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      )
      ..drawCircle(
        center,
        haloR * 0.68,
        Paint()
          ..color = const Color(0xFF1F1B38).withValues(alpha: 0.65)
          ..style = PaintingStyle.fill,
      )
      ..drawCircle(
        center,
        haloR * 0.68,
        Paint()
          ..color = colors.gold.withValues(alpha: 0.92)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );

    // Crescent moon nestled inside the halo.
    final Offset moonCenter = center + Offset(haloR * 0.06, -haloR * 0.04);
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
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            const Color(0xFFFFF8DF),
            colors.gold,
            const Color(0xFFD8A836),
          ],
        ).createShader(Rect.fromCircle(center: moonCenter, radius: moonR)),
    );

    // Twinkling four-point Art Nouveau stars.
    _paintStar(canvas, Offset(w * 0.20, h * 0.24), haloR * 0.13, const Color(0xFFFDF3CE));
    _paintStar(canvas, Offset(w * 0.81, h * 0.22), haloR * 0.11, const Color(0xFFFDF3CE));
    _paintStar(canvas, center + Offset(-haloR * 0.26, -haloR * 0.18), haloR * 0.08, const Color(0xFFE7DEFF));
    _paintStar(canvas, Offset(w * 0.78, h * 0.48), haloR * 0.07, colors.gold);

    // Swirling hair-like golden ribbons framing the lower composition.
    final Paint ribbonPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = colors.gold.withValues(alpha: 0.78)
      ..strokeWidth = 1.6;
    final Paint ribbonHighlight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFF4D2).withValues(alpha: 0.45)
      ..strokeWidth = 0.8;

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
        ..drawPath(ribbonA, ribbonHighlight)
        ..drawPath(ribbonB, ribbonPaint..strokeWidth = 1.0);
    }

    // Layered foreground iris blossoms & wisteria silhouettes.
    final List<({Offset pos, double r, double rot, Color fill})> irises =
        <({Offset pos, double r, double rot, Color fill})>[
          (
            pos: Offset(w * 0.24, h * 0.82),
            r: math.min(w, h) * 0.17,
            rot: -0.35,
            fill: const Color(0xFF9C7FD1),
          ),
          (
            pos: Offset(w * 0.76, h * 0.84),
            r: math.min(w, h) * 0.16,
            rot: 0.35,
            fill: const Color(0xFF8366B8),
          ),
          (
            pos: Offset(w * 0.50, h * 0.86),
            r: math.min(w, h) * 0.20,
            rot: -math.pi * 0.5,
            fill: const Color(0xFFBBA4E6),
          ),
        ];

    for (final iris in irises) {
      final Path leftLeaf = buildNouveauLeafPath(
        base: Offset(iris.pos.dx, h),
        tip: iris.pos + Offset(-iris.r * 1.1, -iris.r * 0.18),
        widthFactor: 0.36,
        curveOffset: 0.18,
      );
      final Path rightLeaf = buildNouveauLeafPath(
        base: Offset(iris.pos.dx, h),
        tip: iris.pos + Offset(iris.r * 1.05, -iris.r * 0.22),
        widthFactor: 0.36,
        curveOffset: -0.18,
      );
      canvas
        ..drawPath(
          leftLeaf,
          Paint()..color = colors.leaf.withValues(alpha: 0.65),
        )
        ..drawPath(
          rightLeaf,
          Paint()..color = colors.leaf.withValues(alpha: 0.55),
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
                const Color(0xFFF6F0FF),
                iris.fill,
                Color.lerp(iris.fill, const Color(0xFF392759), 0.45)!,
              ],
            ).createShader(Rect.fromCircle(center: iris.pos, radius: iris.r)),
        )
        ..drawPath(
          blossom,
          Paint()
            ..color = colors.gold.withValues(alpha: 0.88)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.05,
        )
        ..drawCircle(
          iris.pos,
          iris.r * 0.16,
          Paint()..color = colors.gold,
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

/// 2. *Tiffany Dragonfly (蒂芙尼蜻蜓花窗)*
///
/// Iridescent peacock-teal and amber leaded stained-glass dragonfly wings
/// hovering over arched lotus pads and water reeds.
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

    const Color deepTeal = Color(0xFF0E474C);
    const Color peacock = Color(0xFF218386);
    const Color opalAqua = Color(0xFF7FD0CE);
    const Color amber = Color(0xFFE5B13A);
    const Color honey = Color(0xFFF6D984);
    const Color cameo = Color(0xFF241B10);

    // Backlit Favrile glass background gradient.
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[deepTeal, peacock, Color(0xFF3E6F64), amber],
          stops: <double>[0.0, 0.42, 0.72, 1.0],
        ).createShader(bounds),
    );

    // Leaded radial sun rays behind the dragonfly.
    final Offset sunCenter = Offset(w * 0.50, h * 0.30);
    final double maxR = math.max(w, h) * 0.85;
    const int sectors = 12;
    final Paint leadCame = Paint()
      ..color = cameo.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final Paint brassCame = Paint()
      ..color = honey.withValues(alpha: 0.62)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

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
        0 => opalAqua.withValues(alpha: 0.28),
        1 => honey.withValues(alpha: 0.22),
        2 => peacock.withValues(alpha: 0.32),
        _ => const Color(0xFF6B5A94).withValues(alpha: 0.24),
      };
      canvas
        ..drawPath(wedge, Paint()..color = paneColor)
        ..drawPath(wedge, leadCame)
        ..drawPath(wedge, brassCame);
    }

    // Concentric leaded glass rings around the sun.
    for (final double factor in <double>[0.18, 0.34, 0.54]) {
      final double r = math.min(w, h) * factor;
      canvas
        ..drawCircle(sunCenter, r, leadCame)
        ..drawCircle(sunCenter, r, brassCame);
    }

    // Arched lotus reeds and sinusoidal pond ripples below.
    final double waterY = h * 0.72;
    canvas.drawRect(
      Rect.fromLTRB(0.0, waterY, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            deepTeal.withValues(alpha: 0.85),
            const Color(0xFF0A2E31),
          ],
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
          ..color = honey.withValues(alpha: 0.70)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      )
      ..drawPath(
        ripple2,
        Paint()
          ..color = opalAqua.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );

    // Lotus pads floating on the water.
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
        ..drawOval(pr, Paint()..color = const Color(0xFF2D6A56))
        ..drawOval(pr, leadCame)
        ..drawOval(pr, brassCame);
    }

    // Arching lotus reeds on both flanks.
    final Paint reedPaint = Paint()
      ..color = cameo.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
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

    // Center lotus blossom rising at the bottom.
    final Offset lotusPos = Offset(w * 0.50, h * 0.82);
    final double lotusR = math.min(w, h) * 0.14;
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
            colors: <Color>[Color(0xFFFFF5DC), Color(0xFFD68FA0)],
          ).createShader(Rect.fromCircle(center: lotusPos, radius: lotusR)),
      )
      ..drawPath(lotus, leadCame..strokeWidth = 1.4)
      ..drawCircle(lotusPos, lotusR * 0.22, Paint()..color = amber);

    // Hero stained-glass dragonfly hovering gracefully.
    final Offset dfOrigin = Offset(w * 0.50, h * 0.43);
    final double wingSpan = math.min(w * 0.42, h * 0.56);

    for (final double side in <double>[-1.0, 1.0]) {
      // Forewing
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

      // Hindwing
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
            amber.withValues(alpha: 0.90),
            opalAqua.withValues(alpha: 0.84),
            const Color(0xFF8C72C9).withValues(alpha: 0.86),
          ],
        ).createShader(Rect.fromCenter(center: dfOrigin, width: wingSpan * 2, height: wingSpan));
      final Paint wingFillHind = Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            honey.withValues(alpha: 0.88),
            peacock.withValues(alpha: 0.85),
          ],
        ).createShader(Rect.fromCenter(center: dfOrigin, width: wingSpan * 2, height: wingSpan));

      canvas
        ..drawPath(foreWing, wingFillFore)
        ..drawPath(foreWing, leadCame..strokeWidth = 2.0)
        ..drawPath(foreWing, brassCame)
        ..drawPath(hindWing, wingFillHind)
        ..drawPath(hindWing, leadCame..strokeWidth = 1.8)
        ..drawPath(hindWing, brassCame);

      // Delicate leaded wing-cell filigree lines.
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
        canvas.drawLine(pStart, pEnd, leadCame..strokeWidth = 1.15);
      }
    }

    // Dragonfly jeweled thorax & segmented amber abdomen.
    canvas
      ..drawOval(
        Rect.fromCenter(center: dfOrigin + const Offset(0, -14), width: 10, height: 10),
        Paint()..color = cameo,
      )
      ..drawCircle(
        dfOrigin + const Offset(-3, -15),
        2.4,
        Paint()..color = const Color(0xFFD9644A),
      )
      ..drawCircle(
        dfOrigin + const Offset(3, -15),
        2.4,
        Paint()..color = const Color(0xFFD9644A),
      );
    final Path abdomen = Path()
      ..moveTo(dfOrigin.dx - 4.0, dfOrigin.dy - 6.0)
      ..quadraticBezierTo(dfOrigin.dx, dfOrigin.dy - 10.0, dfOrigin.dx + 4.0, dfOrigin.dy - 6.0)
      ..lineTo(dfOrigin.dx + 1.8, dfOrigin.dy + wingSpan * 0.56)
      ..quadraticBezierTo(dfOrigin.dx, dfOrigin.dy + wingSpan * 0.62, dfOrigin.dx - 1.8, dfOrigin.dy + wingSpan * 0.56)
      ..close();
    canvas
      ..drawPath(
        abdomen,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[opalAqua, peacock, amber],
          ).createShader(abdomen.getBounds()),
      )
      ..drawPath(abdomen, leadCame..strokeWidth = 1.6);
  }

  @override
  bool shouldRepaint(covariant _TiffanyDragonflyPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

/// 3. *Panache Scriptorium (羽笔手稿工坊)*
///
/// Homage to `SXP-Simon/Panache`: warm illuminated parchment folio, white quill
/// feather in a gilded inkwell, cascading ivy, and subtle calligraphic flourish lines.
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

    // Warm sunlit desk/parchment backdrop.
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.0, -0.2),
          radius: 1.05,
          colors: isDark
              ? <Color>[
                  const Color(0xFF2B241A),
                  const Color(0xFF1A1F18),
                  const Color(0xFF101511),
                ]
              : const <Color>[
                  Color(0xFFFFF8E8),
                  Color(0xFFF0E4C8),
                  Color(0xFFDCC9A3),
                ],
        ).createShader(bounds),
    );

    // Subtle concentric manuscript halo lines behind the folio.
    final Offset focal = Offset(w * 0.50, h * 0.48);
    for (final double factor in <double>[0.28, 0.39, 0.50]) {
      canvas.drawCircle(
        focal,
        math.min(w, h) * factor,
        Paint()
          ..color = colors.gold.withValues(alpha: 0.22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
    }

    // Open parchment folio sheet.
    final Rect folio = Rect.fromCenter(
      center: Offset(w * 0.46, h * 0.56),
      width: w * 0.64,
      height: h * 0.66,
    );
    final RRect folioRR = RRect.fromRectAndRadius(folio, const Radius.circular(12.0));
    canvas
      ..drawRRect(
        folioRR.shift(const Offset(4.0, 6.0)),
        Paint()..color = const Color(0xFF2D2110).withValues(alpha: 0.22),
      )
      ..drawRRect(
        folioRR,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const <Color>[Color(0xFF332D22), Color(0xFF242018)]
                : const <Color>[Color(0xFFFFFCF3), Color(0xFFF4EBD3)],
          ).createShader(folio),
      )
      ..drawRRect(
        folioRR,
        Paint()
          ..color = colors.gold.withValues(alpha: 0.78)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      )
      ..drawRRect(
        folioRR.deflate(5.0),
        Paint()
          ..color = colors.gold.withValues(alpha: 0.38)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.75,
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
        RRect.fromRectAndRadius(capRect, const Radius.circular(6.0)),
        Paint()..color = colors.wisteria.withValues(alpha: 0.28),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(capRect, const Radius.circular(6.0)),
        Paint()
          ..color = colors.gold.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      )
      ..drawCircle(
        capRect.center,
        capRect.width * 0.22,
        Paint()
          ..color = colors.primary.withValues(alpha: 0.78)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );

    // Delicate calligraphic ink flourish lines across the parchment.
    final Paint inkLine = Paint()
      ..color = (isDark ? const Color(0xFFD8CBB2) : ShioriGardenTokens.sepiaInk)
          .withValues(alpha: 0.52)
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

    // Calligraphic gold flourish loop near bottom of folio.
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
        ..color = colors.gold.withValues(alpha: 0.82)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..strokeCap = StrokeCap.round,
    );

    // Gilded inkwell perched bottom-right.
    final Offset wellCenter = Offset(w * 0.74, h * 0.72);
    final double wellR = math.min(w, h) * 0.11;
    canvas
      ..drawOval(
        Rect.fromCenter(center: wellCenter + Offset(0, wellR * 0.55), width: wellR * 2.2, height: wellR * 0.7),
        Paint()..color = const Color(0xFF1A140B).withValues(alpha: 0.24),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: wellCenter, width: wellR * 1.9, height: wellR * 1.45),
          Radius.circular(wellR * 0.45),
        ),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFF3E6B5C), Color(0xFF1B3A35), Color(0xFF0E211D)],
          ).createShader(Rect.fromCircle(center: wellCenter, radius: wellR)),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: wellCenter, width: wellR * 1.9, height: wellR * 1.45),
          Radius.circular(wellR * 0.45),
        ),
        Paint()
          ..color = colors.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.35,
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
            colors: <Color>[Color(0xFFF6E6AF), Color(0xFFC9A227), Color(0xFF8C6914)],
          ).createShader(Rect.fromCircle(center: wellCenter, radius: wellR)),
      );

    // Sweeping white & gold quill feather rising out of the inkwell.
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
            colors: <Color>[Color(0xFFEBDDB8), Color(0xFFFFFDF8), Color(0xFFF1E6C8)],
          ).createShader(quillVane.getBounds()),
      )
      ..drawPath(
        quillVane,
        Paint()
          ..color = colors.gold.withValues(alpha: 0.86)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );

    final Path quillShaft = Path()
      ..moveTo(quillBase.dx, quillBase.dy + 6.0)
      ..quadraticBezierTo(w * 0.78, h * 0.40, quillTip.dx, quillTip.dy);
    canvas.drawPath(
      quillShaft,
      Paint()
        ..color = colors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    // Cascading top-left ivy vine hugging the poster corner.
    final Path ivyStem = Path()
      ..moveTo(w * 0.04, h * 0.02)
      ..cubicTo(w * 0.14, h * 0.24, w * 0.06, h * 0.46, w * 0.18, h * 0.72);
    canvas.drawPath(
      ivyStem,
      Paint()
        ..color = colors.leaf.withValues(alpha: 0.86)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    final List<({Offset base, Offset tip, double bend})> ivyLeaves =
        <({Offset base, Offset tip, double bend})>[
          (base: Offset(w * 0.08, h * 0.12), tip: Offset(w * 0.20, h * 0.14), bend: -0.15),
          (base: Offset(w * 0.10, h * 0.26), tip: Offset(w * 0.02, h * 0.34), bend: 0.14),
          (base: Offset(w * 0.09, h * 0.40), tip: Offset(w * 0.22, h * 0.46), bend: -0.16),
          (base: Offset(w * 0.12, h * 0.54), tip: Offset(w * 0.04, h * 0.64), bend: 0.14),
          (base: Offset(w * 0.16, h * 0.66), tip: Offset(w * 0.26, h * 0.74), bend: -0.12),
        ];
    for (final leaf in ivyLeaves) {
      final Path blade = buildNouveauLeafPath(
        base: leaf.base,
        tip: leaf.tip,
        widthFactor: 0.50,
        curveOffset: leaf.bend,
      );
      canvas
        ..drawPath(blade, Paint()..color = colors.leaf.withValues(alpha: 0.72))
        ..drawPath(
          blade,
          Paint()
            ..color = colors.gold.withValues(alpha: 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.7,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _PanacheScriptoriumPainter oldDelegate) =>
      oldDelegate.colors != colors;
}
