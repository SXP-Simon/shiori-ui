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
    final Color effectiveColor = widget.color ?? colors.wisteria;
    final Color effectiveCenter = widget.centerColor ?? colors.gold;
    final Color effectiveRing = widget.ringColor ?? colors.gold;
    final Duration duration = ShioriMotion.resolveDuration(
      context,
      ShioriMotion.bloomDuration,
    );

    final Widget mark = SizedBox.square(
      dimension: widget.size,
      child: AnimatedScale(
        scale: _hovered ? 1.09 : 1.0,
        duration: duration,
        curve: ShioriMotion.petalSpringCurve,
        child: AnimatedRotation(
          turns: _hovered ? 0.05 : 0.0,
          duration: duration,
          curve: ShioriMotion.bloomCurve,
          child: CustomPaint(
            painter: _BlossomMarkPainter(
              petals: widget.petals.clamp(3, 12),
              color: effectiveColor,
              centerColor: effectiveCenter,
              ringColor: effectiveRing,
              highlightColor: colors.isDark
                  ? colors.ink
                  : ShioriGardenTokens.softIvory,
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
    required this.centerColor,
    required this.ringColor,
    required this.highlightColor,
    required this.hovered,
  });

  final int petals;
  final Color color;
  final Color centerColor;
  final Color ringColor;
  final Color highlightColor;
  final bool hovered;

  @override
  void paint(Canvas canvas, Size size) {
    final double dim = math.min(size.width, size.height);
    if (dim <= 2.0) return;

    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    final double ringR = dim * 0.455;
    final double outerPetalR = dim * 0.39;
    final double innerPetalR = dim * 0.255;

    // Luminous backdrop aura when hovered.
    if (hovered) {
      canvas.drawCircle(
        center,
        ringR * 1.06,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              ringColor.withValues(alpha: 0.26),
              ringColor.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: ringR * 1.06)),
      );
    }

    // Outer gilded hairline ring + tiny interstitial dewdrop beads.
    canvas.drawCircle(
      center,
      ringR,
      Paint()
        ..color = ringColor.withValues(alpha: hovered ? 0.85 : 0.52)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (dim * 0.028).clamp(0.75, 1.5),
    );

    final double sector = (2.0 * math.pi) / petals;
    final double beadR = (dim * 0.026).clamp(0.8, 1.6);
    for (int i = 0; i < petals; i++) {
      final double a = -math.pi * 0.5 + (i + 0.5) * sector;
      final Offset bead = Offset(
        center.dx + ringR * math.cos(a),
        center.dy + ringR * math.sin(a),
      );
      canvas.drawCircle(
        bead,
        beadR,
        Paint()
          ..color = ringColor.withValues(alpha: hovered ? 0.96 : 0.72)
          ..style = PaintingStyle.fill,
      );
    }

    // Back petal layer (fuller silhouette with subtle watercolor wash).
    final Path outerPath = buildBlossomPath(
      center: center,
      outerRadius: outerPetalR,
      petals: petals,
      innerRadiusRatio: 0.28,
      petalWidthRatio: 0.66,
      rotation: -math.pi * 0.5,
    );
    canvas
      ..drawPath(
        outerPath,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              highlightColor.withValues(alpha: 0.90),
              color.withValues(alpha: 0.78),
              color.withValues(alpha: 0.94),
            ],
            stops: const <double>[0.0, 0.48, 1.0],
          ).createShader(Rect.fromCircle(center: center, radius: outerPetalR))
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        outerPath,
        Paint()
          ..color = ringColor.withValues(alpha: 0.88)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (dim * 0.026).clamp(0.7, 1.4)
          ..strokeJoin = StrokeJoin.round,
      );

    // Rotated inner corolla layer.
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
          ..color = Color.lerp(color, highlightColor, 0.42)!.withValues(alpha: 0.88)
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        innerPath,
        Paint()
          ..color = ringColor.withValues(alpha: 0.68)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (dim * 0.018).clamp(0.5, 1.0),
      );

    // Central gilded stamen disc + delicate pollen ring.
    final double coreR = dim * 0.115;
    canvas
      ..drawCircle(
        center,
        coreR,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.28, -0.28),
            colors: <Color>[
              Color.lerp(centerColor, highlightColor, 0.45)!,
              centerColor,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: coreR))
          ..style = PaintingStyle.fill,
      )
      ..drawCircle(
        center,
        coreR,
        Paint()
          ..color = highlightColor.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (dim * 0.015).clamp(0.45, 0.9),
      );

    final double pollenRingR = coreR * 1.42;
    for (int i = 0; i < petals * 2; i++) {
      final double a = (i * math.pi) / petals;
      canvas.drawCircle(
        Offset(
          center.dx + pollenRingR * math.cos(a),
          center.dy + pollenRingR * math.sin(a),
        ),
        (dim * 0.014).clamp(0.45, 0.9),
        Paint()
          ..color = centerColor.withValues(alpha: 0.85)
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BlossomMarkPainter oldDelegate) {
    return oldDelegate.petals != petals ||
        oldDelegate.color != color ||
        oldDelegate.centerColor != centerColor ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.hovered != hovered;
  }
}

/// A Panache-inspired twin-leaf and curved-stem oval botanical medallion
/// enclosing a [ShioriGlyph] or arbitrary [child] widget.
class ShioriIconSeal extends StatelessWidget {
  /// Creates an oval botanical seal medallion.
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

  /// Override color for the hugging stems and flanking twin leaves.
  final Color? stemColor;

  /// When `true`, renders the medallion with a gilded double-ring bezel and
  /// luminous gold-washed leaves.
  final bool gilded;

