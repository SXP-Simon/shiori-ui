import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../theme/theme_barrel.dart';
import 'button.dart';
import 'pressable.dart';

/// A clean circular icon action button framed by a whisper-thin hairline rim.
///
/// Hovering introduces a subtle `primary` wash and gentle scale (`1.04×`).
class ShioriIconButton extends StatefulWidget {
  const ShioriIconButton({
    super.key,
    required this.glyph,
    required this.onPressed,
    this.size = 42.0,
    this.glyphSize,
    this.variant = ShioriButtonVariant.outline,
    this.tooltip,
    this.selected = false,
    this.gildedRim = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// Botanical glyph displayed at the center of the circle.
  final ShioriGlyph glyph;

  /// Activation callback. When `null`, renders in the disabled state.
  final VoidCallback? onPressed;

  /// Outer diameter in logical pixels.
  final double size;

  /// Optional explicit glyph dimension. Defaults to ~48% of [size].
  final double? glyphSize;

  /// Visual palette variant.
  final ShioriButtonVariant variant;

  /// Optional hover/focus tooltip copy and fallback accessibility label.
  final String? tooltip;

  /// Highlights the button with `colors.primaryContainer` and a soft primary rim.
  final bool selected;

  /// Whether to paint the outer hairline rim.
  final bool gildedRim;

  /// Optional accessibility label overriding [tooltip].
  final String? semanticLabel;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether to request focus automatically on mount.
  final bool autofocus;

  @override
  State<ShioriIconButton> createState() => _ShioriIconButtonState();
}

class _ShioriIconButtonState extends State<ShioriIconButton> {
  final OverlayPortalController _tooltipController = OverlayPortalController();
  final LayerLink _layerLink = LayerLink();
  bool _hovered = false;
  bool _focused = false;

  void _syncTooltip() {
    if (widget.tooltip == null || widget.tooltip!.isEmpty) return;
    final bool shouldShow =
        (_hovered || _focused) && widget.onPressed != null;
    if (shouldShow && !_tooltipController.isShowing) {
      _tooltipController.show();
    } else if (!shouldShow && _tooltipController.isShowing) {
      _tooltipController.hide();
    }
  }

  @override
  void didUpdateWidget(covariant ShioriIconButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.onPressed != null && widget.onPressed == null) {
      _hovered = false;
      _focused = false;
      if (_tooltipController.isShowing) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _tooltipController.isShowing) {
            _tooltipController.hide();
          }
        });
      }
    } else if (oldWidget.tooltip != widget.tooltip &&
        (widget.tooltip == null || widget.tooltip!.isEmpty) &&
        _tooltipController.isShowing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _tooltipController.isShowing) {
          _tooltipController.hide();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography typography = context.shioriText;
    final bool isDisabled = widget.onPressed == null;
    final double effectiveGlyphSize =
        widget.glyphSize ?? (widget.size * 0.48).clamp(14.0, 28.0);
    final bool hasOverlay = Overlay.maybeOf(context) != null;
    final bool canShowTooltip =
        hasOverlay && widget.tooltip != null && widget.tooltip!.isNotEmpty;

    Widget button = ShioriPressable(
      onPressed: widget.onPressed,
      enabled: !isDisabled,
      selected: widget.selected,
      semanticLabel: widget.semanticLabel ?? widget.tooltip,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      showFocusRing: true,
      focusRingBorderRadius: BorderRadius.circular(widget.size),
      onHoverChanged: (bool hovered) {
        _hovered = hovered;
        if (canShowTooltip) _syncTooltip();
      },
      onFocusChanged: (bool focused) {
        _focused = focused;
        if (canShowTooltip) _syncTooltip();
      },
      builder: (BuildContext context, ShioriPressableState state) {
        final double t = isDisabled ? 0.0 : state.hoverProgress;
        final _IconButtonVisuals visuals = _resolveIconButtonVisuals(
          colors: colors,
          variant: widget.variant,
          hoverProgress: t,
          selected: widget.selected,
          disabled: isDisabled,
        );

        final bool showRim =
            widget.gildedRim &&
            (widget.variant != ShioriButtonVariant.ghost ||
                widget.selected ||
                t > 0.02);

        final double glyphScale = lerpDouble(1.0, 1.04, t) ?? 1.0;

        return SizedBox.square(
          dimension: widget.size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: visuals.gradient == null ? visuals.fill : null,
              gradient: visuals.gradient,
              border: showRim
                  ? Border.all(
                      color: visuals.borderColor,
                      width: widget.selected ? 1.2 : 1.0,
                    )
                  : null,
              boxShadow: visuals.shadows,
            ),
            child: Center(
              child: Transform.scale(
                scale: glyphScale,
                child: ShioriGlyphIcon(
                  widget.glyph,
                  size: effectiveGlyphSize,
                  color: visuals.foreground,
                  accentColor: visuals.foreground.withValues(alpha: 0.80),
                  stamenColor: visuals.stamenColor,
                ),
              ),
            ),
          ),
        );
      },
    );

    if (canShowTooltip) {
      button = CompositedTransformTarget(
        link: _layerLink,
        child: OverlayPortal(
          controller: _tooltipController,
          overlayChildBuilder: (BuildContext context) {
            return CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.topCenter,
              followerAnchor: Alignment.bottomCenter,
              offset: const Offset(0.0, -8.0),
              child: IgnorePointer(
                child: _VellumTooltip(
                  text: widget.tooltip!,
                  colors: colors,
                  typography: typography,
                ),
              ),
            );
          },
          child: button,
        ),
      );
    }

    return button;
  }
}

