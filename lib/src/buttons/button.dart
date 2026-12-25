import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';
import 'pressable.dart';

/// Visual variant for [ShioriButton], [ShioriIconButton], and related controls.
enum ShioriButtonVariant {
  /// Signature Art Nouveau *Vine Button*: forest capsule unfurling into antique
  /// gold with a soft luminous aura on hover.
  primary,

  /// Vertical metallic gold-leaf sheen with deep botanical ink.
  gilded,

  /// Dusky wisteria floral fill with twilight iris glow.
  wisteria,

  /// Botanical meadow/sage tonal wash with vine hairline framing.
  sage,

  /// Translucent vellum capsule framed by a `1.2px` gilded double-filigree rim.
  outline,

  /// Whisper-quiet serif action adorned with an expanding sinusoidal gold wave
  /// underline on hover.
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
      ghostUnderlineHeight: 5.0,
    ),
    ShioriButtonSize.md => const _ButtonSizeMetrics(
      padding: EdgeInsets.symmetric(horizontal: 28.0, vertical: 14.0),
      fontSize: 14.0,
      letterSpacing: 1.5,
      glyphSize: 17.0,
      gap: 9.0,
      spinnerSize: 16.0,
      ghostUnderlineHeight: 6.0,
    ),
    ShioriButtonSize.lg => const _ButtonSizeMetrics(
      padding: EdgeInsets.symmetric(horizontal: 36.0, vertical: 18.0),
      fontSize: 15.5,
      letterSpacing: 1.65,
      glyphSize: 19.0,
      gap: 11.0,
      spinnerSize: 18.0,
      ghostUnderlineHeight: 7.0,
    ),
  };
}

@immutable
class _ResolvedButtonVisuals {
  const _ResolvedButtonVisuals({
    required this.foreground,
    required this.stamenColor,
    required this.borderColor,
    required this.innerBorderColor,
    required this.shadows,
    required this.backgroundColor,
    required this.gradient,
  });

  final Color foreground;
  final Color stamenColor;
  final Color borderColor;
  final Color innerBorderColor;
  final List<BoxShadow> shadows;
  final Color? backgroundColor;
  final Gradient? gradient;
}

