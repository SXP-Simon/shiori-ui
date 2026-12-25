import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';
import 'corner_vine.dart';

/// A grand `48px`-radius Alphonse Mucha poster frame featuring an outer
/// [ShioriMuchaPosterBorder], inset hairline rule, top botanical crest,
/// delicate four-corner filigree, and an optional bottom ribbon cartouche title.
class ShioriMuchaFrame extends StatelessWidget {
  /// Creates an ornate Mucha poster frame around [child].
  const ShioriMuchaFrame({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor,
    this.borderColor,
    this.accentColor,
    this.leafColor,
    this.borderRadius = ShioriRadius.frame,
    this.cartoucheTitle,
    this.showCrest = true,
    this.showCornerFiligree = true,
    this.shadows,
  });

  /// Content displayed inside the poster frame.
  final Widget child;

  /// Optional interior padding around [child].
  final EdgeInsetsGeometry? padding;

  /// Optional background color; defaults to the elevated surface tier.
  final Color? backgroundColor;

  /// Optional gilding override for the border, crest, and cartouche.
  final Color? borderColor;

  /// Optional blossom petal tint override (defaults to theme wisteria).
  final Color? accentColor;

  /// Optional flanking foliage tint override (defaults to theme leaf).
  final Color? leafColor;

  /// Corner radius of the outer poster border (defaults to `48.0`).
  final double borderRadius;

  /// Optional title displayed in a ribbon cartouche along the bottom rail.
  final String? cartoucheTitle;

  /// Whether to crown the frame top with a 5-petal blossom crest and leaves.
  final bool showCrest;

  /// Whether to place delicate corner filigree vines inside the frame.
  final bool showCornerFiligree;

  /// Optional drop shadow override; defaults to [ShioriShadows.softForest].
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriOrnamentDensity density = theme.ornamentDensity;
    final Color effectiveBg = backgroundColor ?? colors.surface;
    final Color effectiveGold = borderColor ?? colors.gold;
    final Color effectiveAccent = accentColor ?? colors.wisteria;
    final Color effectiveLeaf = leafColor ?? colors.leaf;
    final String? trimmedTitle = cartoucheTitle?.trim();
    final bool hasCartouche = trimmedTitle != null && trimmedTitle.isNotEmpty;
    final bool renderCrest =
        showCrest && density != ShioriOrnamentDensity.subtle;
    final bool renderFiligree =
        showCornerFiligree && density != ShioriOrnamentDensity.subtle;

    final ShioriMuchaPosterBorder border = ShioriMuchaPosterBorder(
      borderRadius: borderRadius,
      side: BorderSide(
        color: effectiveGold.withValues(alpha: colors.isDark ? 0.62 : 0.72),
        width: 1.75,
      ),
      innerSide: BorderSide(
        color: effectiveGold.withValues(alpha: colors.isDark ? 0.30 : 0.38),
        width: 0.9,
      ),
      ruleInset: 9.0,
    );

    final EdgeInsetsGeometry effectivePadding =
        padding ??
        EdgeInsets.fromLTRB(
          ShioriSpacing.xl,
          renderCrest ? ShioriSpacing.xxl : ShioriSpacing.xl,
          ShioriSpacing.xl,
          hasCartouche ? ShioriSpacing.xxl : ShioriSpacing.xl,
        );

