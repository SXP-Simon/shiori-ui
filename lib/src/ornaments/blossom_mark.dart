import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// A StyleKit-inspired layered 5- or 6-petal Art Nouveau blossom emblem with a
/// beaded gilded ring, pearlescent inner corolla, and golden stamen core.
class ShioriBlossomMark extends StatefulWidget {
  /// Creates a layered botanical blossom mark.
  const ShioriBlossomMark({
    super.key,
    this.size = 36.0,
    this.petals = 5,
    this.color,
    this.centerColor,
    this.ringColor,
    this.bloomOnHover = true,
    this.semanticLabel,
  });

  /// Square rendered dimension in logical pixels.
  final double size;

  /// Number of outer petals (typically `5` or `6`).
  final int petals;

  /// Primary outer petal tint; defaults to theme wisteria.
  final Color? color;

  /// Central stamen core tint; defaults to theme gold.
  final Color? centerColor;

  /// Outer gilded halo ring tint; defaults to theme gold.
  final Color? ringColor;

  /// When `true`, smoothly expands and rotates gently on pointer hover.
  final bool bloomOnHover;

  /// Optional screen-reader label; excluded from semantics when `null`.
  final String? semanticLabel;

  @override
  State<ShioriBlossomMark> createState() => _ShioriBlossomMarkState();
}

class _ShioriBlossomMarkState extends State<ShioriBlossomMark> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (!widget.bloomOnHover || _hovered == value) return;
    setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = ShioriTheme.of(context).colorScheme;
    final Color effectiveColor = widget.color ?? colors.primary;
    final Color effectiveRing =
        widget.ringColor ?? colors.borderGold;
    final Duration duration = ShioriMotion.resolveDuration(
      context,
      ShioriMotion.bloomDuration,
    );

    final Widget mark = SizedBox.square(
      dimension: widget.size,
      child: AnimatedScale(
        scale: _hovered ? 1.07 : 1.0,
        duration: duration,
        curve: ShioriMotion.petalSpringCurve,
        child: AnimatedRotation(
          turns: _hovered ? 0.04 : 0.0,
          duration: duration,
          curve: ShioriMotion.bloomCurve,
          child: CustomPaint(
            painter: _BlossomMarkPainter(
              petals: widget.petals.clamp(3, 12),
              color: effectiveColor,
              ringColor: effectiveRing,
              hovered: _hovered,
            ),
          ),
        ),
      ),
    );

    final Widget interactive = widget.bloomOnHover
        ? MouseRegion(
            onEnter: (_) => _setHovered(true),
            onExit: (_) => _setHovered(false),
            child: mark,
          )
        : mark;

    return Semantics(
      label: widget.semanticLabel,
      image: widget.semanticLabel != null,
      excludeSemantics: widget.semanticLabel == null,
      child: interactive,
    );
  }
}

class _BlossomMarkPainter extends CustomPainter {
  const _BlossomMarkPainter({
    required this.petals,
    required this.color,
    required this.ringColor,
    required this.hovered,
  });

  final int petals;
  final Color color;
  final Color ringColor;
  final bool hovered;

  @override
  void paint(Canvas canvas, Size size) {
    final double dim = math.min(size.width, size.height);
    if (dim <= 2.0) return;

    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    final double ringR = dim * 0.455;
    final double outerPetalR = dim * 0.39;
    final double innerPetalR = dim * 0.255;
    final double sector = (2.0 * math.pi) / petals;

    // Quiet hairline outer ring.
    canvas.drawCircle(
      center,
      ringR,
      Paint()
        ..color = hovered ? color.withValues(alpha: 0.36) : ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75,
    );

    // Outer translucent single-tone layered geometric-organic petals.
    final Path outerPath = buildBlossomPath(
      center: center,
      outerRadius: outerPetalR,
      petals: petals,
      innerRadiusRatio: 0.28,
      petalWidthRatio: 0.64,
      rotation: -math.pi * 0.5,
    );
    canvas
      ..drawPath(
        outerPath,
        Paint()
          ..color = color.withValues(alpha: hovered ? 0.22 : 0.18)
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        outerPath,
        Paint()
          ..color = color.withValues(alpha: hovered ? 0.62 : 0.48)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..strokeJoin = StrokeJoin.round,
      );

    // Rotated inner corolla layer in the same calm single tone.
    final Path innerPath = buildBlossomPath(
      center: center,
      outerRadius: innerPetalR,
      petals: petals,
      innerRadiusRatio: 0.34,
      petalWidthRatio: 0.54,
      rotation: -math.pi * 0.5 + sector * 0.5,
    );
    canvas
      ..drawPath(
        innerPath,
        Paint()
          ..color = color.withValues(alpha: hovered ? 0.32 : 0.26)
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        innerPath,
        Paint()
          ..color = color.withValues(alpha: hovered ? 0.58 : 0.42)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7,
      );

    // Quiet single-tone center ring (no loud yellow center).
    final double coreR = dim * 0.082;
    canvas
      ..drawCircle(
        center,
        coreR,
        Paint()
          ..color = color.withValues(alpha: 0.30)
          ..style = PaintingStyle.fill,
      )
      ..drawCircle(
        center,
        coreR,
        Paint()
          ..color = color.withValues(alpha: 0.62)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.75,
      );
  }

