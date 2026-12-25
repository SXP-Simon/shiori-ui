import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/theme_barrel.dart';

/// An Alphonse Mucha concentric zodiac and mosaic floral halo framing a central
/// emblem, portrait, glyph, or monogram.
class ShioriMuchaHalo extends StatefulWidget {
  /// Creates a decorative concentric Mucha halo widget.
  const ShioriMuchaHalo({
    super.key,
    this.size = 240.0,
    this.child,
    this.animate = false,
    this.petals = 12,
    this.goldColor,
    this.accentColor,
    this.leafColor,
    this.surfaceColor,
    this.semanticLabel,
  });

  /// Outer square diameter of the halo in logical pixels.
  final double size;

  /// Optional centered content rendered upright inside the inner bezel.
  final Widget? child;

  /// When `true` and reduced motion is off, rotates the halo serenely.
  ///
  /// Defaults to `false` so widget tests and `pumpAndSettle` terminate cleanly.
  final bool animate;

  /// Number of radiating lily petals and mosaic segments around the ring.
  final int petals;

  /// Override color for the gilded rings, pearls, and lead lines.
  final Color? goldColor;

  /// Override color for secondary mosaic arcs (defaults to theme wisteria).
  final Color? accentColor;

  /// Override color for botanical sage mosaic segments (defaults to theme leaf).
  final Color? leafColor;

  /// Override fill color for the inner circular medallion disc.
  final Color? surfaceColor;

  /// Optional accessibility label for screen readers.
  final String? semanticLabel;

  @override
  State<ShioriMuchaHalo> createState() => _ShioriMuchaHaloState();
}

class _ShioriMuchaHaloState extends State<ShioriMuchaHalo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 48),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant ShioriMuchaHalo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (ShioriMotion.shouldAnimate(context, widget.animate)) {
      if (!_rotationController.isAnimating) {
        _rotationController.repeat();
      }
    } else if (_rotationController.isAnimating) {
      _rotationController.stop();
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = ShioriTheme.of(context).colorScheme;
    final Color effectiveLine =
        widget.goldColor ??
        colors.primary.withValues(alpha: colors.isDark ? 0.42 : 0.34);
    final Color effectivePearl = widget.goldColor ?? colors.gold;
    final Color effectiveAccent = widget.accentColor ?? colors.wisteria;
    final Color effectiveLeaf = widget.leafColor ?? colors.leaf;
    final Color effectiveSurface = widget.surfaceColor ?? colors.surfaceElevated;
    final int safePetals = widget.petals.clamp(6, 24);

    final Widget haloArtwork = ExcludeSemantics(
      child: RotationTransition(
        turns: _rotationController,
        child: CustomPaint(
          painter: _MuchaHaloPainter(
            petals: safePetals,
            lineColor: effectiveLine,
            pearlColor: effectivePearl,
            accentColor: effectiveAccent,
            leafColor: effectiveLeaf,
            surfaceColor: effectiveSurface,
            highlightColor: colors.isDark
                ? colors.ink
                : ShioriGardenTokens.pureWhite,
            isDark: colors.isDark,
          ),
        ),
      ),
    );

    final double innerSize = widget.size * 0.50;

    return Semantics(
      label: widget.semanticLabel,
      image: widget.semanticLabel != null && widget.child == null,
      child: SizedBox.square(
        dimension: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Positioned.fill(child: haloArtwork),
            if (widget.child != null)
              SizedBox.square(
                dimension: innerSize,
                child: Center(child: widget.child),
              ),
          ],
        ),
      ),
    );
  }
}

class _MuchaHaloPainter extends CustomPainter {
  const _MuchaHaloPainter({
    required this.petals,
    required this.lineColor,
    required this.pearlColor,
    required this.accentColor,
    required this.leafColor,
    required this.surfaceColor,
    required this.highlightColor,
    required this.isDark,
  });

  final int petals;
  final Color lineColor;
  final Color pearlColor;
  final Color accentColor;
  final Color leafColor;
  final Color surfaceColor;
  final Color highlightColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final double dim = math.min(size.width, size.height);
    if (dim <= 8.0) return;

    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    final double outerR = dim * 0.48;
    final double pearlRingR = dim * 0.445;
    final double archOuterR = dim * 0.415;
    final double mosaicOuterR = dim * 0.39;
    final double mosaicInnerR = dim * 0.295;
    final double innerBezelR = dim * 0.275;
    final double sector = (2.0 * math.pi) / petals;