/// A sleek floating circular or pill action button with a whisper-thin
/// `3.5px`-inset concentric inner hairline and refined floating elevation.
class ShioriFloatingSealButton extends StatelessWidget {
  const ShioriFloatingSealButton({
    super.key,
    required this.glyph,
    required this.onPressed,
    this.label,
    this.size = 56.0,
    this.variant = ShioriButtonVariant.gilded,
    this.elevation = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// Central botanical glyph rendered inside the floating button.
  final ShioriGlyph glyph;

  /// Activation callback. When `null`, renders in the disabled state.
  final VoidCallback? onPressed;

  /// Optional serif label turning the button into an extended floating capsule.
  final String? label;

  /// Button diameter (or overall height when [label] is supplied).
  final double size;

  /// Visual palette variant. Defaults to [ShioriButtonVariant.gilded].
  final ShioriButtonVariant variant;

  /// Whether to render floating elevation shadows and subtle ambient glow.
  final bool elevation;

  /// Optional accessibility label overriding [label].
  final String? semanticLabel;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether to request focus automatically on mount.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography typography = context.shioriText;
    final bool isDisabled = onPressed == null;
    final bool isExtended = label != null && label!.isNotEmpty;

    return ShioriPressable(
      onPressed: onPressed,
      enabled: !isDisabled,
      semanticLabel: semanticLabel ?? label,
      focusNode: focusNode,
      autofocus: autofocus,
      showFocusRing: true,
      focusRingBorderRadius: isExtended
          ? ShioriRadius.pillBorder
          : BorderRadius.circular(size),
      focusRingPadding: 4.0,
      builder: (BuildContext context, ShioriPressableState state) {
        final double t = isDisabled ? 0.0 : state.hoverProgress;
        final _SealPalette palette = _resolveSealPalette(
          colors: colors,
          variant: variant,
          hoverProgress: t,
          disabled: isDisabled,
        );

        final double glyphSize = (size * (isExtended ? 0.36 : 0.42))
            .clamp(16.0, 28.0);
        final double glyphScale = lerpDouble(1.0, 1.04, t) ?? 1.0;

        final List<BoxShadow> shadows = elevation && !isDisabled
            ? <BoxShadow>[
                ...ShioriShadows.floatingConservatory(colors),
                if (palette.auraColor.a > 0.0)
                  BoxShadow(
                    color: palette.auraColor.withValues(
                      alpha: (palette.auraColor.a * lerpDouble(0.65, 1.0, t)!)
                          .clamp(0.0, 1.0),
                    ),
                    blurRadius: lerpDouble(16.0, 24.0, t)!,
                    offset: Offset(0.0, lerpDouble(4.0, 6.0, t)!),
                  ),
              ]
            : const <BoxShadow>[];

        final Widget iconWidget = Transform.scale(
          scale: glyphScale,
          child: ShioriGlyphIcon(
            glyph,
            size: glyphSize,
            color: palette.foreground,
            accentColor: palette.foreground.withValues(alpha: 0.84),
            stamenColor: palette.stamenColor,
          ),
        );

        final Widget content;
        if (!isExtended) {
          content = Center(child: iconWidget);
        } else {
          final TextStyle textStyle = typography.label.copyWith(
            fontSize: (size * 0.255).clamp(13.0, 16.0),
            letterSpacing: 1.45,
            height: 1.15,
            color: palette.foreground,
          );
          content = Padding(
            padding: EdgeInsets.symmetric(horizontal: size * 0.40),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                iconWidget,
                SizedBox(width: size * 0.18),
                Flexible(
                  child: Text(
                    label!,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle,
                  ),
                ),
              ],
            ),
          );
        }

        final BoxDecoration decoration = BoxDecoration(
          shape: isExtended ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: isExtended ? ShioriRadius.pillBorder : null,
          gradient: isDisabled
              ? null
              : LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[palette.highlight, palette.mid, palette.deep],
                  stops: const <double>[0.0, 0.50, 1.0],
                ),
          color: isDisabled ? palette.mid : null,
          border: Border.all(
            color: palette.rimColor,
            width: 1.0,
          ),
          boxShadow: shadows,
        );

        return SizedBox(
          width: isExtended ? null : size,
          height: size,
          child: DecoratedBox(
            decoration: decoration,
            child: CustomPaint(
              foregroundPainter: _InsetHairlinePainter(
                isCircle: !isExtended,
                color: palette.foreground.withValues(
                  alpha: isDisabled ? 0.12 : 0.18,
                ),
                topSheenAlpha: isDisabled ? 0.0 : palette.topSheenAlpha,
              ),
              child: content,
            ),
          ),
        );
      },
    );
  }
}

