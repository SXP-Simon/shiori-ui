import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../theme/theme_barrel.dart';
import 'button.dart';
import 'pressable.dart';

/// Descriptor for an option inside [ShioriSegmentedControl].
@immutable
class ShioriSegment<T> {
  const ShioriSegment({
    required this.value,
    required this.label,
    this.glyph,
    this.semanticLabel,
  });

  /// Logical value represented by this segment.
  final T value;

  /// Serif label displayed inside the segment.
  final String label;

  /// Optional botanical glyph preceding [label].
  final ShioriGlyph? glyph;

  /// Optional accessibility label overriding [label].
  final String? semanticLabel;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShioriSegment<T> &&
        other.value == value &&
        other.label == label &&
        other.glyph == glyph &&
        other.semanticLabel == semanticLabel;
  }

  @override
  int get hashCode => Object.hash(value, label, glyph, semanticLabel);
}

/// An Art Nouveau recessed-alcove segmented control with a smooth `600ms`
/// sliding gilded/vellum capsule thumb and delicate vertical vine notches.
class ShioriSegmentedControl<T> extends StatelessWidget {
  const ShioriSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.size = ShioriButtonSize.md,
    this.isExpanded = false,
    this.semanticLabel,
  }) : assert(
         segments.length >= 2,
         'ShioriSegmentedControl requires at least two segments.',
       );

  /// Ordered options rendered across the alcove capsule.
  final List<ShioriSegment<T>> segments;

  /// Currently selected value.
  final T value;

  /// Invoked when the user activates a segment. When `null`, the control
  /// renders in its withered disabled state.
  final ValueChanged<T>? onChanged;

  /// Padding and typography scale matching [ShioriButtonSize].
  final ShioriButtonSize size;

  /// Whether to stretch evenly to fill available horizontal space.
  final bool isExpanded;

  /// Optional accessible group label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography typography = context.shioriText;
    final bool isDark = colors.isDark;
    final bool isDisabled = onChanged == null;

    final int count = segments.length;
    final int activeIndex = segments.indexWhere(
      (ShioriSegment<T> segment) => segment.value == value,
    );
    final bool hasSelection = activeIndex >= 0;

    final double trackPadding = switch (size) {
      ShioriButtonSize.sm => 3.5,
      ShioriButtonSize.md => 4.0,
      ShioriButtonSize.lg => 5.0,
    };
    final EdgeInsets segmentPadding = switch (size) {
      ShioriButtonSize.sm => const EdgeInsets.symmetric(
        horizontal: 14.0,
        vertical: 7.5,
      ),
      ShioriButtonSize.md => const EdgeInsets.symmetric(
        horizontal: 20.0,
        vertical: 10.5,
      ),
      ShioriButtonSize.lg => const EdgeInsets.symmetric(
        horizontal: 26.0,
        vertical: 13.5,
      ),
    };
    final double fontSize = switch (size) {
      ShioriButtonSize.sm => 12.5,
      ShioriButtonSize.md => 13.5,
      ShioriButtonSize.lg => 14.5,
    };
    final double glyphSize = switch (size) {
      ShioriButtonSize.sm => 14.0,
      ShioriButtonSize.md => 16.0,
      ShioriButtonSize.lg => 18.0,
    };

    final Duration slideDuration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 600),
    );
    final Duration colorDuration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 360),
    );

    final Color trackColor = isDisabled
        ? colors.surfaceAlcove.withValues(alpha: 0.55)
        : colors.surfaceAlcove;
    final Color trackBorder = isDisabled
        ? colors.inkSubtle.withValues(alpha: 0.24)
        : colors.borderGold;

    // Crisp iOS/Linear-inspired sliding thumb for light and dark surfaces.
    final Color thumbColor = isDisabled
        ? Color.lerp(colors.surfaceAlcove, colors.inkMuted, 0.10)!
        : (isDark
              ? Color.alphaBlend(
                  colors.primary.withValues(alpha: 0.16),
                  colors.surfaceElevated,
                )
              : colors.surfaceElevated);
    final Color thumbBorder = isDisabled
        ? colors.inkSubtle.withValues(alpha: 0.24)
        : (isDark
              ? colors.primary.withValues(alpha: 0.40)
              : colors.borderGold);
    final List<BoxShadow> thumbShadows = isDisabled
        ? const <BoxShadow>[]
        : (isDark
              ? <BoxShadow>[
                  BoxShadow(
                    color: colors.auraForest,
                    blurRadius: 12.0,
                    offset: const Offset(0.0, 3.0),
                  ),
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.12),
                    blurRadius: 10.0,
                  ),
                ]
              : <BoxShadow>[
                  BoxShadow(
                    color: colors.auraForest,
                    blurRadius: 12.0,
                    offset: const Offset(0.0, 3.0),
                  ),
                  BoxShadow(
                    color: colors.auraForest.withValues(alpha: 0.5),
                    blurRadius: 3.0,
                    offset: const Offset(0.0, 1.0),
                  ),
                ]);

    final double alignmentX = count > 1 && hasSelection
        ? -1.0 + (2.0 * activeIndex / (count - 1))
        : 0.0;

    final Widget trackInner = Stack(
      alignment: Alignment.center,
      children: <Widget>[
        // Sliding elevated capsule thumb behind segment labels.
        Positioned.fill(
          child: AnimatedOpacity(
            duration: colorDuration,
            curve: Curves.easeOutCubic,
            opacity: hasSelection ? 1.0 : 0.0,
            child: AnimatedAlign(
              duration: slideDuration,
              curve: ShioriMotion.unfurlCurve,
              alignment: AlignmentDirectional(alignmentX, 0.0),
              child: FractionallySizedBox(
                widthFactor: 1.0 / count,
                heightFactor: 1.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: ShioriRadius.pillBorder,
                    color: thumbColor,
                    border: Border.all(
                      color: thumbBorder,
                      width: 1.0,
                    ),
                    boxShadow: thumbShadows,
                  ),
                ),
              ),
            ),
          ),
        ),

        // Whisper-subtle hairline divider notches separating segment alcoves.
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _VineNotchesPainter(
                count: count,
                activeIndex: activeIndex,
                color: isDisabled
                    ? colors.inkSubtle.withValues(alpha: 0.20)
                    : colors.borderGold,
                budColor: isDisabled
                    ? colors.inkSubtle.withValues(alpha: 0.18)
                    : colors.borderGold,
                textDirection:
                    Directionality.maybeOf(context) ?? TextDirection.ltr,
              ),
            ),
          ),
        ),

        // Interactive segment slots.
        Row(
          mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List<Widget>.generate(count, (int index) {
            final ShioriSegment<T> segment = segments[index];
            final bool isSelected = index == activeIndex;
            final Color activeInk = shioriEnsureContrast(
              colors.ink,
              thumbColor,
              minContrast: 4.5,
            );
            final Color activeGlyph = shioriEnsureContrast(
              colors.primary,
              thumbColor,
              minContrast: 3.0,
            );
            final Color inactiveInk = isDisabled
                ? colors.inkSubtle.withValues(alpha: 0.62)
                : shioriEnsureContrast(
                    colors.inkMuted,
                    trackColor,
                    minContrast: 4.5,
                  );

            return Expanded(
              child: ShioriPressable(
                onPressed: isDisabled ? null : () => onChanged!(segment.value),
                enabled: !isDisabled,
                selected: isSelected,
                semanticLabel: segment.semanticLabel ?? segment.label,
                showFocusRing: true,
                focusRingBorderRadius: ShioriRadius.pillBorder,
                focusRingPadding: -1.5,
                enablePressScale: false,
                builder: (BuildContext context, ShioriPressableState state) {
                  final double hoverT =
                      isDisabled || isSelected ? 0.0 : state.hoverProgress;
                  final Color hoverWash = colors.primary.withValues(
                    alpha: (isDark ? 0.10 : 0.06) * hoverT,
                  );
                  final Color targetFg = isSelected
                      ? activeInk
                      : Color.lerp(
                          inactiveInk,
                          colors.ink,
                          hoverT,
                        )!;
                  final Color targetGlyph = isSelected ? activeGlyph : targetFg;

                  return DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: ShioriRadius.pillBorder,
                      color: hoverWash,
                    ),
                    child: Padding(
                      padding: segmentPadding,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          if (segment.glyph != null) ...<Widget>[
                            ShioriGlyphIcon(
                              segment.glyph!,
                              size: glyphSize,
                              color: targetGlyph,
                              accentColor: targetGlyph.withValues(alpha: 0.80),
                              stamenColor: isSelected ? colors.gold : targetGlyph,
                            ),
                            const SizedBox(width: 6.5),
                          ],
                          Flexible(
                            child: AnimatedDefaultTextStyle(
                              duration: colorDuration,
                              curve: Curves.easeOutCubic,
                              style: typography.label.copyWith(
                                fontSize: fontSize,
                                letterSpacing: 1.15,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                height: 1.2,
                                color: targetFg,
                              ),
                              child: Text(
                                segment.label,
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ],
    );

    final Widget capsule = DecoratedBox(
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: ShioriRadius.pillBorder,
        border: Border.all(
          color: trackBorder,
          width: 1.0,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(trackPadding),
        child: isExpanded
            ? SizedBox(width: double.infinity, child: trackInner)
            : IntrinsicWidth(child: trackInner),
      ),
    );

    if (semanticLabel != null) {
      return Semantics(
        container: true,
        label: semanticLabel,
        child: capsule,
      );
    }

    return capsule;
  }
}

class _VineNotchesPainter extends CustomPainter {
  const _VineNotchesPainter({
    required this.count,
    required this.activeIndex,
    required this.color,
    required this.budColor,
    required this.textDirection,
  });

  final int count;
  final int activeIndex;
  final Color color;
  final Color budColor;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (count < 2 || size.isEmpty) return;

    final double slotWidth = size.width / count;
    final double centerY = size.height * 0.5;
    final double stemHalfHeight = math.min(9.0, size.height * 0.24);

    for (int i = 1; i < count; i++) {
      final int logicalLeft =
          textDirection == TextDirection.rtl ? count - i : i - 1;
      final int logicalRight =
          textDirection == TextDirection.rtl ? count - i - 1 : i;
      final bool touchesActive =
          activeIndex >= 0 &&
          (logicalLeft == activeIndex || logicalRight == activeIndex);
      final double alphaScale = touchesActive ? 0.0 : 1.0;
      if (alphaScale <= 0.0) continue;
      final double x = slotWidth * i;

      final Paint stemPaint = Paint()
        ..color = color.withValues(alpha: (color.a * alphaScale).clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..strokeCap = StrokeCap.round;

      // Upper and lower whisper-subtle divider tick lines.
      canvas
        ..drawLine(
          Offset(x, centerY - stemHalfHeight),
          Offset(x, centerY - 2.6),
          stemPaint,
        )
        ..drawLine(
          Offset(x, centerY + 2.6),
          Offset(x, centerY + stemHalfHeight),
          stemPaint,
        );

      // Tiny central hairline diamond notch.
      final Path diamond = Path()
        ..moveTo(x, centerY - 1.7)
        ..lineTo(x + 1.3, centerY)
        ..lineTo(x, centerY + 1.7)
        ..lineTo(x - 1.3, centerY)
        ..close();
      final Paint budPaint = Paint()
        ..color = budColor.withValues(
          alpha: (budColor.a * alphaScale).clamp(0.0, 1.0),
        )
        ..style = PaintingStyle.fill;
      canvas.drawPath(diamond, budPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _VineNotchesPainter oldDelegate) {
    return oldDelegate.count != count ||
        oldDelegate.activeIndex != activeIndex ||
        oldDelegate.color != color ||
        oldDelegate.budColor != budColor ||
        oldDelegate.textDirection != textDirection;
  }
}

/// Descriptor for an individual item in [ShioriConnectedButtonGroup].
@immutable
class ShioriGroupAction {
  const ShioriGroupAction({
    this.label,
    this.glyph,
    required this.onPressed,
    this.selected = false,
    this.semanticLabel,
  }) : assert(
         label != null || glyph != null,
         'ShioriGroupAction requires either a label or a glyph.',
       );

  /// Optional serif label.
  final String? label;

  /// Optional botanical glyph icon.
  final ShioriGlyph? glyph;

  /// Activation callback. When `null`, this single item renders withered.
  final VoidCallback? onPressed;

  /// Highlights this action as toggled/active within the joined frame.
  final bool selected;

  /// Optional accessibility label overriding [label].
  final String? semanticLabel;
}

/// A joined row of pill-ended botanical action buttons sharing a gilded outer
/// frame, ornate curved interior dividers, and individual hover blooms.
class ShioriConnectedButtonGroup extends StatelessWidget {
  const ShioriConnectedButtonGroup({
    super.key,
    required this.actions,
    this.size = ShioriButtonSize.md,
    this.variant = ShioriButtonVariant.outline,
    this.isExpanded = false,
    this.semanticLabel,
  }) : assert(
         actions.length >= 2,
         'ShioriConnectedButtonGroup requires at least two actions.',
       );

  /// Ordered actions fused inside the shared capsule frame.
  final List<ShioriGroupAction> actions;

  /// Padding and typography scale.
  final ShioriButtonSize size;

  /// Shared palette styling for the frame and hover blooms.
  final ShioriButtonVariant variant;

  /// Whether segments expand equally to fill available width.
  final bool isExpanded;

  /// Optional accessible group label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography typography = context.shioriText;
    final bool isDark = colors.isDark;
    final bool allDisabled = actions.every(
      (ShioriGroupAction action) => action.onPressed == null,
    );

    final EdgeInsets itemPadding = switch (size) {
      ShioriButtonSize.sm => const EdgeInsets.symmetric(
        horizontal: 15.0,
        vertical: 8.5,
      ),
      ShioriButtonSize.md => const EdgeInsets.symmetric(
        horizontal: 21.0,
        vertical: 12.0,
      ),
      ShioriButtonSize.lg => const EdgeInsets.symmetric(
        horizontal: 27.0,
        vertical: 15.0,
      ),
    };
    final double fontSize = switch (size) {
      ShioriButtonSize.sm => 12.5,
      ShioriButtonSize.md => 13.5,
      ShioriButtonSize.lg => 14.5,
    };
    final double glyphSize = switch (size) {
      ShioriButtonSize.sm => 14.5,
      ShioriButtonSize.md => 16.5,
      ShioriButtonSize.lg => 18.5,
    };

    final Color frameBase = switch (variant) {
      ShioriButtonVariant.primary => colors.primary,
      ShioriButtonVariant.gilded => colors.gold,
      ShioriButtonVariant.wisteria => colors.wisteria,
      ShioriButtonVariant.sage => Color.lerp(
        colors.leafContainer,
        colors.primaryContainer,
        0.35,
      )!,
      ShioriButtonVariant.outline => colors.surfaceElevated,
      ShioriButtonVariant.ghost => colors.surfaceElevated.withValues(alpha: 0.65),
    };
    final Color frameColor = allDisabled
        ? colors.surfaceAlcove.withValues(alpha: 0.55)
        : frameBase;
    final Color outerBorder = allDisabled
        ? colors.inkSubtle.withValues(alpha: 0.24)
        : switch (variant) {
            ShioriButtonVariant.primary => Color.lerp(
              colors.primary,
              const Color(0xFFFFFFFF),
              0.16,
            )!,
            ShioriButtonVariant.gilded => Color.lerp(
              colors.gold,
              const Color(0xFFFFF8E5),
              0.32,
            )!,
            ShioriButtonVariant.wisteria => Color.lerp(
              colors.wisteria,
              const Color(0xFFFFFFFF),
              0.20,
            )!,
            ShioriButtonVariant.sage => colors.borderVine,
            ShioriButtonVariant.outline ||
            ShioriButtonVariant.ghost => colors.borderGold,
          };
    final Color dividerColor = allDisabled
        ? colors.inkSubtle.withValues(alpha: 0.22)
        : switch (variant) {
            ShioriButtonVariant.primary => colors.onPrimary.withValues(
              alpha: 0.24,
            ),
            ShioriButtonVariant.wisteria => colors.onWisteria.withValues(
              alpha: 0.24,
            ),
            ShioriButtonVariant.gilded => colors.onGold.withValues(alpha: 0.24),
            ShioriButtonVariant.sage => colors.borderVine,
            _ => colors.borderGold,
          };
    final Color dividerPearl = allDisabled
        ? colors.inkSubtle.withValues(alpha: 0.24)
        : switch (variant) {
            ShioriButtonVariant.primary => colors.onPrimary.withValues(
              alpha: 0.40,
            ),
            ShioriButtonVariant.wisteria => colors.onWisteria.withValues(
              alpha: 0.40,
            ),
            ShioriButtonVariant.gilded => colors.onGold.withValues(alpha: 0.36),
            ShioriButtonVariant.sage => colors.leaf.withValues(alpha: 0.45),
            _ => colors.borderGold,
          };

    final List<Widget> rowChildren = <Widget>[];
    for (int i = 0; i < actions.length; i++) {
      final ShioriGroupAction action = actions[i];
      final bool isFirst = i == 0;
      final bool isLast = i == actions.length - 1;
      final BorderRadiusDirectional segmentRadius = BorderRadiusDirectional.only(
        topStart: isFirst ? const Radius.circular(ShioriRadius.pill) : Radius.zero,
        bottomStart:
            isFirst ? const Radius.circular(ShioriRadius.pill) : Radius.zero,
        topEnd: isLast ? const Radius.circular(ShioriRadius.pill) : Radius.zero,
        bottomEnd:
            isLast ? const Radius.circular(ShioriRadius.pill) : Radius.zero,
      );

      final Widget cell = ShioriPressable(
        onPressed: action.onPressed,
        enabled: action.onPressed != null,
        selected: action.selected,
        semanticLabel: action.semanticLabel ?? action.label,
        showFocusRing: true,
        focusRingBorderRadius: segmentRadius,
        focusRingPadding: -2.0,
        enablePressScale: false,
        builder: (BuildContext context, ShioriPressableState state) {
          final bool disabled = action.onPressed == null;
          final double t = disabled ? 0.0 : state.hoverProgress;
          final double activeT = action.selected && !disabled
              ? math.max(0.78, t)
              : t;

          final (Color bloomColor, Color fg, Color stamen) = _resolveCellColors(
            colors: colors,
            variant: variant,
            frameColor: frameColor,
            activeT: activeT,
            disabled: disabled,
            isDark: isDark,
          );
          final Color shadowBase = switch (variant) {
            ShioriButtonVariant.wisteria => colors.wisteria,
            ShioriButtonVariant.gilded => colors.gold,
            ShioriButtonVariant.sage => colors.leaf,
            _ => colors.primary,
          };

          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: segmentRadius,
              color: bloomColor,
              boxShadow: activeT > 0.02 && !disabled
                  ? <BoxShadow>[
                      BoxShadow(
                        color: shadowBase.withValues(
                          alpha: (0.16 * activeT).clamp(0.0, 1.0),
                        ),
                        blurRadius: 12.0 * activeT,
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: Padding(
              padding: itemPadding,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  if (action.glyph != null) ...<Widget>[
                    ShioriGlyphIcon(
                      action.glyph!,
                      size: glyphSize,
                      color: fg,
                      accentColor: fg.withValues(alpha: 0.80),
                      stamenColor: stamen,
                    ),
                    if (action.label != null) const SizedBox(width: 7.0),
                  ],
                  if (action.label != null)
                    Flexible(
                      child: Text(
                        action.label!,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: typography.label.copyWith(
                          fontSize: fontSize,
                          letterSpacing: 1.2,
                          height: 1.2,
                          color: fg,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );

      rowChildren.add(isExpanded ? Expanded(child: cell) : cell);

      if (!isLast) {
        rowChildren.add(
          IgnorePointer(
            child: SizedBox(
              width: 10.0,
              child: CustomPaint(
                painter: _CurvedGroupDividerPainter(
                  color: dividerColor,
                  pearlColor: dividerPearl,
                ),
              ),
            ),
          ),
        );
      }
    }

    final Widget frame = DecoratedBox(
      decoration: BoxDecoration(
        color: frameColor,
        borderRadius: ShioriRadius.pillBorder,
        boxShadow: allDisabled
            ? const <BoxShadow>[]
            : ShioriShadows.softForest(colors),
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: ShioriRadius.pillBorder,
          border: Border.all(
            color: outerBorder,
            width: 1.0,
          ),
        ),
        child: ClipRRect(
          borderRadius: ShioriRadius.pillBorder,
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rowChildren,
            ),
          ),
        ),
      ),
    );

    if (semanticLabel != null) {
      return Semantics(
        container: true,
        label: semanticLabel,
        child: frame,
      );
    }

    return frame;
  }

  (Color, Color, Color) _resolveCellColors({
    required ShioriColorScheme colors,
    required ShioriButtonVariant variant,
    required Color frameColor,
    required double activeT,
    required bool disabled,
    required bool isDark,
  }) {
    if (disabled) {
      final Color mutedInk = colors.inkSubtle.withValues(alpha: 0.60);
      return (const Color(0x00000000), mutedInk, mutedInk);
    }

    switch (variant) {
      case ShioriButtonVariant.primary:
        final Color hoverBlend = Color.lerp(colors.primary, colors.leaf, 0.25)!;
        final Color hoverBg = Color.lerp(
          hoverBlend,
          const Color(0xFFFFFFFF),
          isDark ? 0.14 : 0.08,
        )!;
        final Color bg = Color.lerp(frameColor, hoverBg, activeT)!;
        final Color fg = shioriEnsureContrast(
          colors.onPrimary,
          frameColor,
          minContrast: 4.5,
        );
        return (
          bg,
          fg,
          Color.lerp(fg, colors.gold, 0.35 * activeT)!,
        );

      case ShioriButtonVariant.gilded:
        final Color bg = Color.lerp(
          const Color(0x00000000),
          const Color(0xFFFFF8E5).withValues(alpha: 0.38),
          activeT,
        )!;
        final Color fg = shioriEnsureContrast(
          colors.onGold,
          colors.gold,
          minContrast: 4.5,
        );
        return (bg, fg, fg);

      case ShioriButtonVariant.wisteria:
        final Color bg = Color.lerp(
          const Color(0x00000000),
          const Color(0xFFFFFFFF).withValues(alpha: isDark ? 0.22 : 0.18),
          activeT,
        )!;
        final Color fg = shioriEnsureContrast(
          colors.onWisteria,
          colors.wisteria,
          minContrast: 4.5,
        );
        return (bg, fg, colors.gold);

      case ShioriButtonVariant.sage:
        final Color bg = Color.lerp(
          const Color(0x00000000),
          colors.leaf.withValues(alpha: isDark ? 0.24 : 0.15),
          activeT,
        )!;
        final Color fg = shioriEnsureContrast(
          isDark ? colors.ink : colors.onPrimaryContainer,
          Color.alphaBlend(bg, frameColor),
          minContrast: 4.5,
        );
        return (bg, fg, colors.gold);

      case ShioriButtonVariant.outline:
      case ShioriButtonVariant.ghost:
        final Color bg = Color.lerp(
          const Color(0x00000000),
          colors.primary.withValues(alpha: isDark ? 0.14 : 0.08),
          activeT,
        )!;
        final Color effectiveSurface = Color.alphaBlend(
          bg,
          Color.alphaBlend(frameColor, colors.background),
        );
        final Color idleFg = shioriEnsureContrast(
          colors.ink,
          effectiveSurface,
          minContrast: 4.5,
        );
        final Color activeFg = shioriEnsureContrast(
          colors.primary,
          effectiveSurface,
          minContrast: 4.5,
        );
        final Color fg = Color.lerp(idleFg, activeFg, activeT)!;
        return (bg, fg, colors.gold);
    }
  }
}

/// Paints an ornate curved Art Nouveau interior divider between joined buttons.
class _CurvedGroupDividerPainter extends CustomPainter {
  const _CurvedGroupDividerPainter({
    required this.color,
    required this.pearlColor,
  });

  final Color color;
  final Color pearlColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final double cx = size.width * 0.5;
    final double h = size.height;
    final double cy = h * 0.5;
    final double sway = math.min(2.8, size.width * 0.30);

    final Path curve = Path()
      ..moveTo(cx, 3.0)
      ..cubicTo(
        cx - sway,
        h * 0.24,
        cx + sway,
        h * 0.38,
        cx,
        cy,
      )
      ..cubicTo(
        cx - sway,
        h * 0.62,
        cx + sway,
        h * 0.76,
        cx,
        h - 3.0,
      );

    final Paint strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(curve, strokePaint);

    // Delicate central diamond bud framing the inflection point.
    final Path bud = Path()
      ..moveTo(cx, cy - 2.6)
      ..lineTo(cx + 2.0, cy)
      ..lineTo(cx, cy + 2.6)
      ..lineTo(cx - 2.0, cy)
      ..close();
    canvas.drawPath(
      bud,
      Paint()
        ..color = pearlColor
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _CurvedGroupDividerPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.pearlColor != pearlColor;
  }
}