/// An Art Nouveau botanical button crafted around capsule silhouettes, gilded
/// hairline rims, luminous hover blooms, and smooth `550ms` unfurling motion.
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

  /// Activation callback. When `null`, the button enters its withered disabled
  /// state unless [isLoading] is `true`.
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

  /// Replaces the leading indicator with an inline rotating 6-petal blossom and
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
            _BlossomSpinner(
              size: metrics.spinnerSize,
              color: visuals.foreground,
              stamenColor: visuals.stamenColor,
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
            visuals: visuals,
            hoverProgress: t,
            disabled: isDisabled,
            child: labelRow,
          );
        }

        if (variant == ShioriButtonVariant.outline) {
          return DecoratedBox(
            decoration: ShapeDecoration(
              color: visuals.backgroundColor,
              shape: ShioriWhiplashBorder(
                borderRadius: ShioriRadius.pillBorder,
                side: BorderSide(
                  color: visuals.borderColor,
                  width: 1.2,
                ),
                doubleRule: !isDisabled,
                ruleInset: 2.5,
                innerSide: BorderSide(
                  color: visuals.innerBorderColor,
                  width: 0.65,
                ),
                cornerCurls: false,
              ),
              shadows: visuals.shadows,
            ),
            child: Padding(
              padding: metrics.padding,
              child: labelRow,
            ),
          );
        }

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
          child: Padding(
            padding: metrics.padding,
            child: labelRow,
          ),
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
    required _ResolvedButtonVisuals visuals,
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
            height: metrics.ghostUnderlineHeight,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SinusoidalUnderlinePainter(
                  progress: disabled ? 0.0 : hoverProgress,
                  color: colors.gold,
                  glowColor: colors.auraGold,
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
        innerBorderColor: const Color(0x00000000),
        shadows: const <BoxShadow>[],
        backgroundColor:
            variant == ShioriButtonVariant.ghost ||
                variant == ShioriButtonVariant.outline
            ? (variant == ShioriButtonVariant.outline
                  ? colors.surfaceAlcove.withValues(alpha: 0.45)
                  : null)
            : mutedFill,
        gradient: null,
      );
    }

    switch (variant) {
      case ShioriButtonVariant.primary:
        final Color bg = Color.lerp(colors.primary, colors.gold, hoverProgress)!;
        final Color idleFg = shioriEnsureContrast(
          colors.onPrimary,
          colors.primary,
          minContrast: 4.5,
        );
        final Color hoverFg = shioriEnsureContrast(
          colors.onGold,
          colors.gold,
          minContrast: 4.5,
        );
        // Smooth crossover across the luminance midpoint prevents muddy text.
        final bool flipsPolarity =
            shioriContrastRatio(idleFg, colors.gold) < 3.0;
        final double fgT = flipsPolarity
            ? ((hoverProgress - 0.32) / 0.34).clamp(0.0, 1.0)
            : hoverProgress;
        final Color fg = Color.lerp(idleFg, hoverFg, fgT)!;
        final Color border = Color.lerp(
          colors.gold,
          Color.lerp(colors.gold, const Color(0xFFF6E6AF), 0.35)!,
          hoverProgress,
        )!;
        final List<BoxShadow> shadows = ShioriShadows.lerpList(
          ShioriShadows.softForest(colors),
          ShioriShadows.goldBloom(colors, intensity: 1.0),
          hoverProgress,
        );
        return _ResolvedButtonVisuals(
          foreground: fg,
          stamenColor: Color.lerp(colors.gold, fg, fgT)!,
          borderColor: border,
          innerBorderColor: border.withValues(alpha: 0.4),
          shadows: shadows,
          backgroundColor: bg,
          gradient: null,
        );

      case ShioriButtonVariant.gilded:
        final Color highlight = Color.lerp(
          colors.gold,
          const Color(0xFFFBF3D5),
          isDark
              ? lerpDouble(0.22, 0.36, hoverProgress)!
              : lerpDouble(0.28, 0.42, hoverProgress)!,
        )!;
        final Color mid = Color.lerp(
          colors.gold,
          highlight,
          hoverProgress * 0.25,
        )!;
        final Color burnished = Color.lerp(
          colors.gold,
          const Color(0xFF7D5D0F),
          isDark
              ? lerpDouble(0.18, 0.08, hoverProgress)!
              : lerpDouble(0.22, 0.12, hoverProgress)!,
        )!;
        final Color fg = shioriEnsureContrast(
          colors.onGold,
          burnished,
          minContrast: 4.5,
        );
        final Color border = Color.lerp(
          burnished,
          highlight,
          0.35 + hoverProgress * 0.40,
        )!;
        final List<BoxShadow> shadows = <BoxShadow>[
          ...ShioriShadows.softForest(colors),
          ...ShioriShadows.goldBloom(
            colors,
            intensity: lerpDouble(0.55, 1.20, hoverProgress)!,
          ),
        ];
        return _ResolvedButtonVisuals(
          foreground: fg,
          stamenColor: fg,
          borderColor: border,
          innerBorderColor: highlight.withValues(alpha: 0.65),
          shadows: shadows,
          backgroundColor: null,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[highlight, mid, burnished],
            stops: const <double>[0.0, 0.48, 1.0],
          ),
        );

      case ShioriButtonVariant.wisteria:
        final Color hoverBase = Color.lerp(
          colors.wisteria,
          isDark ? const Color(0xFFEDE6FF) : const Color(0xFF6B4C9A),
          isDark ? 0.16 : 0.14,
        )!;
        final Color bg = Color.lerp(colors.wisteria, hoverBase, hoverProgress)!;
        final Color fg = shioriEnsureContrast(
          colors.onWisteria,
          bg,
          minContrast: 4.5,
        );
        final Color border = Color.lerp(
          colors.gold.withValues(alpha: isDark ? 0.42 : 0.55),
          colors.gold.withValues(alpha: 0.92),
          hoverProgress,
        )!;
        final List<BoxShadow> shadows = ShioriShadows.lerpList(
          <BoxShadow>[
            ...ShioriShadows.softForest(colors),
            ...ShioriShadows.wisteriaBloom(colors, intensity: 0.45),
          ],
          ShioriShadows.wisteriaBloom(colors, intensity: 1.15),
          hoverProgress,
        );
        return _ResolvedButtonVisuals(
          foreground: fg,
          stamenColor: colors.gold,
          borderColor: border,
          innerBorderColor: border.withValues(alpha: 0.4),
          shadows: shadows,
          backgroundColor: bg,
          gradient: null,
        );

      case ShioriButtonVariant.sage:
        final Color idleBg = colors.leafContainer;
        final Color hoverBg = Color.lerp(
          colors.leafContainer,
          colors.leaf,
          isDark ? 0.28 : 0.18,
        )!;
        final Color bg = Color.lerp(idleBg, hoverBg, hoverProgress)!;
        final Color fg = shioriEnsureContrast(
          isDark ? colors.ink : colors.onPrimaryContainer,
          bg,
          minContrast: 4.5,
        );
        final Color border = Color.lerp(
          colors.borderVine,
          colors.gold.withValues(alpha: 0.78),
          hoverProgress,
        )!;
        final List<BoxShadow> shadows = ShioriShadows.lerpList(
          ShioriShadows.softForest(colors),
          <BoxShadow>[
            ...ShioriShadows.softForest(colors),
            ...ShioriShadows.goldBloom(colors, intensity: 0.55),
          ],
          hoverProgress,
        );
        return _ResolvedButtonVisuals(
          foreground: fg,
          stamenColor: colors.gold,
          borderColor: border,
          innerBorderColor: border.withValues(alpha: 0.35),
          shadows: shadows,
          backgroundColor: bg,
          gradient: null,
        );

      case ShioriButtonVariant.outline:
        final Color goldWash = isDark
            ? Color.lerp(colors.surfaceTranslucent, colors.gold, 0.18)!
            : Color.lerp(colors.surfaceTranslucent, colors.goldContainer, 0.72)!;
        final Color bg = Color.lerp(
          colors.surfaceTranslucent,
          goldWash,
          hoverProgress,
        )!;
        final Color fg = shioriEnsureContrast(
          colors.ink,
          Color.alphaBlend(bg, colors.background),
          minContrast: 4.5,
        );
        final Color outerBorder = Color.lerp(
          colors.borderGoldHover,
          colors.gold,
          hoverProgress,
        )!;
        final Color innerBorder = Color.lerp(
          colors.borderGold,
          colors.gold.withValues(alpha: 0.72),
          hoverProgress,
        )!;
        final List<BoxShadow> shadows = ShioriShadows.lerpList(
          const <BoxShadow>[],
          ShioriShadows.goldBloom(colors, intensity: 0.80),
          hoverProgress,
        );
        return _ResolvedButtonVisuals(
          foreground: fg,
          stamenColor: colors.gold,
          borderColor: outerBorder,
          innerBorderColor: innerBorder,
          shadows: shadows,
          backgroundColor: bg,
          gradient: null,
        );

      case ShioriButtonVariant.ghost:
        final Color hoverInk = shioriEnsureContrast(
          Color.lerp(colors.ink, colors.gold, isDark ? 0.55 : 0.25)!,
          colors.background,
          minContrast: 4.5,
        );
        final Color fg = Color.lerp(colors.ink, hoverInk, hoverProgress)!;
        return _ResolvedButtonVisuals(
          foreground: fg,
          stamenColor: colors.gold,
          borderColor: const Color(0x00000000),
          innerBorderColor: const Color(0x00000000),
          shadows: const <BoxShadow>[],
          backgroundColor: null,
          gradient: null,
        );
    }
  }
}

