import 'dart:math' as math;

import 'package:flutter/widgets.dart';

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
        goldColor ?? colors.ink.withValues(alpha: 0.14);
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
  });

  final ShioriCornerPosition position;
  final Color strokeColor;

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

    final Path arc = Path()
      ..moveTo(margin + span, margin)
      ..cubicTo(
        margin + span * 0.42,
        margin,
        margin,
        margin + span * 0.42,
        margin,
        margin + span,
      );

    canvas
      ..drawPath(
        arc,
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.75
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _CornerVinePainter oldDelegate) {
    return oldDelegate.position != position ||
        oldDelegate.strokeColor != strokeColor;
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
