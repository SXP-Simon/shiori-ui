import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';
import 'corner_vine.dart';

/// A serene gallery passe-partout double-hairline frame (`32px` smooth outer
/// `1px` `colors.borderGold` + `6px`-inset `0.7px` inner hairline at `50%`
/// alpha) with an optional minimal bottom uppercase label pill.
class ShioriMuchaFrame extends StatelessWidget {
  /// Creates a gallery passe-partout frame around [child].
  const ShioriMuchaFrame({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor,
    this.borderColor,
    this.accentColor,
    this.leafColor,
    this.borderRadius = 32.0,
    this.cartoucheTitle,
    this.showCrest = false,
    this.showCornerFiligree = false,
    this.shadows,
  });

  /// Content displayed inside the frame.
  final Widget child;

  /// Optional interior padding around [child].
  final EdgeInsetsGeometry? padding;

  /// Optional background color; defaults to `colors.surface`.
  final Color? backgroundColor;

  /// Optional border hairline override (defaults to `colors.borderGold`).
  final Color? borderColor;

  /// Optional accent tint override retained for API compatibility.
  final Color? accentColor;

  /// Optional foliage tint override retained for API compatibility.
  final Color? leafColor;

  /// Corner radius of the outer border (defaults to `32.0`).
  final double borderRadius;

  /// Optional title displayed in a clean label pill straddling the bottom rail.
  final String? cartoucheTitle;

  /// Whether to render a minimal hairline diamond accent at top center.
  final bool showCrest;

  /// Whether to place whisper-thin monochrome corner arcs inside the frame.
  final bool showCornerFiligree;

  /// Optional drop shadow override; defaults to [ShioriShadows.softForest].
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final Color effectiveBg = backgroundColor ?? colors.surface;
    final Color effectiveOuter = borderColor ?? colors.borderGold;
    final Color effectiveInner = effectiveOuter.withValues(
      alpha: effectiveOuter.a * 0.5,
    );
    final String? trimmedTitle = cartoucheTitle?.trim();
    final bool hasCartouche = trimmedTitle != null && trimmedTitle.isNotEmpty;
    final BorderRadius outerRadius = BorderRadius.circular(borderRadius);

