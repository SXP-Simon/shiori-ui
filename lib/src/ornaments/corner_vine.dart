import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Identifies which corner of a frame a [ShioriCornerVine] anchors to.
enum ShioriCornerPosition {
  topLeft,
  topRight,
  bottomLeft,
  bottomRight,
}

/// A cubic-Bézier Art Nouveau corner vine tendril featuring a primary gilded
/// whiplash curve, secondary sage stem, tilted elliptical leaves, and delicate
/// dewdrop berry buds.
class ShioriCornerVine extends StatelessWidget {
  /// Creates a botanical corner vine ornament.
  const ShioriCornerVine({
    super.key,
    required this.position,
    this.size = 56.0,
    this.goldColor,
    this.leafColor,
    this.budColor,
    this.hovered = false,
  });

  /// Target corner orientation.
  final ShioriCornerPosition position;

  /// Square bounding dimension in logical pixels.
  final double size;

  /// Override for the primary gilded whiplash curve.
  final Color? goldColor;

  /// Override for the secondary stem and tilted botanical leaves.
  final Color? leafColor;

  /// Override for the dewdrop berry buds.
  final Color? budColor;

  /// When `true`, gently blooms the vine outward by `3°` over `700ms`.
  final bool hovered;

  Alignment get _anchorAlignment => switch (position) {
    ShioriCornerPosition.topLeft => Alignment.topLeft,
    ShioriCornerPosition.topRight => Alignment.topRight,
    ShioriCornerPosition.bottomLeft => Alignment.bottomLeft,
    ShioriCornerPosition.bottomRight => Alignment.bottomRight,
  };

