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
    final Color effectiveOuterArc =
        widget.goldColor ?? colors.borderGoldHover;
    final Color effectiveInnerArc =
        widget.goldColor?.withValues(alpha: 0.48) ?? colors.borderGold;
    final Color effectiveSpotlight = widget.accentColor ?? colors.primary;
    final Color effectiveSurface = widget.surfaceColor ?? const Color(0x00000000);
    final int safePetals = widget.petals.clamp(6, 24);

    final Widget haloArtwork = ExcludeSemantics(
      child: RotationTransition(
        turns: _rotationController,
        child: CustomPaint(
          painter: _MuchaHaloPainter(
            petals: safePetals,
            outerArcColor: effectiveOuterArc,
            innerArcColor: effectiveInnerArc,
            spotlightColor: effectiveSpotlight,
            surfaceColor: effectiveSurface,
            isDark: colors.isDark,
          ),
        ),
      ),
    );

    final double innerSize = widget.size * 0.56;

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
    required this.outerArcColor,
    required this.innerArcColor,
    required this.spotlightColor,
    required this.surfaceColor,
    required this.isDark,
  });

  final int petals;
  final Color outerArcColor;
  final Color innerArcColor;
  final Color spotlightColor;
  final Color surfaceColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final double dim = math.min(size.width, size.height);
    if (dim <= 8.0) return;

    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    final double outerR = dim * 0.46;
    final double innerR = dim * 0.36;

    // 1. Soft radial primary center spotlight.
    canvas.drawCircle(
      center,
      outerR * 1.04,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            spotlightColor.withValues(alpha: isDark ? 0.11 : 0.06),
            spotlightColor.withValues(alpha: isDark ? 0.04 : 0.02),
            spotlightColor.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.58, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: outerR * 1.04)),
    );

    if (surfaceColor.a > 0.001) {
      canvas.drawCircle(
        center,
        innerR * 0.86,
        Paint()
          ..color = surfaceColor
          ..style = PaintingStyle.fill,
      );
    }

    // 2. Two whisper-thin (0.8px) broken concentric crescent arcs.
    final Paint outerPaint = Paint()
      ..color = outerArcColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;

    final Paint innerPaint = Paint()
      ..color = innerArcColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;

    final Rect outerRect = Rect.fromCircle(center: center, radius: outerR);
    final Rect innerRect = Rect.fromCircle(center: center, radius: innerR);

    // Outer broken crescent arcs leaving calm breathing gaps at the cardinals.
    canvas
      ..drawArc(outerRect, -math.pi * 0.44, math.pi * 0.38, false, outerPaint)
      ..drawArc(outerRect, math.pi * 0.06, math.pi * 0.38, false, outerPaint)
      ..drawArc(outerRect, math.pi * 0.56, math.pi * 0.38, false, outerPaint)
      ..drawArc(outerRect, math.pi * 1.06, math.pi * 0.38, false, outerPaint);

    // Inner offset broken crescent arcs for quiet astrolabe balance.
    canvas
      ..drawArc(innerRect, -math.pi * 0.72, math.pi * 0.62, false, innerPaint)
      ..drawArc(innerRect, math.pi * 0.28, math.pi * 0.62, false, innerPaint);

    // 3. Four tiny 2px cardinal diamond points.
    final Paint diamondPaint = Paint()
      ..color = outerArcColor.withValues(alpha: (outerArcColor.a * 1.15).clamp(0.0, 0.9))
      ..style = PaintingStyle.fill;
    const double half = 2.0;
    for (int i = 0; i < 4; i++) {
      final double angle = -math.pi * 0.5 + i * (math.pi * 0.5);
      final Offset p = Offset(
        center.dx + outerR * math.cos(angle),
        center.dy + outerR * math.sin(angle),
      );
      final Path diamond = Path()
        ..moveTo(p.dx, p.dy - half)
        ..lineTo(p.dx + half, p.dy)
        ..lineTo(p.dx, p.dy + half)
        ..lineTo(p.dx - half, p.dy)
        ..close();
      canvas.drawPath(diamond, diamondPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MuchaHaloPainter oldDelegate) {
    return oldDelegate.petals != petals ||
        oldDelegate.outerArcColor != outerArcColor ||
        oldDelegate.innerArcColor != innerArcColor ||
        oldDelegate.spotlightColor != spotlightColor ||
        oldDelegate.surfaceColor != surfaceColor ||
        oldDelegate.isDark != isDark;
  }
}
