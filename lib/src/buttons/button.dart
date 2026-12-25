import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../theme/theme_barrel.dart';
import 'pressable.dart';

/// Visual variant for [ShioriButton], [ShioriIconButton], and related controls.
enum ShioriButtonVariant {
  /// Sculpted focal primary CTA with a subtle top-lit vertical gradient, crisp
  /// inner top sheen, and soft ambient primary glow.
  primary,

  /// Soft brushed champagne metallic capsule harmonizing with elevated surfaces.
  gilded,

  /// Dusky wisteria floral fill with twilight iris glow.
  wisteria,

  /// Botanical meadow/sage tonal wash with vine hairline framing.
  sage,

  /// Crisp hairline capsule washing subtly with `colors.primary` on hover.
  outline,

  /// Quiet serif action adorned with an expanding straight underline on hover.
  ghost,
}

/// Ergonomic sizing tier for [ShioriButton] and segmented button controls.
enum ShioriButtonSize {
  /// Compact pill (`18×9` padding, `13px` label).
  sm,

  /// Standard editorial pill (`28×14` padding, `14px` label).
  md,

  /// Prominent hero pill (`36×18` padding, `15.5px` label).
  lg,
}

@immutable
class _ButtonSizeMetrics {
  const _ButtonSizeMetrics({
    required this.padding,
    required this.fontSize,
    required this.letterSpacing,
    required this.glyphSize,
    required this.gap,
    required this.spinnerSize,
    required this.ghostUnderlineHeight,
  });

  final EdgeInsets padding;
  final double fontSize;
  final double letterSpacing;
  final double glyphSize;
  final double gap;
  final double spinnerSize;
  final double ghostUnderlineHeight;

  static _ButtonSizeMetrics of(ShioriButtonSize size) => switch (size) {
    ShioriButtonSize.sm => const _ButtonSizeMetrics(
      padding: EdgeInsets.symmetric(horizontal: 18.0, vertical: 9.0),
      fontSize: 13.0,
      letterSpacing: 1.2,
      glyphSize: 15.0,
      gap: 7.0,
      spinnerSize: 14.0,
      ghostUnderlineHeight: 4.0,
    ),
    ShioriButtonSize.md => const _ButtonSizeMetrics(
      padding: EdgeInsets.symmetric(horizontal: 28.0, vertical: 14.0),
      fontSize: 14.0,
      letterSpacing: 1.5,
      glyphSize: 17.0,
      gap: 9.0,
      spinnerSize: 16.0,
      ghostUnderlineHeight: 4.0,
    ),
    ShioriButtonSize.lg => const _ButtonSizeMetrics(
      padding: EdgeInsets.symmetric(horizontal: 36.0, vertical: 18.0),
      fontSize: 15.5,
      letterSpacing: 1.65,
      glyphSize: 19.0,
      gap: 11.0,
      spinnerSize: 18.0,
      ghostUnderlineHeight: 5.0,
    ),
  };
}

@immutable
class _ResolvedButtonVisuals {
  const _ResolvedButtonVisuals({
    required this.foreground,
    required this.stamenColor,
    required this.borderColor,
    required this.shadows,
    required this.backgroundColor,
    required this.gradient,
    required this.topSheenAlpha,
  });

  final Color foreground;
  final Color stamenColor;
  final Color borderColor;
  final List<BoxShadow> shadows;
  final Color? backgroundColor;
  final Gradient? gradient;
  final double topSheenAlpha;
}