    // 1. Soft atmospheric radial aura behind the halo.
    canvas.drawCircle(
      center,
      outerR * 1.03,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            lineColor.withValues(alpha: isDark ? 0.16 : 0.12),
            accentColor.withValues(alpha: isDark ? 0.12 : 0.08),
            accentColor.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.42, 0.78, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: outerR * 1.03)),
    );

    // 2. Mosaic-like soft translucent annular sector ring.
    final Rect mosaicOuterRect = Rect.fromCircle(center: center, radius: mosaicOuterR);
    final Rect mosaicInnerRect = Rect.fromCircle(center: center, radius: mosaicInnerR);
    final Paint dividerPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (dim * 0.004).clamp(0.75, 1.0);

    for (int i = 0; i < petals; i++) {
      final double startAngle = -math.pi * 0.5 + i * sector;
      final Color tileColor = switch (i % 3) {
        0 => lineColor.withValues(alpha: isDark ? 0.16 : 0.11),
        1 => accentColor.withValues(alpha: isDark ? 0.18 : 0.12),
        _ => leafColor.withValues(alpha: isDark ? 0.16 : 0.11),
      };

      final Path sectorPath = Path()
        ..arcTo(mosaicOuterRect, startAngle, sector, true)
        ..arcTo(mosaicInnerRect, startAngle + sector, -sector, false)
        ..close();

      canvas
        ..drawPath(
          sectorPath,
          Paint()
            ..color = tileColor
            ..style = PaintingStyle.fill,
        )
        ..drawPath(sectorPath, dividerPaint);
    }

    // 3. Radiating pointed lily/petal silhouettes across the mosaic band.
    final double petalBaseR = mosaicInnerR + (dim * 0.005);
    final double petalTipR = mosaicOuterR - (dim * 0.008);
    final double petalSpan = sector * 0.34;

    final Paint petalStroke = Paint()
      ..color = lineColor.withValues(alpha: (lineColor.a * 1.15).clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = (dim * 0.0042).clamp(0.75, 1.05)
      ..strokeJoin = StrokeJoin.round;

    for (int i = 0; i < petals; i++) {
      final double midAngle = -math.pi * 0.5 + (i + 0.5) * sector;
      Offset polar(double r, double a) => Offset(
        center.dx + r * math.cos(a),
        center.dy + r * math.sin(a),
      );

      final Offset base = polar(petalBaseR, midAngle);
      final Offset leftCtrl1 = polar(
        petalBaseR + (petalTipR - petalBaseR) * 0.38,
        midAngle - petalSpan,
      );
      final Offset leftCtrl2 = polar(
        petalBaseR + (petalTipR - petalBaseR) * 0.78,
        midAngle - petalSpan * 0.45,
      );
      final Offset tip = polar(petalTipR, midAngle);
      final Offset rightCtrl1 = polar(
        petalBaseR + (petalTipR - petalBaseR) * 0.78,
        midAngle + petalSpan * 0.45,
      );
      final Offset rightCtrl2 = polar(
        petalBaseR + (petalTipR - petalBaseR) * 0.38,
        midAngle + petalSpan,
      );

      final Path petal = Path()
        ..moveTo(base.dx, base.dy)
        ..cubicTo(
          leftCtrl1.dx,
          leftCtrl1.dy,
          leftCtrl2.dx,
          leftCtrl2.dy,
          tip.dx,
          tip.dy,
        )
        ..cubicTo(
          rightCtrl1.dx,
          rightCtrl1.dy,
          rightCtrl2.dx,
          rightCtrl2.dy,
          base.dx,
          base.dy,
        )
        ..close();

      final Color petalTint = i.isEven
          ? Color.lerp(highlightColor, leafColor, 0.22)!
          : Color.lerp(highlightColor, accentColor, 0.28)!;
      canvas
        ..drawPath(
          petal,
          Paint()
            ..shader = RadialGradient(
              colors: <Color>[
                petalTint.withValues(alpha: isDark ? 0.42 : 0.78),
                petalTint.withValues(alpha: isDark ? 0.16 : 0.38),
              ],
            ).createShader(Rect.fromCircle(center: center, radius: petalTipR))
            ..style = PaintingStyle.fill,
        )
        ..drawPath(petal, petalStroke)
        ..drawLine(
          polar(petalBaseR + dim * 0.015, midAngle),
          polar(petalTipR - dim * 0.02, midAngle),
          Paint()
            ..color = lineColor.withValues(alpha: lineColor.a * 0.62)
            ..strokeWidth = (dim * 0.0028).clamp(0.5, 0.8),
        );

      // Interstitial bud pearl aligned with the dividing spoke.
      final double spokeAngle = -math.pi * 0.5 + i * sector;
      canvas.drawCircle(
        polar((mosaicInnerR + mosaicOuterR) * 0.5, spokeAngle),
        (dim * 0.0095).clamp(1.1, 2.5),
        Paint()
          ..color = highlightColor.withValues(alpha: 0.86)
          ..style = PaintingStyle.fill,
      );
    }

    // 4. Delicate concentric double arch filigree ring around the perimeter.
    final Paint archPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (dim * 0.004).clamp(0.75, 1.0);
    final Paint innerArchPaint = Paint()
      ..color = lineColor.withValues(alpha: lineColor.a * 0.58)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (dim * 0.003).clamp(0.55, 0.85);

    for (int i = 0; i < petals; i++) {
      final double a0 = -math.pi * 0.5 + i * sector;
      final double a1 = a0 + sector;
      final double aMid = (a0 + a1) * 0.5;
      final Offset p0 = Offset(
        center.dx + mosaicOuterR * math.cos(a0),
        center.dy + mosaicOuterR * math.sin(a0),
      );
      final Offset p1 = Offset(
        center.dx + mosaicOuterR * math.cos(a1),
        center.dy + mosaicOuterR * math.sin(a1),
      );
      final Offset ctrl = Offset(
        center.dx + (archOuterR + dim * 0.014) * math.cos(aMid),
        center.dy + (archOuterR + dim * 0.014) * math.sin(aMid),
      );
      final Path scallop = Path()
        ..moveTo(p0.dx, p0.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, p1.dx, p1.dy);
      canvas.drawPath(scallop, archPaint);

      final Offset ip0 = Offset(
        center.dx + (mosaicOuterR - dim * 0.008) * math.cos(a0),
        center.dy + (mosaicOuterR - dim * 0.008) * math.sin(a0),
      );
      final Offset ip1 = Offset(
        center.dx + (mosaicOuterR - dim * 0.008) * math.cos(a1),
        center.dy + (mosaicOuterR - dim * 0.008) * math.sin(a1),
      );
      final Offset ictrl = Offset(
        center.dx + archOuterR * math.cos(aMid),
        center.dy + archOuterR * math.sin(aMid),
      );
      canvas.drawPath(
        Path()
          ..moveTo(ip0.dx, ip0.dy)
          ..quadraticBezierTo(ictrl.dx, ictrl.dy, ip1.dx, ip1.dy),
        innerArchPaint,
      );
    }

    // 5. Outer beaded pearl ring enclosed by delicate hairlines.
    canvas
      ..drawCircle(
        center,
        outerR,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = (dim * 0.0046).clamp(0.85, 1.1),
      )
      ..drawCircle(
        center,
        archOuterR + dim * 0.004,
        Paint()
          ..color = lineColor.withValues(alpha: lineColor.a * 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (dim * 0.0034).clamp(0.6, 0.85),
      );

    final int pearlCount = petals * 3;
    final double pearlStep = (2.0 * math.pi) / pearlCount;
    for (int i = 0; i < pearlCount; i++) {
      final double a = -math.pi * 0.5 + i * pearlStep;
      final bool major = i % 3 == 0;
      final double r = major
          ? (dim * 0.011).clamp(1.4, 3.0)
          : (dim * 0.0072).clamp(0.9, 1.9);
      final Offset pos = Offset(
        center.dx + pearlRingR * math.cos(a),
        center.dy + pearlRingR * math.sin(a),
      );
      canvas
        ..drawCircle(
          pos,
          r,
          Paint()
            ..color = major
                ? pearlColor.withValues(alpha: 0.90)
                : highlightColor.withValues(alpha: 0.84)
            ..style = PaintingStyle.fill,
        )
        ..drawCircle(
          pos,
          r,
          Paint()
            ..color = lineColor.withValues(alpha: lineColor.a * 0.72)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5,
        );
    }

    // 6. Inner hairline bezel ring & central medallion ground.
    canvas
      ..drawCircle(
        center,
        innerBezelR,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.25, -0.25),
            colors: <Color>[
              Color.lerp(surfaceColor, highlightColor, isDark ? 0.10 : 0.42)!,
              surfaceColor,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: innerBezelR))
          ..style = PaintingStyle.fill,
      )
      ..drawCircle(
        center,
        mosaicInnerR,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = (dim * 0.005).clamp(0.85, 1.1),
      )
      ..drawCircle(
        center,
        innerBezelR,
        Paint()
          ..color = lineColor.withValues(alpha: lineColor.a * 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (dim * 0.0036).clamp(0.65, 0.9),
      );
  }

  @override
  bool shouldRepaint(covariant _MuchaHaloPainter oldDelegate) {
    return oldDelegate.petals != petals ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.pearlColor != pearlColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.leafColor != leafColor ||
        oldDelegate.surfaceColor != surfaceColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.isDark != isDark;
  }
}