    final ShioriMuchaPosterBorder fillShape = border.copyWith(
      side: BorderSide.none,
      innerSide: BorderSide.none,
    );

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        DecoratedBox(
          decoration: ShapeDecoration(
            color: effectiveBg,
            shape: fillShape,
            shadows: shadows ?? ShioriShadows.softForest(colors),
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(shape: border),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: border),
              child: Stack(
                fit: StackFit.passthrough,
                children: <Widget>[
                  if (renderFiligree)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Opacity(
                          opacity:
                              density == ShioriOrnamentDensity.opulent
                                  ? 0.92
                                  : 0.56,
                          child: Stack(
                            fit: StackFit.expand,
                            children: <Widget>[
                              Positioned(
                                top: 14.0,
                                left: 14.0,
                                child: ShioriCornerVine(
                                  position: ShioriCornerPosition.topLeft,
                                  size: 42.0,
                                  goldColor: effectiveGold,
                                  leafColor: effectiveLeaf,
                                  budColor: effectiveAccent,
                                ),
                              ),
                              Positioned(
                                top: 14.0,
                                right: 14.0,
                                child: ShioriCornerVine(
                                  position: ShioriCornerPosition.topRight,
                                  size: 42.0,
                                  goldColor: effectiveGold,
                                  leafColor: effectiveLeaf,
                                  budColor: effectiveAccent,
                                ),
                              ),
                              Positioned(
                                bottom: 14.0,
                                left: 14.0,
                                child: ShioriCornerVine(
                                  position: ShioriCornerPosition.bottomLeft,
                                  size: 42.0,
                                  goldColor: effectiveGold,
                                  leafColor: effectiveLeaf,
                                  budColor: effectiveAccent,
                                ),
                              ),
                              Positioned(
                                bottom: 14.0,
                                right: 14.0,
                                child: ShioriCornerVine(
                                  position: ShioriCornerPosition.bottomRight,
                                  size: 42.0,
                                  goldColor: effectiveGold,
                                  leafColor: effectiveLeaf,
                                  budColor: effectiveAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: effectivePadding,
                    child: child,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (renderCrest)
          Positioned(
            top: -13.0,
            left: 0.0,
            right: 0.0,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Center(
                  child: SizedBox(
                    width: 112.0,
                    height: 30.0,
                    child: CustomPaint(
                      painter: _TopBotanicalCrestPainter(
                        goldColor: effectiveGold,
                        petalColor: effectiveAccent,
                        leafColor: effectiveLeaf,
                        surfaceColor: colors.surfaceElevated,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (hasCartouche)
          Positioned(
            bottom: -14.0,
            left: 24.0,
            right: 24.0,
            child: Center(
              child: _BottomCartoucheRibbon(
                title: trimmedTitle,
                goldColor: effectiveGold,
                surfaceColor: colors.surfaceElevated,
                textColor: colors.ink,
                shadows: ShioriShadows.softForest(colors),
                style: theme.typography.rubric,
              ),
            ),
          ),
      ],
    );
  }
}

class _TopBotanicalCrestPainter extends CustomPainter {
  const _TopBotanicalCrestPainter({
    required this.goldColor,
    required this.petalColor,
    required this.leafColor,
    required this.surfaceColor,
  });

  final Color goldColor;
  final Color petalColor;
  final Color leafColor;
  final Color surfaceColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.5, size.height * 0.52);

    // Sweeping gilded backing curls.
    final Paint curlPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    final Path leftCurl = Path()
      ..moveTo(center.dx - 10.0, center.dy)
      ..cubicTo(
        center.dx - 24.0,
        center.dy + 6.0,
        center.dx - 38.0,
        center.dy - 10.0,
        center.dx - 48.0,
        center.dy + 2.0,
      );
    final Path rightCurl = Path()
      ..moveTo(center.dx + 10.0, center.dy)
      ..cubicTo(
        center.dx + 24.0,
        center.dy + 6.0,
        center.dx + 38.0,
        center.dy - 10.0,
        center.dx + 48.0,
        center.dy + 2.0,
      );
    canvas
      ..drawPath(leftCurl, curlPaint)
      ..drawPath(rightCurl, curlPaint);

    // Flanking twin leaf blades.
    final Paint leafFill = Paint()
      ..color = leafColor.withValues(alpha: 0.42)
      ..style = PaintingStyle.fill;
    final Paint leafStroke = Paint()
      ..color = leafColor.withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    final List<Path> leaves = <Path>[
      buildNouveauLeafPath(
        base: center + const Offset(-9.0, 2.0),
        tip: center + const Offset(-32.0, -5.0),
        widthFactor: 0.44,
        curveOffset: 0.16,
      ),
      buildNouveauLeafPath(
        base: center + const Offset(-12.0, 4.0),
        tip: center + const Offset(-26.0, 9.0),
        widthFactor: 0.40,
        curveOffset: -0.14,
      ),
      buildNouveauLeafPath(
        base: center + const Offset(9.0, 2.0),
        tip: center + const Offset(32.0, -5.0),
        widthFactor: 0.44,
        curveOffset: -0.16,
      ),
      buildNouveauLeafPath(
        base: center + const Offset(12.0, 4.0),
        tip: center + const Offset(26.0, 9.0),
        widthFactor: 0.40,
        curveOffset: 0.14,
      ),
    ];

    for (final Path leaf in leaves) {
      canvas
        ..drawPath(leaf, leafFill)
        ..drawPath(leaf, leafStroke);
    }

    // Back disc clearing border line behind blossom.
    canvas.drawCircle(
      center,
      11.5,
      Paint()
        ..color = surfaceColor
        ..style = PaintingStyle.fill,
    );

    // Central 5-petal crest blossom.
    final Path blossom = buildBlossomPath(
      center: center,
      outerRadius: 11.2,
      petals: 5,
      innerRadiusRatio: 0.30,
      petalWidthRatio: 0.62,
      rotation: -math.pi * 0.5,
    );
    canvas
      ..drawPath(
        blossom,
        Paint()
          ..color = petalColor.withValues(alpha: 0.82)
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        blossom,
        Paint()
          ..color = goldColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.15,
      )
      ..drawCircle(
        center,
        3.2,
        Paint()..color = goldColor,
      )
      ..drawCircle(
        center,
        1.4,
        Paint()..color = surfaceColor,
      )
      ..drawCircle(
        center + const Offset(-49.0, 2.0),
        2.0,
        Paint()..color = goldColor,
      )
      ..drawCircle(
        center + const Offset(49.0, 2.0),
        2.0,
        Paint()..color = goldColor,
      );
  }

  @override
  bool shouldRepaint(covariant _TopBotanicalCrestPainter oldDelegate) {
    return oldDelegate.goldColor != goldColor ||
        oldDelegate.petalColor != petalColor ||
        oldDelegate.leafColor != leafColor ||
        oldDelegate.surfaceColor != surfaceColor;
  }
}

class _BottomCartoucheRibbon extends StatelessWidget {
  const _BottomCartoucheRibbon({
    required this.title,
    required this.goldColor,
    required this.surfaceColor,
    required this.textColor,
    required this.shadows,
    required this.style,
  });

  final String title;
  final Color goldColor;
  final Color surfaceColor;
  final Color textColor;
  final List<BoxShadow> shadows;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: ShioriRadius.pillBorder,
        border: Border.all(
          color: goldColor.withValues(alpha: 0.82),
          width: 1.25,
        ),
        boxShadow: shadows,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 6.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _CartoucheDot(color: goldColor),
            const SizedBox(width: 10.0),
            Flexible(
              child: Text(
                title.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style.copyWith(color: textColor),
              ),
            ),
            const SizedBox(width: 10.0),
            _CartoucheDot(color: goldColor),
          ],
        ),
      ),
    );
  }
}

class _CartoucheDot extends StatelessWidget {
  const _CartoucheDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
        child: const SizedBox.square(dimension: 4.5),
      ),
    );
  }
}