    final EdgeInsetsGeometry effectivePadding =
        padding ??
        EdgeInsets.fromLTRB(
          ShioriSpacing.xl,
          showCrest ? ShioriSpacing.xxl : ShioriSpacing.xl,
          ShioriSpacing.xl,
          hasCartouche ? ShioriSpacing.xxl : ShioriSpacing.xl,
        );

    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: effectiveBg,
            borderRadius: outerRadius,
            boxShadow: shadows ?? ShioriShadows.softForest(colors),
          ),
          child: ClipRRect(
            borderRadius: outerRadius,
            child: Stack(
              fit: StackFit.passthrough,
              children: <Widget>[
                if (showCornerFiligree)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: 0.45,
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            Positioned(
                              top: 12.0,
                              left: 12.0,
                              child: ShioriCornerVine(
                                position: ShioriCornerPosition.topLeft,
                                size: 36.0,
                                goldColor: colors.ink.withValues(alpha: 0.14),
                              ),
                            ),
                            Positioned(
                              top: 12.0,
                              right: 12.0,
                              child: ShioriCornerVine(
                                position: ShioriCornerPosition.topRight,
                                size: 36.0,
                                goldColor: colors.ink.withValues(alpha: 0.14),
                              ),
                            ),
                            Positioned(
                              bottom: 12.0,
                              left: 12.0,
                              child: ShioriCornerVine(
                                position: ShioriCornerPosition.bottomLeft,
                                size: 36.0,
                                goldColor: colors.ink.withValues(alpha: 0.14),
                              ),
                            ),
                            Positioned(
                              bottom: 12.0,
                              right: 12.0,
                              child: ShioriCornerVine(
                                position: ShioriCornerPosition.bottomRight,
                                size: 36.0,
                                goldColor: colors.ink.withValues(alpha: 0.14),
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
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _PassePartoutFramePainter(
                        borderRadius: borderRadius,
                        outerColor: effectiveOuter,
                        innerColor: effectiveInner,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showCrest)
          Positioned(
            top: -5.0,
            left: 0.0,
            right: 0.0,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Center(
                  child: SizedBox(
                    width: 44.0,
                    height: 10.0,
                    child: CustomPaint(
                      painter: _TopMinimalCrestPainter(
                        strokeColor: colors.borderGoldHover,
                        surfaceColor: colors.surface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (hasCartouche)
          Positioned(
            bottom: -13.0,
            left: 24.0,
            right: 24.0,
            child: Center(
              child: _BottomCartoucheRibbon(
                title: trimmedTitle,
                borderColor: effectiveOuter,
                surfaceColor: colors.surfaceElevated,
                textColor: colors.inkMuted,
                style: theme.typography.rubric,
              ),
            ),
          ),
      ],
    );
  }
}

class _PassePartoutFramePainter extends CustomPainter {
  const _PassePartoutFramePainter({
    required this.borderRadius,
    required this.outerColor,
    required this.innerColor,
  });

  final double borderRadius;
  final Color outerColor;
  final Color innerColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Rect bounds = Offset.zero & size;
    final RRect outerRRect = RRect.fromRectAndRadius(
      bounds.deflate(0.5),
      Radius.circular(borderRadius),
    );
    canvas.drawRRect(
      outerRRect,
      Paint()
        ..color = outerColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    const double inset = 6.0;
    if (size.width > inset * 2.0 + 4.0 && size.height > inset * 2.0 + 4.0) {
      final RRect innerRRect = RRect.fromRectAndRadius(
        bounds.deflate(inset),
        Radius.circular((borderRadius - inset).clamp(0.0, borderRadius)),
      );
      canvas.drawRRect(
        innerRRect,
        Paint()
          ..color = innerColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PassePartoutFramePainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.outerColor != outerColor ||
        oldDelegate.innerColor != innerColor;
  }
}

class _TopMinimalCrestPainter extends CustomPainter {
  const _TopMinimalCrestPainter({
    required this.strokeColor,
    required this.surfaceColor,
  });

  final Color strokeColor;
  final Color surfaceColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    canvas.drawLine(
      Offset(0.0, center.dy),
      Offset(size.width, center.dy),
      Paint()
        ..color = strokeColor.withValues(alpha: 0.45)
        ..strokeWidth = 0.75,
    );

    const double r = 3.5;
    final Path diamond = Path()
      ..moveTo(center.dx, center.dy - r)
      ..lineTo(center.dx + r, center.dy)
      ..lineTo(center.dx, center.dy + r)
      ..lineTo(center.dx - r, center.dy)
      ..close();
    canvas
      ..drawPath(
        diamond,
        Paint()
          ..color = surfaceColor
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        diamond,
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
  }

  @override
  bool shouldRepaint(covariant _TopMinimalCrestPainter oldDelegate) {
    return oldDelegate.strokeColor != strokeColor ||
        oldDelegate.surfaceColor != surfaceColor;
  }
}

class _BottomCartoucheRibbon extends StatelessWidget {
  const _BottomCartoucheRibbon({
    required this.title,
    required this.borderColor,
    required this.surfaceColor,
    required this.textColor,
    required this.style,
  });

  final String title;
  final Color borderColor;
  final Color surfaceColor;
  final Color textColor;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: ShioriRadius.pillBorder,
        border: Border.all(
          color: borderColor,
          width: 0.85,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 5.0),
        child: Text(
          title.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(
            color: textColor,
            letterSpacing: 1.8,
          ),
        ),
      ),
    );
  }
}

/// A pure architectural rounded arch container combining [ShioriArchClipper],
/// a single hairline [ShioriArchBorder], soft elevation, and an optional bottom
/// caption band.
class ShioriArchFrame extends StatelessWidget {
  /// Creates an arched framing container around [child].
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

  /// Optional surface background color (defaults to `colors.surface`).
  final Color? backgroundColor;

  /// Optional hairline color override for the arch frame.
  final Color? borderColor;

  /// Optional accent tint retained for API compatibility.
  final Color? accentColor;

  /// Optional leaf tint retained for API compatibility.
  final Color? leafColor;

  /// Fraction of container height dedicated to the upper arch vault.
  final double archHeightRatio;

  /// Radius of the softly rounded lower corners.
  final double bottomRadius;

  /// Optional horizontal inward taper at the arch springing shoulders.
  final double shoulderInset;

  /// Optional caption rendered along a hairline-separated lower band.
  final String? caption;

  /// Optional shadow override; defaults to a soft ambient elevation silhouette.
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final Color effectiveBg = backgroundColor ?? colors.surface;
    final Color effectiveStroke = borderColor ?? colors.borderGold;
    final String? trimmedCaption = caption?.trim();
    final bool hasCaption = trimmedCaption != null && trimmedCaption.isNotEmpty;

    final ShioriArchBorder border = ShioriArchBorder(
      archHeightRatio: archHeightRatio,
      bottomRadius: bottomRadius,
      shoulderInset: shoulderInset,
      side: BorderSide(
        color: effectiveStroke,
        width: 0.9,
      ),
      doubleRule: false,
      showSpandrels: false,
      showCornerBuds: false,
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
            borderColor: effectiveStroke,
            surfaceColor: colors.surfaceAlcove.withValues(alpha: 0.42),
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
    required this.borderColor,
    required this.surfaceColor,
    required this.style,
  });

  final String caption;
  final Color borderColor;
  final Color surfaceColor;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(
          top: BorderSide(
            color: borderColor,
            width: 0.85,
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
  });

  final double archHeightRatio;
  final double bottomRadius;
  final double shoulderInset;
  final List<BoxShadow> shadows;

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
  }

  @override
  bool shouldRepaint(covariant _ArchShadowPainter oldDelegate) {
    if (oldDelegate.archHeightRatio != archHeightRatio ||
        oldDelegate.bottomRadius != bottomRadius ||
        oldDelegate.shoulderInset != shoulderInset ||
        oldDelegate.shadows.length != shadows.length) {
      return true;
    }
    for (int i = 0; i < shadows.length; i++) {
      if (oldDelegate.shadows[i] != shadows[i]) return true;
    }
    return false;
  }
}