/// Inline rotating 6-petal blossom spinner built with [buildBlossomPath].
class _BlossomSpinner extends StatefulWidget {
  const _BlossomSpinner({
    required this.size,
    required this.color,
    required this.stamenColor,
    required this.active,
  });

  final double size;
  final Color color;
  final Color stamenColor;
  final bool active;

  @override
  State<_BlossomSpinner> createState() => _BlossomSpinnerState();
}

class _BlossomSpinnerState extends State<_BlossomSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant _BlossomSpinner oldWidget) {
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
            painter: _BlossomSpinnerPainter(
              rotation: _controller.value * 2.0 * math.pi,
              color: widget.color,
              stamenColor: widget.stamenColor,
            ),
          );
        },
      ),
    );
  }
}

class _BlossomSpinnerPainter extends CustomPainter {
  const _BlossomSpinnerPainter({
    required this.rotation,
    required this.color,
    required this.stamenColor,
  });

  final double rotation;
  final Color color;
  final Color stamenColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Offset center = size.center(Offset.zero);
    final double outerRadius = size.shortestSide * 0.46;

    final Path blossom = buildBlossomPath(
      center: center,
      outerRadius: outerRadius,
      petals: 6,
      innerRadiusRatio: 0.30,
      petalWidthRatio: 0.58,
      rotation: rotation,
    );