/// A cathedral / Alphonse Mucha rounded arch container combining
/// [ShioriArchClipper], [ShioriArchBorder], spandrel lily corner motifs,
/// soft forest elevation, and an optional bottom caption band.
class ShioriArchFrame extends StatelessWidget {
  /// Creates an arched Mucha framing container around [child].
  const ShioriArchFrame({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor,
    this.borderColor,
    this.accentColor,
    this.leafColor,
    this.archHeightRatio = 0.34,
    this.bottomRadius = 20.0,
    this.shoulderInset = 0.0,
    this.caption,
    this.shadows,
  });

  /// Content displayed inside the rounded cathedral arch.
  final Widget child;

  /// Optional interior padding around [child].
  final EdgeInsetsGeometry? padding;

  /// Optional surface background color (defaults to elevated surface).
  final Color? backgroundColor;

  /// Optional gilding color override for the arch frame and spandrels.
  final Color? borderColor;

  /// Optional lily accent tint override for the top spandrels.
  final Color? accentColor;

  /// Optional leaf tint override for the spandrel foliage.
  final Color? leafColor;

  /// Fraction of container height dedicated to the upper arch vault.
  final double archHeightRatio;

  /// Radius of the softly rounded lower corners.
  final double bottomRadius;

  /// Optional horizontal inward taper at the arch springing shoulders.
  final double shoulderInset;