@immutable
class _IconButtonVisuals {
  const _IconButtonVisuals({
    required this.fill,
    required this.gradient,
    required this.foreground,
    required this.stamenColor,
    required this.borderColor,
    required this.shadows,
  });

  final Color? fill;
  final Gradient? gradient;
  final Color foreground;
  final Color stamenColor;
  final Color borderColor;
  final List<BoxShadow> shadows;
}

_IconButtonVisuals _resolveIconButtonVisuals({
  required ShioriColorScheme colors,
  required ShioriButtonVariant variant,
  required double hoverProgress,
  required bool selected,
  required bool disabled,
}) {
  final bool isDark = colors.isDark;
  final double glowFactor = selected
      ? lerpDouble(0.75, 1.15, hoverProgress)!
      : hoverProgress;

  if (disabled) {
    final Color mutedInk = colors.inkSubtle.withValues(alpha: 0.62);
    return _IconButtonVisuals(
      fill: variant == ShioriButtonVariant.ghost
          ? const Color(0x00000000)
          : colors.surfaceAlcove.withValues(alpha: 0.65),
      gradient: null,
      foreground: mutedInk,
      stamenColor: mutedInk,
      borderColor: variant == ShioriButtonVariant.ghost
          ? const Color(0x00000000)
          : colors.inkSubtle.withValues(alpha: 0.26),
      shadows: const <BoxShadow>[],
    );
  }

  switch (variant) {
    case ShioriButtonVariant.primary:
      final double activeT = selected
          ? math.max(0.80, hoverProgress)
          : hoverProgress;
      final Color top = Color.lerp(
        colors.primary,
        const Color(0xFFFFFFFF),
        isDark
            ? lerpDouble(0.08, 0.15, activeT)!
            : lerpDouble(0.10, 0.16, activeT)!,
      )!;
      final Color bottom = Color.lerp(
        colors.primary,
        const Color(0xFFFFFFFF),
        0.04 * activeT,
      )!;
      final Color fg = shioriEnsureContrast(
        colors.onPrimary,
        colors.primary,
        minContrast: 4.5,
      );
      return _IconButtonVisuals(
        fill: null,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[top, bottom],
        ),
        foreground: fg,
        stamenColor: fg,
        borderColor: Color.lerp(
          colors.primary,
          const Color(0xFFFFFFFF),
          lerpDouble(0.10, 0.18, activeT)!,
        )!,
        shadows: <BoxShadow>[
          BoxShadow(
            color: colors.auraForest,
            blurRadius: 8.0,
            offset: const Offset(0.0, 2.0),
          ),
          BoxShadow(
            color: colors.primary.withValues(
              alpha: (isDark ? 0.24 : 0.16) * lerpDouble(0.85, 1.25, activeT)!,
            ),
            blurRadius: lerpDouble(14.0, 20.0, activeT)!,
            offset: const Offset(0.0, 3.0),
          ),
        ],
      );

    case ShioriButtonVariant.gilded:
      final Color top = isDark
          ? Color.lerp(
              colors.gold,
              const Color(0xFFFFFFFF),
              lerpDouble(0.10, 0.18, glowFactor.clamp(0.0, 1.0))!,
            )!
          : Color.lerp(
              colors.gold,
              colors.surfaceElevated,
              lerpDouble(0.28, 0.38, glowFactor.clamp(0.0, 1.0))!,
            )!;
      final Color bottom = isDark
          ? Color.lerp(colors.gold, colors.surfaceElevated, 0.14)!
          : Color.lerp(colors.gold, const Color(0xFF000000), 0.03)!;
      final Color fg = shioriEnsureContrast(
        colors.onGold,
        colors.gold,
        minContrast: 4.5,
      );
      return _IconButtonVisuals(
        fill: null,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[top, colors.gold, bottom],
        ),
        foreground: fg,
        stamenColor: fg,
        borderColor: Color.lerp(
          colors.gold,
          colors.surfaceElevated,
          isDark ? 0.20 : 0.36,
        )!,
        shadows: <BoxShadow>[
          ...ShioriShadows.softForest(colors),
          BoxShadow(
            color: colors.gold.withValues(
              alpha: lerpDouble(0.10, 0.18, glowFactor.clamp(0.0, 1.2))!,
            ),
            blurRadius: lerpDouble(10.0, 16.0, glowFactor.clamp(0.0, 1.2))!,
          ),
        ],
      );

    case ShioriButtonVariant.wisteria:
      final Color top = Color.lerp(
        colors.wisteria,
        const Color(0xFFFFFFFF),
        lerpDouble(0.12, 0.22, glowFactor.clamp(0.0, 1.0))!,
      )!;
      final Color bottom = Color.lerp(
        colors.wisteria,
        const Color(0xFFFFFFFF),
        hoverProgress * 0.05,
      )!;
      final Color fg = shioriEnsureContrast(
        colors.onWisteria,
        colors.wisteria,
        minContrast: 4.5,
      );
      return _IconButtonVisuals(
        fill: null,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[top, bottom],
        ),
        foreground: fg,
        stamenColor: fg,
        borderColor: Color.lerp(
          colors.wisteria,
          const Color(0xFFFFFFFF),
          lerpDouble(0.14, 0.24, glowFactor.clamp(0.0, 1.0))!,
        )!,
        shadows: ShioriShadows.lerpList(
          ShioriShadows.softForest(colors),
          ShioriShadows.wisteriaBloom(colors, intensity: 0.95),
          glowFactor.clamp(0.0, 1.2),
        ),
      );

    case ShioriButtonVariant.sage:
      final double activeT = selected
          ? math.max(0.70, hoverProgress)
          : hoverProgress;
      final Color baseBg = Color.lerp(
        colors.leafContainer,
        colors.primaryContainer,
        0.35,
      )!;
      final Color fill = Color.lerp(
        baseBg,
        colors.leaf,
        activeT * (isDark ? 0.22 : 0.14),
      )!;
      final Color fg = shioriEnsureContrast(
        isDark ? colors.ink : colors.onPrimaryContainer,
        fill,
        minContrast: 4.5,
      );
      return _IconButtonVisuals(
        fill: fill,
        gradient: null,
        foreground: fg,
        stamenColor: fg,
        borderColor: Color.lerp(
          colors.borderVine,
          colors.leaf.withValues(alpha: 0.50),
          activeT,
        )!,
        shadows: ShioriShadows.lerpList(
          ShioriShadows.softForest(colors),
          <BoxShadow>[
            ...ShioriShadows.softForest(colors),
            BoxShadow(
              color: colors.leaf.withValues(alpha: isDark ? 0.20 : 0.14),
              blurRadius: 14.0,
            ),
          ],
          activeT,
        ),
      );

    case ShioriButtonVariant.outline:
      final Color baseFill = selected
          ? colors.primaryContainer
          : colors.surfaceElevated;
      final Color fill = Color.alphaBlend(
        colors.primary.withValues(alpha: 0.07 * hoverProgress),
        baseFill,
      );
      final Color idleFg = selected
          ? shioriEnsureContrast(colors.primary, baseFill, minContrast: 4.5)
          : shioriEnsureContrast(colors.ink, baseFill, minContrast: 4.5);
      final Color hoverFg = shioriEnsureContrast(
        colors.primary,
        fill,
        minContrast: 4.5,
      );
      final Color fg = Color.lerp(idleFg, hoverFg, hoverProgress)!;
      final Color idleBorder = selected
          ? colors.primary.withValues(alpha: 0.45)
          : colors.borderGold;
      final Color hoverBorder = colors.primary.withValues(
        alpha: selected ? 0.55 : 0.42,
      );
      return _IconButtonVisuals(
        fill: fill,
        gradient: null,
        foreground: fg,
        stamenColor: fg,
        borderColor: Color.lerp(idleBorder, hoverBorder, hoverProgress)!,
        shadows: const <BoxShadow>[],
      );

    case ShioriButtonVariant.ghost:
      final double activeT = selected
          ? math.max(0.75, hoverProgress)
          : hoverProgress;
      final Color fill = activeT > 0.01
          ? (selected
                ? colors.primaryContainer
                : colors.primary.withValues(alpha: 0.07 * activeT))
          : const Color(0x00000000);
      final Color fg = Color.lerp(
        shioriEnsureContrast(colors.ink, colors.background, minContrast: 4.5),
        shioriEnsureContrast(
          colors.primary,
          colors.background,
          minContrast: 4.5,
        ),
        activeT,
      )!;
      return _IconButtonVisuals(
        fill: fill,
        gradient: null,
        foreground: fg,
        stamenColor: fg,
        borderColor: colors.primary.withValues(
          alpha: (selected ? 0.42 : 0.30) * activeT,
        ),
        shadows: const <BoxShadow>[],
      );
  }
}