  /// Optional accessibility label for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = ShioriTheme.of(context).colorScheme;
    final Color effectiveStem = stemColor ?? (gilded ? colors.gold : colors.leaf);
    final Color effectiveGold = colors.gold;
    final Color effectiveFill =
        fillColor ??
        (gilded
            ? Color.lerp(colors.goldContainer, colors.surfaceElevated, 0.35)!
            : colors.surfaceElevated);
    final Color effectiveIcon =
        iconColor ?? (gilded ? colors.gold : colors.primary);

    final Widget inner =
        child ??
        (glyph != null
            ? ShioriGlyphIcon(
                glyph!,
                size: size * 0.44,
                color: effectiveIcon,
                accentColor: effectiveIcon.withValues(alpha: 0.72),
                stamenColor: colors.gold,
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
                  stemColor: effectiveStem,
                  goldColor: effectiveGold,
                  gilded: gilded,
                  highlightColor: colors.isDark
                      ? colors.ink.withValues(alpha: 0.25)
                      : ShioriGardenTokens.softIvory.withValues(alpha: 0.85),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: size * 0.04),
              child: inner,
            ),
          ],
        ),
      ),
    );
  }
}

class _IconSealPainter extends CustomPainter {
  const _IconSealPainter({
    required this.fillColor,
    required this.stemColor,
    required this.goldColor,
    required this.gilded,
    required this.highlightColor,
  });

  final Color fillColor;
  final Color stemColor;
  final Color goldColor;
  final bool gilded;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double dim = math.min(size.width, size.height);
    if (dim <= 4.0) return;

    final Offset center = Offset(size.width * 0.5, size.height * 0.47);
    final Rect oval = Rect.fromCenter(
      center: center,
      width: dim * 0.68,
      height: dim * 0.78,
    );

    // Sweeping cradle stems hugging the left and right lower flanks.
    final Paint cradlePaint = Paint()
      ..color = stemColor.withValues(alpha: gilded ? 0.90 : 0.76)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (dim * 0.032).clamp(1.0, 1.8)
      ..strokeCap = StrokeCap.round;

    final Path leftStem = Path()
      ..moveTo(center.dx, oval.bottom + dim * 0.05)
      ..cubicTo(
        center.dx - dim * 0.28,
        oval.bottom + dim * 0.04,
        oval.left - dim * 0.14,
        center.dy + dim * 0.18,
        oval.left - dim * 0.08,
        center.dy - dim * 0.04,
      );
    final Path rightStem = Path()
      ..moveTo(center.dx, oval.bottom + dim * 0.05)
      ..cubicTo(
        center.dx + dim * 0.28,
        oval.bottom + dim * 0.04,
        oval.right + dim * 0.14,
        center.dy + dim * 0.18,
        oval.right + dim * 0.08,
        center.dy - dim * 0.04,
      );
    canvas
      ..drawPath(leftStem, cradlePaint)
      ..drawPath(rightStem, cradlePaint);

    // Twin flanking leaves embracing the oval medallion.
    final Path leftLeaf = buildNouveauLeafPath(
      base: Offset(oval.left - dim * 0.05, center.dy + dim * 0.22),
      tip: Offset(oval.left - dim * 0.14, center.dy - dim * 0.12),
      widthFactor: 0.46,
      curveOffset: 0.18,
    );
    final Path rightLeaf = buildNouveauLeafPath(
      base: Offset(oval.right + dim * 0.05, center.dy + dim * 0.22),
      tip: Offset(oval.right + dim * 0.14, center.dy - dim * 0.12),
      widthFactor: 0.46,
      curveOffset: -0.18,
    );

    final Paint leafFill = Paint()
      ..color = stemColor.withValues(alpha: gilded ? 0.36 : 0.28)
      ..style = PaintingStyle.fill;
    final Paint leafStroke = Paint()
      ..color = stemColor.withValues(alpha: gilded ? 0.90 : 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (dim * 0.022).clamp(0.7, 1.2);
    canvas
      ..drawPath(leftLeaf, leafFill)
      ..drawPath(leftLeaf, leafStroke)
      ..drawPath(rightLeaf, leafFill)
      ..drawPath(rightLeaf, leafStroke);

    // Oval medallion body with subtle convex luminous gradient.
    canvas.drawOval(
      oval,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.lerp(fillColor, highlightColor, gilded ? 0.48 : 0.32)!,
            fillColor,
          ],
        ).createShader(oval)
        ..style = PaintingStyle.fill,
    );

    // Outer bezel stroke.
    final Color rimColor = gilded ? goldColor : stemColor.withValues(alpha: 0.65);
    canvas.drawOval(
      oval,
      Paint()
        ..color = rimColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = (dim * (gilded ? 0.042 : 0.032)).clamp(1.0, 2.0),
    );

    // Inner hairline bezel ring (stronger when gilded).
    final Rect innerOval = oval.deflate(dim * 0.07);
    canvas.drawOval(
      innerOval,
      Paint()
        ..color = (gilded ? goldColor : rimColor).withValues(
          alpha: gilded ? 0.62 : 0.32,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = (dim * 0.018).clamp(0.55, 1.0),
    );

    // Delicate top apex and bottom knot dewdrop beads.
    final double pearlR = (dim * 0.036).clamp(1.2, 2.1);
    canvas
      ..drawCircle(
        Offset(center.dx, oval.top),
        pearlR,
        Paint()..color = gilded ? goldColor : stemColor,
      )
      ..drawCircle(
        Offset(center.dx, oval.bottom + dim * 0.045),
        pearlR * 0.9,
        Paint()..color = goldColor.withValues(alpha: 0.92),
      );
  }

  @override
  bool shouldRepaint(covariant _IconSealPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.stemColor != stemColor ||
        oldDelegate.goldColor != goldColor ||
        oldDelegate.gilded != gilded ||
        oldDelegate.highlightColor != highlightColor;
  }
}