  @override
  bool shouldRepaint(covariant _BlossomMarkPainter oldDelegate) {
    return oldDelegate.petals != petals ||
        oldDelegate.color != color ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.hovered != hovered;
  }
}

/// A restrained double-oval cameo seal hairline framing a [ShioriGlyph] or
/// arbitrary [child] widget.
class ShioriIconSeal extends StatelessWidget {
  /// Creates an oval cameo seal medallion.
  const ShioriIconSeal({
    super.key,
    this.size = 38.0,
    this.glyph,
    this.child,
    this.iconColor,
    this.fillColor,
    this.stemColor,
    this.gilded = false,
    this.semanticLabel,
  });

  /// Outer square bounding size in logical pixels.
  final double size;

  /// Optional botanical glyph centered inside the oval seal.
  final ShioriGlyph? glyph;

  /// Optional custom foreground widget replacing [glyph].
  final Widget? child;

  /// Override foreground tint for [glyph].
  final Color? iconColor;

  /// Override interior wash for the oval medallion.
  final Color? fillColor;

  /// Override color for the outer hairline rim.
  final Color? stemColor;

  /// When `true`, renders the medallion with an accented double-oval hairline.
  final bool gilded;

  /// Optional accessibility label for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = ShioriTheme.of(context).colorScheme;
    final Color effectiveFill =
        fillColor ??
        (gilded
            ? Color.lerp(
                colors.surface,
                colors.primaryContainer,
                colors.isDark ? 0.38 : 0.42,
              )!
            : colors.surfaceElevated);
    final Color effectiveIcon =
        iconColor ??
        (gilded
            ? shioriEnsureContrast(
                colors.primary,
                effectiveFill,
                minContrast: 4.5,
                preferLighter: colors.isDark,
              )
            : colors.ink);
    final Color effectiveOuterRim =
        stemColor ?? (gilded ? colors.borderGoldHover : colors.borderGold);

    final Widget inner =
        child ??
        (glyph != null
            ? ShioriGlyphIcon(
                glyph!,
                size: size * 0.44,
                color: effectiveIcon,
                accentColor: effectiveIcon.withValues(alpha: 0.72),
                stamenColor: effectiveIcon,
              )
            : const SizedBox.shrink());

    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null && child == null,
      excludeSemantics: semanticLabel == null && child == null,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Positioned.fill(
              child: CustomPaint(
                painter: _IconSealPainter(
                  fillColor: effectiveFill,
                  outerRimColor: effectiveOuterRim,
                  innerRimColor: effectiveOuterRim.withValues(
                    alpha: (effectiveOuterRim.a * 0.55).clamp(0.0, 1.0),
                  ),
                ),
              ),
            ),
            inner,
          ],
        ),
      ),
    );
  }
}

class _IconSealPainter extends CustomPainter {
  const _IconSealPainter({
    required this.fillColor,
    required this.outerRimColor,
    required this.innerRimColor,
  });

  final Color fillColor;
  final Color outerRimColor;
  final Color innerRimColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double dim = math.min(size.width, size.height);
    if (dim <= 4.0) return;

    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    final Rect oval = Rect.fromCenter(
      center: center,
      width: dim * 0.76,
      height: dim * 0.88,
    );

    canvas
      ..drawOval(
        oval,
        Paint()
          ..color = fillColor
          ..style = PaintingStyle.fill,
      )
      ..drawOval(
        oval,
        Paint()
          ..color = outerRimColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.85,
      )
      ..drawOval(
        oval.deflate(math.max(2.5, dim * 0.08)),
        Paint()
          ..color = innerRimColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.65,
      );
  }

  @override
  bool shouldRepaint(covariant _IconSealPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.outerRimColor != outerRimColor ||
        oldDelegate.innerRimColor != innerRimColor;
  }
}