/// A refined capsule button featuring crisp serif typography, quiet tonal
/// depth, luminous hover lighting, and serene motion.
class ShioriButton extends StatelessWidget {
  const ShioriButton({
    super.key,
    this.label,
    this.child,
    required this.onPressed,
    this.variant = ShioriButtonVariant.primary,
    this.size = ShioriButtonSize.md,
    this.leadingGlyph,
    this.trailingGlyph,
    this.showTrailingTendril = false,
    this.isLoading = false,
    this.isExpanded = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(
         label != null || child != null,
         'ShioriButton requires either a label or a child widget.',
       );

  /// Primary serif label displayed inside the button.
  final String? label;

  /// Optional custom content overriding [label].
  final Widget? child;

  /// Activation callback. When `null`, the button enters its disabled state
  /// unless [isLoading] is `true`.
  final VoidCallback? onPressed;

  /// Visual styling variant.
  final ShioriButtonVariant variant;

  /// Padding and typography scale.
  final ShioriButtonSize size;

  /// Optional botanical glyph rendered before the label.
  final ShioriGlyph? leadingGlyph;

  /// Optional botanical glyph rendered after the label.
  final ShioriGlyph? trailingGlyph;

  /// Appends [ShioriGlyphs.tendrilArrowRight], gliding `+4px` outward on hover.
  final bool showTrailingTendril;

  /// Replaces the leading indicator with an inline dual-arc ring spinner and
  /// temporarily disables taps while keeping the button's living palette.
  final bool isLoading;

  /// Whether to expand horizontally to fill the parent's width.
  final bool isExpanded;

  /// Optional accessibility label override.
  final String? semanticLabel;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether to request focus automatically on mount.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography typography = context.shioriText;
    final ShioriLocalizations l10n = context.shioriL10n;
    final TextDirection textDirection =
        Directionality.maybeOf(context) ?? TextDirection.ltr;
    final _ButtonSizeMetrics metrics = _ButtonSizeMetrics.of(size);

    final bool isDisabled = !isLoading && onPressed == null;
    final bool isInteractive = !isLoading && onPressed != null;

    final String? effectiveSemanticLabel =
        semanticLabel ??
        (isLoading
            ? (label != null ? '$label, ${l10n.loading}' : l10n.loading)
            : label);

    Widget button = ShioriPressable(
      onPressed: isInteractive ? onPressed : null,
      enabled: isInteractive,
      semanticLabel: effectiveSemanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      showFocusRing: true,
      focusRingBorderRadius: ShioriRadius.pillBorder,
      builder: (BuildContext context, ShioriPressableState state) {
        final double t = isDisabled ? 0.0 : state.hoverProgress;
        final _ResolvedButtonVisuals visuals = _resolveVisuals(
          colors: colors,
          variant: variant,
          hoverProgress: t,
          disabled: isDisabled,
        );

        final TextStyle textStyle = typography.label.copyWith(
          fontSize: metrics.fontSize,
          letterSpacing: variant == ShioriButtonVariant.ghost
              ? metrics.letterSpacing * 0.85
              : metrics.letterSpacing,
          height: 1.2,
          color: visuals.foreground,
        );

        final List<Widget> rowChildren = <Widget>[];

        if (isLoading) {
          rowChildren.add(
            _DualArcSpinner(
              size: metrics.spinnerSize,
              color: visuals.foreground,
              active: isLoading,
            ),
          );
          rowChildren.add(SizedBox(width: metrics.gap));
        } else if (leadingGlyph != null) {
          rowChildren.add(
            ShioriGlyphIcon(
              leadingGlyph!,
              size: metrics.glyphSize,
              color: visuals.foreground,
              accentColor: visuals.foreground.withValues(alpha: 0.78),
              stamenColor: visuals.stamenColor,
            ),
          );
          rowChildren.add(SizedBox(width: metrics.gap));
        }

        final Widget contentWidget =
            child ??
            Text(
              label!,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: textStyle,
            );

        rowChildren.add(
          Flexible(
            fit: FlexFit.loose,
            child: DefaultTextStyle.merge(
              style: textStyle,
              child: contentWidget,
            ),
          ),
        );

        if (trailingGlyph != null && !isLoading) {
          rowChildren.add(SizedBox(width: metrics.gap));
          rowChildren.add(
            ShioriGlyphIcon(
              trailingGlyph!,
              size: metrics.glyphSize,
              color: visuals.foreground,
              accentColor: visuals.foreground.withValues(alpha: 0.78),
              stamenColor: visuals.stamenColor,
            ),
          );
        }

        if (showTrailingTendril && !isLoading) {
          final double directionSign =
              textDirection == TextDirection.rtl ? -1.0 : 1.0;
          rowChildren.add(
            SizedBox(
              width: trailingGlyph != null ? metrics.gap * 0.75 : metrics.gap,
            ),
          );
          rowChildren.add(
            Transform.translate(
              offset: Offset(directionSign * 4.0 * t, 0.0),
              child: ShioriGlyphIcon(
                ShioriGlyphs.tendrilArrowRight,
                size: metrics.glyphSize,
                color: visuals.foreground,
                accentColor: visuals.foreground.withValues(alpha: 0.82),
                stamenColor: visuals.stamenColor,
              ),
            ),
          );
        }

        final Widget labelRow = Row(
          mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: rowChildren,
        );

        if (variant == ShioriButtonVariant.ghost) {
          return _buildGhostSurface(
            metrics: metrics,
            colors: colors,
            hoverProgress: t,
            disabled: isDisabled,
            child: labelRow,
          );
        }

        final Widget innerContent = Padding(
          padding: metrics.padding,
          child: labelRow,
        );

        return DecoratedBox(
          decoration: BoxDecoration(
            color: visuals.gradient == null ? visuals.backgroundColor : null,
            gradient: visuals.gradient,
            borderRadius: ShioriRadius.pillBorder,
            border: Border.all(
              color: visuals.borderColor,
              width: 1.0,
            ),
            boxShadow: visuals.shadows,
          ),
          child: visuals.topSheenAlpha > 0.0
              ? CustomPaint(
                  foregroundPainter: _TopSheenPainter(
                    alpha: visuals.topSheenAlpha,
                  ),
                  child: innerContent,
                )
              : innerContent,
        );
      },
    );

    if (isExpanded) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return button;
  }

  Widget _buildGhostSurface({
    required _ButtonSizeMetrics metrics,
    required ShioriColorScheme colors,
    required double hoverProgress,
    required bool disabled,
    required Widget child,
  }) {
    final EdgeInsets ghostPadding = EdgeInsets.symmetric(
      horizontal: metrics.padding.left * 0.45,
      vertical: metrics.padding.top * 0.72,
    );
    return Padding(
      padding: ghostPadding,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(bottom: metrics.ghostUnderlineHeight),
            child: child,
          ),
          Positioned(
            left: 0.0,
            right: 0.0,
            bottom: 0.0,
            height: 2.0,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _StraightUnderlinePainter(
                  progress: disabled ? 0.0 : hoverProgress,
                  color: colors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  _ResolvedButtonVisuals _resolveVisuals({
    required ShioriColorScheme colors,
    required ShioriButtonVariant variant,
    required double hoverProgress,
    required bool disabled,
  }) {
    final bool isDark = colors.isDark;

    if (disabled) {
      final Color mutedFill = Color.lerp(
        colors.surfaceAlcove,
        colors.inkMuted,
        isDark ? 0.08 : 0.10,
      )!;
      final Color mutedBorder = colors.inkSubtle.withValues(alpha: 0.28);
      final Color mutedInk = colors.inkSubtle.withValues(alpha: 0.65);

      return _ResolvedButtonVisuals(
        foreground: mutedInk,
        stamenColor: mutedInk,
        borderColor: variant == ShioriButtonVariant.ghost
            ? const Color(0x00000000)
            : mutedBorder,
        shadows: const <BoxShadow>[],
        backgroundColor:
            variant == ShioriButtonVariant.ghost ||
                variant == ShioriButtonVariant.outline
            ? (variant == ShioriButtonVariant.outline
                  ? colors.surfaceAlcove.withValues(alpha: 0.45)
                  : null)
            : mutedFill,
        gradient: null,
        topSheenAlpha: 0.0,
      );
    }

    switch (variant) {
      case ShioriButtonVariant.primary:
        final Color topBase = Color.lerp(
          colors.primary,
          const Color(0xFFFFFFFF),
          isDark
              ? lerpDouble(0.08, 0.15, hoverProgress)!
              : lerpDouble(0.10, 0.16, hoverProgress)!,
        )!;
        final Color bottomBase = Color.lerp(
          colors.primary,
          const Color(0xFFFFFFFF),
          0.04 * hoverProgress,
        )!;
        final Color fg = shioriEnsureContrast(
          colors.onPrimary,
          colors.primary,
          minContrast: 4.5,
        );
        final Color border = Color.lerp(
          colors.primary,
          const Color(0xFFFFFFFF),
          isDark
              ? lerpDouble(0.12, 0.20, hoverProgress)!
              : lerpDouble(0.08, 0.14, hoverProgress)!,
        )!;
        final double glowAlpha = isDark
            ? lerpDouble(0.26, 0.34, hoverProgress)!
            : lerpDouble(0.16, 0.24, hoverProgress)!;
        final List<BoxShadow> shadows = <BoxShadow>[
          BoxShadow(
            color: colors.auraForest,
            blurRadius: 10.0,
            offset: const Offset(0.0, 2.0),
          ),
          BoxShadow(
            color: colors.primary.withValues(alpha: glowAlpha),
            blurRadius: lerpDouble(18.0, 26.0, hoverProgress)!,
            offset: Offset(0.0, lerpDouble(4.0, 6.0, hoverProgress)!),
          ),
        ];
        return _ResolvedButtonVisuals(
          foreground: fg,
          stamenColor: fg,
          borderColor: border,
          shadows: shadows,
          backgroundColor: null,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[topBase, bottomBase],
          ),
          topSheenAlpha: 0.22,
        );

      case ShioriButtonVariant.gilded:
        final Color top = isDark
            ? Color.lerp(
                colors.gold,
                const Color(0xFFFFFFFF),
                lerpDouble(0.10, 0.18, hoverProgress)!,
              )!
            : Color.lerp(
                colors.gold,
                colors.surfaceElevated,
                lerpDouble(0.28, 0.38, hoverProgress)!,
              )!;
        final Color mid = isDark
            ? colors.gold
            : Color.lerp(
                colors.gold,
                colors.surfaceElevated,
                lerpDouble(0.08, 0.14, hoverProgress)!,
              )!;
        final Color bottom = isDark
            ? Color.lerp(colors.gold, colors.surfaceElevated, 0.14)!
            : Color.lerp(colors.gold, const Color(0xFF000000), 0.03)!;
        final Color fg = shioriEnsureContrast(
          colors.onGold,
          colors.gold,
          minContrast: 4.5,
        );
        final Color border = Color.lerp(
          colors.gold,
          colors.surfaceElevated,
          isDark ? 0.20 : 0.36,
        )!;
        final List<BoxShadow> shadows = <BoxShadow>[
          ...ShioriShadows.softForest(colors),
          BoxShadow(
            color: colors.gold.withValues(
              alpha: lerpDouble(0.10, 0.18, hoverProgress)!,
            ),
            blurRadius: lerpDouble(12.0, 18.0, hoverProgress)!,
            offset: const Offset(0.0, 3.0),
          ),
        ];
        return _ResolvedButtonVisuals(
          foreground: fg,
          stamenColor: fg,
          borderColor: border,
          shadows: shadows,
          backgroundColor: null,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[top, mid, bottom],
            stops: const <double>[0.0, 0.50, 1.0],
          ),
          topSheenAlpha: 0.16,
        );

      case ShioriButtonVariant.wisteria:
        final Color top = Color.lerp(
          colors.wisteria,
          const Color(0xFFFFFFFF),
          isDark
              ? lerpDouble(0.12, 0.22, hoverProgress)!
              : lerpDouble(0.10, 0.20, hoverProgress)!,
        )!;
        final Color bottom = Color.lerp(
          colors.wisteria,
          const Color(0xFFFFFFFF),
          hoverProgress * 0.05,
        )!;
        final Color midBg = Color.lerp(top, bottom, 0.5)!;
        final Color fg = shioriEnsureContrast(
          colors.onWisteria,
          colors.wisteria,
          minContrast: 4.5,
        );
        final Color border = Color.lerp(
          midBg,
          const Color(0xFFFFFFFF),
          lerpDouble(0.14, 0.24, hoverProgress)!,
        )!;
        final List<BoxShadow> shadows = ShioriShadows.lerpList(
          <BoxShadow>[
            ...ShioriShadows.softForest(colors),
            ...ShioriShadows.wisteriaBloom(colors, intensity: 0.50),
          ],
          <BoxShadow>[
            ...ShioriShadows.softForest(colors),
            ...ShioriShadows.wisteriaBloom(colors, intensity: 1.0),
          ],
          hoverProgress,
        );
        return _ResolvedButtonVisuals(
          foreground: fg,
          stamenColor: fg,
          borderColor: border,
          shadows: shadows,
          backgroundColor: null,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[top, bottom],
          ),
          topSheenAlpha: 0.18,
        );

      case ShioriButtonVariant.sage:
        final Color idleBg = Color.lerp(
          colors.leafContainer,
          colors.primaryContainer,
          0.35,
        )!;
        final Color hoverBg = Color.lerp(
          idleBg,
          colors.leaf,
          isDark ? 0.22 : 0.12,
        )!;
        final Color bg = Color.lerp(idleBg, hoverBg, hoverProgress)!;
        final Color fg = shioriEnsureContrast(
          isDark ? colors.ink : colors.onPrimaryContainer,
          bg,
          minContrast: 4.5,
        );
        final Color border = Color.lerp(
          colors.borderVine,
          colors.leaf.withValues(alpha: 0.50),
          hoverProgress,
        )!;
        final List<BoxShadow> restShadows = ShioriShadows.softForest(colors);
        final List<BoxShadow> hoverShadows = <BoxShadow>[
          ...restShadows,
          BoxShadow(
            color: colors.leaf.withValues(alpha: isDark ? 0.20 : 0.14),
            blurRadius: 16.0,
          ),
        ];
        return _ResolvedButtonVisuals(
          foreground: fg,
          stamenColor: fg,
          borderColor: border,
          shadows: ShioriShadows.lerpList(
            restShadows,
            hoverShadows,
            hoverProgress,
          ),
          backgroundColor: bg,
          gradient: null,
          topSheenAlpha: 0.0,
        );

      case ShioriButtonVariant.outline:
        final Color bg = Color.alphaBlend(
          colors.primary.withValues(alpha: 0.06 * hoverProgress),
          colors.surfaceElevated,
        );
        final Color activeFg = shioriEnsureContrast(
          colors.primary,
          bg,
          minContrast: 4.5,
        );
        final Color idleFg = shioriEnsureContrast(
          colors.ink,
          colors.surfaceElevated,
          minContrast: 4.5,
        );
        final Color fg = Color.lerp(idleFg, activeFg, hoverProgress)!;
        final Color outerBorder = Color.lerp(
          colors.borderGold,
          colors.primary.withValues(alpha: 0.45),
          hoverProgress,
        )!;
        return _ResolvedButtonVisuals(
          foreground: fg,
          stamenColor: fg,
          borderColor: outerBorder,
          shadows: const <BoxShadow>[],
          backgroundColor: bg,
          gradient: null,
          topSheenAlpha: 0.0,
        );

      case ShioriButtonVariant.ghost:
        final Color hoverInk = shioriEnsureContrast(
          Color.lerp(colors.ink, colors.primary, isDark ? 0.85 : 0.78)!,
          colors.background,
          minContrast: 4.5,
        );
        final Color fg = Color.lerp(colors.ink, hoverInk, hoverProgress)!;
        return _ResolvedButtonVisuals(
          foreground: fg,
          stamenColor: fg,
          borderColor: const Color(0x00000000),
          shadows: const <BoxShadow>[],
          backgroundColor: null,
          gradient: null,
          topSheenAlpha: 0.0,
        );
    }
  }
}

/// Paints a crisp `1px` inner-lit top specular sheen clipped to a capsule pill.
class _TopSheenPainter extends CustomPainter {
  const _TopSheenPainter({required this.alpha});

  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || alpha <= 0.0) return;
    final Rect rect = Offset.zero & size;
    final RRect rrect = RRect.fromRectAndRadius(
      rect.deflate(1.0),
      Radius.circular(size.height * 0.5),
    );
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          const Color(0xFFFFFFFF).withValues(alpha: alpha),
          const Color(0xFFFFFFFF).withValues(alpha: 0.0),
        ],
        stops: const <double>[0.0, 0.45],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _TopSheenPainter oldDelegate) {
    return oldDelegate.alpha != alpha;
  }
}