    final Paint fillPaint = Paint()
      ..color = color.withValues(alpha: (color.a * 0.24).clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;
    final Paint strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final Paint centerPaint = Paint()
      ..color = stamenColor
      ..style = PaintingStyle.fill;

    canvas
      ..drawPath(blossom, fillPaint)
      ..drawPath(blossom, strokePaint)
      ..drawCircle(center, outerRadius * 0.22, centerPaint);
  }

  @override
  bool shouldRepaint(covariant _BlossomSpinnerPainter oldDelegate) {
    return oldDelegate.rotation != rotation ||
        oldDelegate.color != color ||
        oldDelegate.stamenColor != stamenColor;
  }
}

/// Paints an expanding sinusoidal golden wave underline unfurling from center.
class _SinusoidalUnderlinePainter extends CustomPainter {
  const _SinusoidalUnderlinePainter({
    required this.progress,
    required this.color,
    required this.glowColor,
  });

  final double progress;
  final Color color;
  final Color glowColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || progress <= 0.005) return;

    final double visibleWidth = size.width * progress;
    final double left = (size.width - visibleWidth) * 0.5;
    final double centerY = size.height * 0.5;
    final double amplitude = math.min(1.65, size.height * 0.28);

    final Path wave = buildSinusoidalVinePath(
      width: size.width,
      centerY: centerY,
      amplitude: amplitude,
      wavelength: math.max(18.0, size.width / 3.2),
      phase: 0.0,
      startX: 0.0,
    );

    final Rect clipRect = Rect.fromLTWH(left, -4.0, visibleWidth, size.height + 8.0);
    canvas
      ..save()
      ..clipRect(clipRect);

    final Paint glowPaint = Paint()
      ..color = glowColor.withValues(
        alpha: (glowColor.a * 0.85 * progress).clamp(0.0, 1.0),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);

    final Paint strokePaint = Paint()
      ..color = color.withValues(alpha: (0.95 * progress).clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..strokeCap = StrokeCap.round;

    canvas
      ..drawPath(wave, glowPaint)
      ..drawPath(wave, strokePaint)
      ..restore();

    if (progress > 0.20) {
      final double dotRadius = 1.45 * math.min(1.0, (progress - 0.15) * 1.6);
      final Paint tipPaint = Paint()
        ..color = color.withValues(alpha: (0.9 * progress).clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;
      final double omega = (2.0 * math.pi) / math.max(18.0, size.width / 3.2);
      final double yLeft = centerY + amplitude * math.sin(left * omega);
      final double yRight =
          centerY + amplitude * math.sin((left + visibleWidth) * omega);
      canvas
        ..drawCircle(Offset(left, yLeft), dotRadius, tipPaint)
        ..drawCircle(Offset(left + visibleWidth, yRight), dotRadius, tipPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SinusoidalUnderlinePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.glowColor != glowColor;
  }
}