  double get _hoverTurns {
    if (!hovered) return 0.0;
    const double baseTurns = ShioriMotion.vineHoverAngle / (2.0 * math.pi);
    return switch (position) {
      ShioriCornerPosition.topLeft => -baseTurns,
      ShioriCornerPosition.topRight => baseTurns,
      ShioriCornerPosition.bottomLeft => baseTurns,
      ShioriCornerPosition.bottomRight => -baseTurns,
    };
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = ShioriTheme.of(context).colorScheme;
    final Color effectiveStroke =
        goldColor ?? colors.primary.withValues(alpha: 0.34);
    final Color effectivePearl = goldColor ?? colors.gold;
    final Color effectiveLeaf = leafColor ?? colors.leaf;
    final Color effectiveBud = budColor ?? colors.wisteria;
    final Duration duration = ShioriMotion.resolveDuration(
      context,
      ShioriMotion.bloomDuration,
    );

    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedRotation(
          turns: _hoverTurns,
          duration: duration,
          curve: ShioriMotion.bloomCurve,
          alignment: _anchorAlignment,
          child: SizedBox.square(
            dimension: size,
            child: CustomPaint(
              painter: _CornerVinePainter(
                position: position,
                strokeColor: effectiveStroke,
                pearlColor: effectivePearl,
                leafColor: effectiveLeaf,
                budColor: effectiveBud,
                highlightColor: colors.isDark
                    ? colors.ink.withValues(alpha: 0.72)
                    : ShioriGardenTokens.pureWhite.withValues(alpha: 0.88),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerVinePainter extends CustomPainter {
  const _CornerVinePainter({
    required this.position,
    required this.strokeColor,
    required this.pearlColor,
    required this.leafColor,
    required this.budColor,
    required this.highlightColor,
  });

  final ShioriCornerPosition position;
  final Color strokeColor;
  final Color pearlColor;
  final Color leafColor;
  final Color budColor;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double dim = math.min(size.width, size.height);
    if (dim <= 4.0) return;

    canvas.save();
    switch (position) {
      case ShioriCornerPosition.topLeft:
        break;
      case ShioriCornerPosition.topRight:
        canvas
          ..translate(size.width, 0.0)
          ..scale(-1.0, 1.0);
      case ShioriCornerPosition.bottomLeft:
        canvas
          ..translate(0.0, size.height)
          ..scale(1.0, -1.0);
      case ShioriCornerPosition.bottomRight:
        canvas
          ..translate(size.width, size.height)
          ..scale(-1.0, -1.0);
    }

    final double margin = (dim * 0.07).clamp(2.0, 6.0);
    final double span = dim - margin * 2.0;

    Offset pt(double u, double v) =>
        Offset(margin + u * span, margin + v * span);

    // Secondary botanical stem nestled inside the primary sweep.
    final Path secondaryStem = buildSecondaryCornerStemPath(
      size: dim,
      margin: margin,
    );
    final Paint stemPaint = Paint()
      ..color = leafColor.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (dim * 0.017).clamp(0.75, 0.95)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(secondaryStem, stemPaint);

    // Tilted elliptical Art Nouveau leaves sprouting along the stem.
    final Paint leafFill = Paint()
      ..color = leafColor.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;
    final Paint leafStroke = Paint()
      ..color = leafColor.withValues(alpha: 0.46)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (dim * 0.013).clamp(0.65, 0.85)
      ..strokeCap = StrokeCap.round;

    final List<(Offset, Offset, double, double)> leaves =
        <(Offset, Offset, double, double)>[
          (pt(0.56, 0.13), pt(0.72, 0.25), 0.46, 0.14),
          (pt(0.37, 0.18), pt(0.52, 0.33), 0.44, -0.10),
          (pt(0.16, 0.42), pt(0.31, 0.56), 0.42, 0.16),
          (pt(0.13, 0.62), pt(0.24, 0.78), 0.44, -0.14),
        ];

    for (final (Offset base, Offset tip, double widthFactor, double bend)
        in leaves) {
      final Path leafPath = buildNouveauLeafPath(
        base: base,
        tip: tip,
        widthFactor: widthFactor,
        curveOffset: bend,
      );
      canvas
        ..drawPath(leafPath, leafFill)
        ..drawPath(leafPath, leafStroke);

      // Delicate central mid-vein.
      final Offset mid = Offset(
        (base.dx + tip.dx) * 0.5 + (tip.dy - base.dy) * bend * 0.25,
        (base.dy + tip.dy) * 0.5 - (tip.dx - base.dx) * bend * 0.25,
      );
      final Path vein = Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, tip.dx, tip.dy);
      canvas.drawPath(
        vein,
        leafStroke
          ..strokeWidth = (dim * 0.008).clamp(0.4, 0.6)
          ..color = leafColor.withValues(alpha: 0.30),
      );
      leafStroke
        ..strokeWidth = (dim * 0.013).clamp(0.65, 0.85)
        ..color = leafColor.withValues(alpha: 0.46);
    }

    // Primary sleek whiplash curve.
    final Path vinePath = buildCornerVinePath(size: dim, margin: margin);
    final Paint vineGlow = Paint()
      ..color = strokeColor.withValues(alpha: strokeColor.a * 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (dim * 0.04).clamp(1.8, 2.6)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint vinePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (dim * 0.020).clamp(0.85, 1.1)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(vinePath, vineGlow)
      ..drawPath(vinePath, vinePaint);

    // Dewdrop berry buds tucked at shoulder curls and tiny gold pearl terminals.
    final double baseBudR = (dim * 0.036).clamp(1.4, 2.5);
    final List<(Offset, double, Color)> buds = <(Offset, double, Color)>[
      (pt(0.15, 0.32), baseBudR * 1.08, budColor.withValues(alpha: 0.86)),
      (pt(0.26, 0.48), baseBudR * 0.84, budColor.withValues(alpha: 0.76)),
      (pt(0.12, 0.12), baseBudR * 0.80, pearlColor),
      (pt(0.76, 0.14), baseBudR * 0.56, pearlColor.withValues(alpha: 0.82)),
      (pt(0.15, 0.78), baseBudR * 0.56, pearlColor.withValues(alpha: 0.82)),
    ];

    for (final (Offset center, double r, Color color) in buds) {
      canvas
        ..drawCircle(
          center,
          r,
          Paint()
            ..color = color
            ..style = PaintingStyle.fill,
        )
        ..drawCircle(
          center,
          r,
          Paint()
            ..color = strokeColor.withValues(alpha: strokeColor.a * 0.65)
            ..style = PaintingStyle.stroke
            ..strokeWidth = (dim * 0.010).clamp(0.45, 0.65),
        )
        ..drawCircle(
          center + Offset(-r * 0.28, -r * 0.28),
          r * 0.30,
          Paint()
            ..color = highlightColor
            ..style = PaintingStyle.fill,
        );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CornerVinePainter oldDelegate) {
    return oldDelegate.position != position ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.pearlColor != pearlColor ||
        oldDelegate.leafColor != leafColor ||
        oldDelegate.budColor != budColor ||
        oldDelegate.highlightColor != highlightColor;
  }
}

/// Wraps [child] with four-corner [ShioriCornerVine] overlays positioned via
/// [IgnorePointer], automatically honoring [ShioriOrnamentDensity].
class ShioriCornerVineFrame extends StatelessWidget {
  /// Creates a four-corner botanical vine frame around [child].
  const ShioriCornerVineFrame({
    super.key,
    required this.child,
    this.size = 56.0,
    this.inset = 6.0,
    this.goldColor,
    this.leafColor,
    this.budColor,
    this.hovered = false,
  });

  /// Content framed by the four corner vines.
  final Widget child;

  /// Base square size of each corner vine.
  final double size;

  /// Distance from the frame edges to each vine anchor.
  final double inset;

  /// Optional override for the gilded whiplash strokes.
  final Color? goldColor;

  /// Optional override for the sage stems and leaves.
  final Color? leafColor;

  /// Optional override for the berry bud accents.
  final Color? budColor;

  /// When `true`, smoothly blooms all four corner vines outward.
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriOrnamentDensity density = theme.ornamentDensity;
    if (density == ShioriOrnamentDensity.subtle) {
      return child;
    }

    final bool opulent = density == ShioriOrnamentDensity.opulent;
    final double effectiveSize = opulent ? size * 1.12 : size;
    final double effectiveOpacity = opulent ? 0.92 : 0.72;

    final Widget overlay = IgnorePointer(
      child: Opacity(
        opacity: effectiveOpacity,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Positioned(
              top: inset,
              left: inset,
              child: ShioriCornerVine(
                position: ShioriCornerPosition.topLeft,
                size: effectiveSize,
                goldColor: goldColor,
                leafColor: leafColor,
                budColor: budColor,
                hovered: hovered,
              ),
            ),
            Positioned(
              top: inset,
              right: inset,
              child: ShioriCornerVine(
                position: ShioriCornerPosition.topRight,
                size: effectiveSize,
                goldColor: goldColor,
                leafColor: leafColor,
                budColor: budColor,
                hovered: hovered,
              ),
            ),
            Positioned(
              bottom: inset,
              left: inset,
              child: ShioriCornerVine(
                position: ShioriCornerPosition.bottomLeft,
                size: effectiveSize,
                goldColor: goldColor,
                leafColor: leafColor,
                budColor: budColor,
                hovered: hovered,
              ),
            ),
            Positioned(
              bottom: inset,
              right: inset,
              child: ShioriCornerVine(
                position: ShioriCornerPosition.bottomRight,
                size: effectiveSize,
                goldColor: goldColor,
                leafColor: leafColor,
                budColor: budColor,
                hovered: hovered,
              ),
            ),
          ],
        ),
      ),
    );

    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        child,
        Positioned.fill(child: overlay),
      ],
    );
  }
}