/// Crisp minimalist dual-arc ring spinner shown while [ShioriButton.isLoading].
class _DualArcSpinner extends StatefulWidget {
  const _DualArcSpinner({
    required this.size,
    required this.color,
    required this.active,
  });

  final double size;
  final Color color;
  final bool active;

  @override
  State<_DualArcSpinner> createState() => _DualArcSpinnerState();
}

class _DualArcSpinnerState extends State<_DualArcSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant _DualArcSpinner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (ShioriMotion.shouldAnimate(context, widget.active)) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      _controller.stop();
      _controller.value = 0.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? _) {
          return CustomPaint(
            painter: _DualArcSpinnerPainter(
              rotation: _controller.value * 2.0 * math.pi,
              color: widget.color,
            ),
          );
        },
      ),
    );
  }
}

class _DualArcSpinnerPainter extends CustomPainter {
  const _DualArcSpinnerPainter({
    required this.rotation,
    required this.color,
  });

  final double rotation;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final double strokeWidth = (size.shortestSide * 0.11).clamp(1.4, 2.0);
    final Rect arcRect = (Offset.zero & size).deflate(strokeWidth * 0.5);
    const double sweep = math.pi * 0.65;

    final Paint primaryArc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final Paint secondaryArc = Paint()
      ..color = color.withValues(alpha: (color.a * 0.34).clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas
      ..drawArc(arcRect, rotation - math.pi * 0.5, sweep, false, primaryArc)
      ..drawArc(arcRect, rotation + math.pi * 0.5, sweep, false, secondaryArc);
  }

  @override
  bool shouldRepaint(covariant _DualArcSpinnerPainter oldDelegate) {
    return oldDelegate.rotation != rotation || oldDelegate.color != color;
  }
}

/// Paints a crisp straight `1.2px` underline expanding smoothly from center.
class _StraightUnderlinePainter extends CustomPainter {
  const _StraightUnderlinePainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || progress <= 0.005) return;

    final double visibleWidth = size.width * progress;
    final double left = (size.width - visibleWidth) * 0.5;
    final double y = size.height * 0.5;

    canvas.drawLine(
      Offset(left, y),
      Offset(left + visibleWidth, y),
      Paint()
        ..color = color.withValues(alpha: (0.90 * progress).clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _StraightUnderlinePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