  /// Optional caption rendered along a hairline-separated lower band.
  final String? caption;

  /// Optional shadow override; defaults to a soft forest elevation silhouette.
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final Color effectiveBg = backgroundColor ?? colors.surface;
    final Color effectiveGold = borderColor ?? colors.gold;
    final Color effectiveAccent = accentColor ?? colors.wisteria;
    final Color effectiveLeaf = leafColor ?? colors.leaf;
    final String? trimmedCaption = caption?.trim();
    final bool hasCaption = trimmedCaption != null && trimmedCaption.isNotEmpty;
    final bool showSpandrels =
        theme.ornamentDensity != ShioriOrnamentDensity.subtle;

    final ShioriArchBorder border = ShioriArchBorder(
      archHeightRatio: archHeightRatio,
      bottomRadius: bottomRadius,
      shoulderInset: shoulderInset,
      side: BorderSide(
        color: effectiveGold.withValues(alpha: colors.isDark ? 0.62 : 0.72),
        width: 1.5,
      ),
      innerSide: BorderSide(
        color: effectiveGold.withValues(alpha: colors.isDark ? 0.30 : 0.38),
        width: 0.85,
      ),
      showSpandrels: showSpandrels,
      showCornerBuds: showSpandrels,
    );

    final ShioriArchClipper clipper = ShioriArchClipper(
      archHeightRatio: archHeightRatio,
      bottomRadius: bottomRadius,
      shoulderInset: shoulderInset,
    );

    final Widget interior = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Flexible(
          fit: FlexFit.loose,
          child: Padding(
            padding:
                padding ??
                const EdgeInsets.fromLTRB(
                  ShioriSpacing.lg,
                  ShioriSpacing.xl,
                  ShioriSpacing.lg,
                  ShioriSpacing.lg,
                ),
            child: child,
          ),
        ),
        if (hasCaption)
          _ArchCaptionBand(
            caption: trimmedCaption,
            goldColor: effectiveGold,
            surfaceColor: colors.surfaceAlcove.withValues(
              alpha: colors.isDark ? 0.55 : 0.45,
            ),
            style: theme.typography.captionItalic.copyWith(
              color: colors.inkMuted,
            ),
          ),
      ],
    );

    final List<BoxShadow> effectiveShadows =
        shadows ?? ShioriShadows.softForest(colors);

    return CustomPaint(
      painter: _ArchShadowPainter(
        archHeightRatio: archHeightRatio,
        bottomRadius: bottomRadius,
        shoulderInset: shoulderInset,
        shadows: effectiveShadows,
        showSpandrelLilies: showSpandrels,
        goldColor: effectiveGold,
        accentColor: effectiveAccent,
        leafColor: effectiveLeaf,
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(shape: border),
        child: ClipPath(
          clipper: clipper,
          child: ColoredBox(
            color: effectiveBg,
            child: interior,
          ),
        ),
      ),
    );
  }
}

class _ArchCaptionBand extends StatelessWidget {
  const _ArchCaptionBand({
    required this.caption,
    required this.goldColor,
    required this.surfaceColor,
    required this.style,
  });

  final String caption;
  final Color goldColor;
  final Color surfaceColor;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(
          top: BorderSide(
            color: goldColor.withValues(alpha: 0.42),
            width: 0.9,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ShioriSpacing.lg,
          vertical: ShioriSpacing.sm + 4.0,
        ),
        child: Text(
          caption,
          textAlign: TextAlign.center,
          style: style,
        ),
      ),
    );
  }
}