class _VellumTooltip extends StatelessWidget {
  const _VellumTooltip({
    required this.text,
    required this.colors,
    required this.typography,
  });

  final String text;
  final ShioriColorScheme colors;
  final ShioriTypography typography;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: ShioriRadius.seedBorder,
        border: Border.all(color: colors.borderGold, width: 1.0),
        boxShadow: ShioriShadows.softForest(colors),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11.0, vertical: 6.0),
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: typography.captionItalic.copyWith(
            fontSize: 12.5,
            fontStyle: FontStyle.normal,
            color: colors.ink,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

@immutable
class _SealPalette {
  const _SealPalette({
    required this.highlight,
    required this.mid,
    required this.deep,
    required this.foreground,
    required this.stamenColor,
    required this.rimColor,
    required this.auraColor,
    required this.topSheenAlpha,
  });

  final Color highlight;
  final Color mid;
  final Color deep;
  final Color foreground;
  final Color stamenColor;
  final Color rimColor;
  final Color auraColor;
  final double topSheenAlpha;
}

_SealPalette _resolveSealPalette({
  required ShioriColorScheme colors,
  required ShioriButtonVariant variant,
  required double hoverProgress,
  required bool disabled,
}) {
  final bool isDark = colors.isDark;
  if (disabled) {
    final Color dryClay = Color.lerp(
      colors.surfaceAlcove,
      colors.inkMuted,
      0.14,
    )!;
    final Color mutedInk = colors.inkSubtle.withValues(alpha: 0.62);
    return _SealPalette(
      highlight: dryClay,
      mid: dryClay,
      deep: dryClay,
      foreground: mutedInk,
      stamenColor: mutedInk,
      rimColor: colors.inkSubtle.withValues(alpha: 0.28),
      auraColor: const Color(0x00000000),
      topSheenAlpha: 0.0,
    );
  }

  final Color baseMid;
  final Color baseInk;
  final Color baseRim;
  final Color baseAura;
  final Color highlight;
  final Color deep;
  final double topSheen;

  switch (variant) {
    case ShioriButtonVariant.gilded:
      baseMid = isDark
          ? colors.gold
          : Color.lerp(
              colors.gold,
              colors.surfaceElevated,
              lerpDouble(0.08, 0.14, hoverProgress)!,
            )!;
      baseInk = colors.onGold;
      highlight = isDark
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
      deep = isDark
          ? Color.lerp(colors.gold, colors.surfaceElevated, 0.14)!
          : Color.lerp(colors.gold, const Color(0xFF000000), 0.04)!;
      baseRim = Color.lerp(
        colors.gold,
        colors.surfaceElevated,
        isDark ? 0.20 : 0.38,
      )!;
      baseAura = colors.gold.withValues(alpha: isDark ? 0.20 : 0.14);
      topSheen = 0.18;
    case ShioriButtonVariant.primary:
      baseMid = Color.lerp(
        colors.primary,
        const Color(0xFFFFFFFF),
        0.04 * hoverProgress,
      )!;
      baseInk = colors.onPrimary;
      highlight = Color.lerp(
        colors.primary,
        const Color(0xFFFFFFFF),
        isDark
            ? lerpDouble(0.08, 0.15, hoverProgress)!
            : lerpDouble(0.10, 0.16, hoverProgress)!,
      )!;
      deep = colors.primary;
      baseRim = Color.lerp(
        baseMid,
        const Color(0xFFFFFFFF),
        isDark ? 0.14 : 0.10,
      )!;
      baseAura = colors.primary.withValues(alpha: isDark ? 0.28 : 0.20);
      topSheen = 0.22;
    case ShioriButtonVariant.wisteria:
      baseMid = colors.wisteria;
      baseInk = colors.onWisteria;
      highlight = Color.lerp(
        baseMid,
        const Color(0xFFFFFFFF),
        lerpDouble(0.12, 0.22, hoverProgress)!,
      )!;
      deep = Color.lerp(baseMid, const Color(0xFF000000), 0.04)!;
      baseRim = Color.lerp(baseMid, const Color(0xFFFFFFFF), 0.18)!;
      baseAura = colors.wisteria.withValues(alpha: 0.24);
      topSheen = 0.18;
    case ShioriButtonVariant.sage:
      baseMid = Color.lerp(
        colors.leafContainer,
        colors.primaryContainer,
        0.35,
      )!;
      baseInk = isDark ? colors.ink : colors.onPrimaryContainer;
      highlight = Color.lerp(
        baseMid,
        const Color(0xFFFFFFFF),
        lerpDouble(0.16, 0.26, hoverProgress)!,
      )!;
      deep = Color.lerp(
        baseMid,
        colors.leaf,
        isDark ? 0.20 : 0.12,
      )!;
      baseRim = colors.borderVine;
      baseAura = colors.leaf.withValues(alpha: 0.18);
      topSheen = 0.10;
    case ShioriButtonVariant.outline:
    case ShioriButtonVariant.ghost:
      baseMid = colors.surfaceElevated;
      baseInk = Color.lerp(colors.ink, colors.primary, hoverProgress)!;
      highlight = colors.surfaceElevated;
      deep = Color.lerp(
        colors.surfaceElevated,
        colors.surfaceAlcove,
        isDark ? 0.18 : 0.25,
      )!;
      baseRim = Color.lerp(
        colors.borderGold,
        colors.primary.withValues(alpha: 0.45),
        hoverProgress,
      )!;
      baseAura = colors.primary.withValues(alpha: 0.14);
      topSheen = 0.0;
  }

  final Color fg = shioriEnsureContrast(baseInk, baseMid, minContrast: 4.5);

  return _SealPalette(
    highlight: highlight,
    mid: baseMid,
    deep: deep,
    foreground: fg,
    stamenColor: fg,
    rimColor: baseRim,
    auraColor: baseAura,
    topSheenAlpha: topSheen,
  );
}

/// Paints a whisper-thin `3.5px`-inset concentric inner hairline plus an
/// optional subtle top specular sheen.
class _InsetHairlinePainter extends CustomPainter {
  const _InsetHairlinePainter({
    required this.isCircle,
    required this.color,
    required this.topSheenAlpha,
  });

  final bool isCircle;
  final Color color;
  final double topSheenAlpha;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Rect bounds = Offset.zero & size;

    if (topSheenAlpha > 0.0) {
      final Paint sheenPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            const Color(0xFFFFFFFF).withValues(alpha: topSheenAlpha),
            const Color(0xFFFFFFFF).withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.45],
        ).createShader(bounds);

      if (isCircle) {
        canvas.drawCircle(
          bounds.center,
          size.shortestSide * 0.5 - 1.0,
          sheenPaint,
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            bounds.deflate(1.0),
            Radius.circular(size.height * 0.5),
          ),
          sheenPaint,
        );
      }
    }

    final Paint hairline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    if (isCircle) {
      final double innerRadius = size.shortestSide * 0.5 - 3.5;
      if (innerRadius > 1.0) {
        canvas.drawCircle(bounds.center, innerRadius, hairline);
      }
    } else {
      final Rect innerRect = bounds.deflate(3.5);
      if (innerRect.width > 2.0 && innerRect.height > 2.0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            innerRect,
            Radius.circular(innerRect.height * 0.5),
          ),
          hairline,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _InsetHairlinePainter oldDelegate) {
    return oldDelegate.isCircle != isCircle ||
        oldDelegate.color != color ||
        oldDelegate.topSheenAlpha != topSheenAlpha;
  }
}