class _ArchShadowPainter extends CustomPainter {
  const _ArchShadowPainter({
    required this.archHeightRatio,
    required this.bottomRadius,
    required this.shoulderInset,
    required this.shadows,
    required this.showSpandrelLilies,
    required this.goldColor,
    required this.accentColor,
    required this.leafColor,
  });

  final double archHeightRatio;
  final double bottomRadius;
  final double shoulderInset;
  final List<BoxShadow> shadows;
  final bool showSpandrelLilies;
  final Color goldColor;
  final Color accentColor;
  final Color leafColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final Path archPath = buildArchClipPath(
      size,
      archHeightRatio: archHeightRatio,
      bottomRadius: bottomRadius,
      shoulderInset: shoulderInset,
    );

    for (final BoxShadow shadow in shadows) {
      final Paint paint = Paint()
        ..color = shadow.color
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          shadow.blurSigma,
        );
      canvas.drawPath(archPath.shift(shadow.offset), paint);
    }

    // Delicate spandrel lily motifs peeking gracefully in the top corners.
    if (showSpandrelLilies && size.width > 90.0 && size.height > 100.0) {
      final double archH = math.min(
        size.height * archHeightRatio.clamp(0.12, 0.72),
        size.height * 0.75,
      );
      final double spandrelSize = math.min(size.width * 0.16, archH * 0.42);
      if (spandrelSize >= 14.0) {
        _paintSpandrelLily(canvas, spandrelSize, Offset.zero, 1.0);
        _paintSpandrelLily(
          canvas,
          spandrelSize,
          Offset(size.width, 0.0),
          -1.0,
        );
      }
    }
  }

  void _paintSpandrelLily(
    Canvas canvas,
    double dim,
    Offset origin,
    double scaleX,
  ) {
    canvas
      ..save()
      ..translate(origin.dx, origin.dy)
      ..scale(scaleX, 1.0);

    final Offset center = Offset(dim * 0.46, dim * 0.44);
    final Path leafA = buildNouveauLeafPath(
      base: center,
      tip: Offset(dim * 1.18, dim * 0.16),
      widthFactor: 0.36,
      curveOffset: 0.14,
    );
    final Path leafB = buildNouveauLeafPath(
      base: center,
      tip: Offset(dim * 0.18, dim * 1.18),
      widthFactor: 0.36,
      curveOffset: -0.14,
    );
    final Paint leafFill = Paint()
      ..color = leafColor.withValues(alpha: 0.24)
      ..style = PaintingStyle.fill;
    final Paint leafStroke = Paint()
      ..color = leafColor.withValues(alpha: 0.52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75;

    final Path lily = buildBlossomPath(
      center: center,
      outerRadius: dim * 0.34,
      petals: 5,
      innerRadiusRatio: 0.32,
      petalWidthRatio: 0.58,
      rotation: -math.pi * 0.25,
    );

    canvas
      ..drawPath(leafA, leafFill)
      ..drawPath(leafA, leafStroke)
      ..drawPath(leafB, leafFill)
      ..drawPath(leafB, leafStroke)
      ..drawPath(
        lily,
        Paint()
          ..color = accentColor.withValues(alpha: 0.26)
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        lily,
        Paint()
          ..color = goldColor.withValues(alpha: 0.58)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.85,
      )
      ..drawCircle(
        center,
        math.max(1.4, dim * 0.08),
        Paint()..color = goldColor.withValues(alpha: 0.82),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _ArchShadowPainter oldDelegate) {
    if (oldDelegate.archHeightRatio != archHeightRatio ||
        oldDelegate.bottomRadius != bottomRadius ||
        oldDelegate.shoulderInset != shoulderInset ||
        oldDelegate.showSpandrelLilies != showSpandrelLilies ||
        oldDelegate.goldColor != goldColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.leafColor != leafColor ||
        oldDelegate.shadows.length != shadows.length) {
      return true;
    }
    for (int i = 0; i < shadows.length; i++) {
      if (oldDelegate.shadows[i] != shadows[i]) return true;
    }
    return false;
  }
}
