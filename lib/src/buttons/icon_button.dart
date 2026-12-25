import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';
import 'button.dart';
import 'pressable.dart';

/// A circular Art Nouveau gilded medallion or leaf-seal icon action button.
///
/// Hovering blooms a soft luminous aura and gently scales (`1.06×`) and tilts
/// the centered botanical glyph.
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

  /// Botanical glyph displayed at the center of the medallion.
  final ShioriGlyph glyph;

  /// Activation callback. When `null`, renders in the withered disabled state.
  final VoidCallback? onPressed;

  /// Outer diameter in logical pixels.
  final double size;

  /// Optional explicit glyph dimension. Defaults to ~48% of [size].
  final double? glyphSize;

  /// Visual palette variant.
  final ShioriButtonVariant variant;

  /// Optional hover/focus tooltip copy and fallback accessibility label.
  final String? tooltip;

  /// Highlights the medallion with an intensified gilded ring and luminous wash.
  final bool selected;

  /// Whether to paint the concentric gilded medallion rim hairline.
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
        final _MedallionVisuals visuals = _resolveMedallionVisuals(
          colors: colors,
          variant: widget.variant,
          hoverProgress: t,
          selected: widget.selected,
          disabled: isDisabled,
        );

        final double glyphScale = lerpDouble(1.0, 1.06, t) ?? 1.0;
        final double glyphAngle = ShioriMotion.vineHoverAngle * t;

        return SizedBox.square(
          dimension: widget.size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: visuals.gradient == null ? visuals.fill : null,
              gradient: visuals.gradient,
              boxShadow: visuals.shadows,
            ),
            child: CustomPaint(
              painter: _MedallionRimPainter(
                outerColor: visuals.borderColor,
                innerColor: visuals.innerBorderColor,
                showRim:
                    widget.gildedRim &&
                    (widget.variant != ShioriButtonVariant.ghost ||
                        widget.selected ||
                        t > 0.02),
                rimWidth: widget.selected ? 1.25 : 1.0,
                doubleLine: false,
              ),
              child: Center(
                child: Transform.rotate(
                  angle: glyphAngle,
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

/// An ornate floating wax-seal / scalloped rosette action button with pearl
/// ring dots, metallic sheen, and warm floating aura.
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

  /// Central botanical glyph pressed into the wax seal.
  final ShioriGlyph glyph;

  /// Activation callback. When `null`, renders a dry withered seal.
  final VoidCallback? onPressed;

  /// Optional serif label turning the seal into an extended floating rosette pill.
  final String? label;

  /// Seal diameter (or overall height when [label] is supplied).
  final double size;

  /// Visual palette variant. Defaults to [ShioriButtonVariant.gilded].
  final ShioriButtonVariant variant;

  /// Whether to render the warm floating conservatory elevation shadow & aura.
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
      focusRingPadding: 4.5,
      builder: (BuildContext context, ShioriPressableState state) {
        final double t = isDisabled ? 0.0 : state.hoverProgress;
        final _SealPalette palette = _resolveSealPalette(
          colors: colors,
          variant: variant,
          hoverProgress: t,
          disabled: isDisabled,
        );

        final double glyphSize = (size * (isExtended ? 0.40 : 0.44))
            .clamp(16.0, 30.0);
        final double glyphScale = lerpDouble(1.0, 1.06, t) ?? 1.0;
        final double glyphAngle = ShioriMotion.vineHoverAngle * t;

        if (!isExtended) {
          return SizedBox.square(
            dimension: size,
            child: CustomPaint(
              painter: _WaxSealPainter(
                palette: palette,
                auraColor: colors.auraGold,
                forestShadow: colors.auraForest,
                elevation: elevation && !isDisabled,
                hoverProgress: t,
                disabled: isDisabled,
              ),
              child: Center(
                child: Transform.rotate(
                  angle: glyphAngle,
                  child: Transform.scale(
                    scale: glyphScale,
                    child: ShioriGlyphIcon(
                      glyph,
                      size: glyphSize,
                      color: palette.foreground,
                      accentColor: palette.foreground.withValues(alpha: 0.84),
                      stamenColor: palette.stamenColor,
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        // Extended floating wax-seal pill with miniature scalloped medallion.
        final List<BoxShadow> pillShadows = elevation && !isDisabled
            ? <BoxShadow>[
                ...ShioriShadows.floatingConservatory(colors),
                BoxShadow(
                  color: palette.auraColor.withValues(
                    alpha: (palette.auraColor.a * lerpDouble(0.50, 1.0, t)!)
                        .clamp(0.0, 1.0),
                  ),
                  blurRadius: lerpDouble(16.0, 26.0, t)!,
                ),
              ]
            : const <BoxShadow>[];

        final double rosetteSize = size * 0.78;
        final TextStyle textStyle = typography.label.copyWith(
          fontSize: (size * 0.255).clamp(13.0, 16.0),
          letterSpacing: 1.5,
          height: 1.15,
          color: palette.foreground,
        );

        return SizedBox(
          height: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: ShioriRadius.pillBorder,
              gradient: isDisabled
                  ? null
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        palette.highlight,
                        palette.mid,
                        palette.deep,
                      ],
                    ),
              color: isDisabled ? palette.mid : null,
              border: Border.all(
                color: palette.rimColor,
                width: 1.25,
              ),
              boxShadow: pillShadows,
            ),
            child: CustomPaint(
              painter: _ExtendedSealRimPainter(
                pearlColor: palette.pearlColor,
                rimColor: palette.innerRingColor,
                disabled: isDisabled,
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  left: (size - rosetteSize) * 0.52,
                  right: size * 0.42,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    SizedBox.square(
                      dimension: rosetteSize,
                      child: CustomPaint(
                        painter: _WaxSealPainter(
                          palette: palette,
                          auraColor: colors.auraGold,
                          forestShadow: colors.auraForest,
                          elevation: false,
                          hoverProgress: t,
                          disabled: isDisabled,
                          drawPearlRing: true,
                          lobeCount: 10,
                        ),
                        child: Center(
                          child: Transform.rotate(
                            angle: glyphAngle,
                            child: Transform.scale(
                              scale: glyphScale,
                              child: ShioriGlyphIcon(
                                glyph,
                                size: glyphSize,
                                color: palette.foreground,
                                accentColor: palette.foreground.withValues(
                                  alpha: 0.85,
                                ),
                                stamenColor: palette.stamenColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: size * 0.22),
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
              ),
            ),
          ),
        );
      },
    );
  }
}

@immutable
class _MedallionVisuals {
  const _MedallionVisuals({
    required this.fill,
    required this.gradient,
    required this.foreground,
    required this.stamenColor,
    required this.borderColor,
    required this.innerBorderColor,
    required this.shadows,
  });

  final Color? fill;
  final Gradient? gradient;
  final Color foreground;
  final Color stamenColor;
  final Color borderColor;
  final Color innerBorderColor;
  final List<BoxShadow> shadows;
}

_MedallionVisuals _resolveMedallionVisuals({
  required ShioriColorScheme colors,
  required ShioriButtonVariant variant,
  required double hoverProgress,
  required bool selected,
  required bool disabled,
}) {
  final bool isDark = colors.isDark;
  final double glowFactor = selected
      ? lerpDouble(0.75, 1.25, hoverProgress)!
      : hoverProgress;

  if (disabled) {
    final Color mutedInk = colors.inkSubtle.withValues(alpha: 0.62);
    return _MedallionVisuals(
      fill: variant == ShioriButtonVariant.ghost
          ? const Color(0x00000000)
          : colors.surfaceAlcove.withValues(alpha: 0.65),
      gradient: null,
      foreground: mutedInk,
      stamenColor: mutedInk,
      borderColor: variant == ShioriButtonVariant.ghost
          ? const Color(0x00000000)
          : colors.inkSubtle.withValues(alpha: 0.26),
      innerBorderColor: const Color(0x00000000),
      shadows: const <BoxShadow>[],
    );
  }

  switch (variant) {
    case ShioriButtonVariant.primary:
      final double activeT = selected
          ? math.max(0.85, hoverProgress)
          : hoverProgress;
      final Color hoverBlend = Color.lerp(colors.primary, colors.leaf, 0.25)!;
      final Color hoverBg = Color.lerp(
        hoverBlend,
        const Color(0xFFFFFFFF),
        isDark ? 0.12 : 0.04,
      )!;
      final Color bg = Color.lerp(colors.primary, hoverBg, activeT)!;
      final Color fg = shioriEnsureContrast(
        colors.onPrimary,
        colors.primary,
        minContrast: 4.5,
      );
      return _MedallionVisuals(
        fill: bg,
        gradient: null,
        foreground: fg,
        stamenColor: Color.lerp(fg, colors.gold, 0.35 * activeT)!,
        borderColor: Color.lerp(
          bg,
          const Color(0xFFFFFFFF),
          lerpDouble(0.16, 0.28, activeT)!,
        )!,
        innerBorderColor: const Color(0x00000000),
        shadows: ShioriShadows.lerpList(
          ShioriShadows.softForest(colors),
          <BoxShadow>[
            ...ShioriShadows.softForest(colors),
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.30),
              blurRadius: 18.0,
            ),
          ],
          glowFactor.clamp(0.0, 1.2),
        ),
      );

    case ShioriButtonVariant.gilded:
      final Color top = Color.lerp(
        colors.gold,
        const Color(0xFFFFF8E5),
        lerpDouble(0.36, 0.52, glowFactor.clamp(0.0, 1.0))!,
      )!;
      final Color bottom = Color.lerp(
        colors.gold,
        const Color(0xFFF5A623),
        isDark ? 0.12 : 0.08,
      )!;
      final Color fg = shioriEnsureContrast(
        colors.onGold,
        colors.gold,
        minContrast: 4.5,
      );
      return _MedallionVisuals(
        fill: null,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[top, colors.gold, bottom],
        ),
        foreground: fg,
        stamenColor: fg,
        borderColor: Color.lerp(colors.gold, const Color(0xFFFFF8E5), 0.38)!,
        innerBorderColor: top.withValues(alpha: 0.55),
        shadows: <BoxShadow>[
          ...ShioriShadows.softForest(colors),
          BoxShadow(
            color: colors.gold.withValues(
              alpha: lerpDouble(0.18, 0.32, glowFactor.clamp(0.0, 1.2))!,
            ),
            blurRadius: lerpDouble(14.0, 22.0, glowFactor.clamp(0.0, 1.2))!,
          ),
        ],
      );

    case ShioriButtonVariant.wisteria:
      final Color top = Color.lerp(
        colors.wisteria,
        const Color(0xFFFFFFFF),
        lerpDouble(0.14, 0.26, glowFactor.clamp(0.0, 1.0))!,
      )!;
      final Color bottom = Color.lerp(
        colors.wisteria,
        const Color(0xFFFFFFFF),
        hoverProgress * 0.06,
      )!;
      final Color fg = shioriEnsureContrast(
        colors.onWisteria,
        colors.wisteria,
        minContrast: 4.5,
      );
      return _MedallionVisuals(
        fill: null,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[top, bottom],
        ),
        foreground: fg,
        stamenColor: colors.gold,
        borderColor: Color.lerp(
          colors.wisteria,
          const Color(0xFFFFFFFF),
          lerpDouble(0.20, 0.34, glowFactor.clamp(0.0, 1.0))!,
        )!,
        innerBorderColor: const Color(0x00000000),
        shadows: ShioriShadows.lerpList(
          ShioriShadows.softForest(colors),
          ShioriShadows.wisteriaBloom(colors, intensity: 1.05),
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
        activeT * (isDark ? 0.26 : 0.16),
      )!;
      final Color fg = shioriEnsureContrast(
        isDark ? colors.ink : colors.onPrimaryContainer,
        fill,
        minContrast: 4.5,
      );
      return _MedallionVisuals(
        fill: fill,
        gradient: null,
        foreground: fg,
        stamenColor: colors.gold,
        borderColor: Color.lerp(
          colors.borderVine,
          colors.leaf.withValues(alpha: 0.55),
          activeT,
        )!,
        innerBorderColor: const Color(0x00000000),
        shadows: ShioriShadows.lerpList(
          ShioriShadows.softForest(colors),
          <BoxShadow>[
            ...ShioriShadows.softForest(colors),
            BoxShadow(
              color: colors.leaf.withValues(alpha: isDark ? 0.24 : 0.18),
              blurRadius: 16.0,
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
        colors.primary.withValues(alpha: 0.10 * hoverProgress),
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
        alpha: selected ? 0.60 : 0.35,
      );
      final double glowStrength = selected
          ? lerpDouble(0.55, 1.0, hoverProgress)!
          : hoverProgress;
      return _MedallionVisuals(
        fill: fill,
        gradient: null,
        foreground: fg,
        stamenColor: colors.gold,
        borderColor: Color.lerp(idleBorder, hoverBorder, hoverProgress)!,
        innerBorderColor: const Color(0x00000000),
        shadows: glowStrength > 0.01
            ? <BoxShadow>[
                BoxShadow(
                  color: colors.primary.withValues(
                    alpha: (isDark ? 0.22 : 0.14) * glowStrength,
                  ),
                  blurRadius: 14.0 * glowStrength,
                ),
              ]
            : const <BoxShadow>[],
      );

    case ShioriButtonVariant.ghost:
      final double activeT = selected
          ? math.max(0.75, hoverProgress)
          : hoverProgress;
      final Color fill = activeT > 0.01
          ? (selected
                ? colors.primaryContainer.withValues(alpha: 0.90)
                : colors.primary.withValues(alpha: 0.10 * activeT))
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
      return _MedallionVisuals(
        fill: fill,
        gradient: null,
        foreground: fg,
        stamenColor: colors.gold,
        borderColor: colors.primary.withValues(
          alpha: (selected ? 0.45 : 0.35) * activeT,
        ),
        innerBorderColor: const Color(0x00000000),
        shadows: activeT > 0.01
            ? <BoxShadow>[
                BoxShadow(
                  color: colors.primary.withValues(
                    alpha: (isDark ? 0.18 : 0.12) * activeT,
                  ),
                  blurRadius: 12.0 * activeT,
                ),
              ]
            : const <BoxShadow>[],
      );
  }
}

class _MedallionRimPainter extends CustomPainter {
  const _MedallionRimPainter({
    required this.outerColor,
    required this.innerColor,
    required this.showRim,
    required this.rimWidth,
    required this.doubleLine,
  });

  final Color outerColor;
  final Color innerColor;
  final bool showRim;
  final double rimWidth;
  final bool doubleLine;

  @override
  void paint(Canvas canvas, Size size) {
    if (!showRim || size.isEmpty) return;
    final Offset center = size.center(Offset.zero);
    final double radius = size.shortestSide * 0.5;

    final Paint outerPaint = Paint()
      ..color = outerColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = rimWidth;
    canvas.drawCircle(center, radius - rimWidth * 0.5, outerPaint);

    if (doubleLine && innerColor.a > 0.01) {
      final Paint innerPaint = Paint()
        ..color = innerColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.65;
      canvas.drawCircle(center, radius - rimWidth - 2.4, innerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MedallionRimPainter oldDelegate) {
    return oldDelegate.outerColor != outerColor ||
        oldDelegate.innerColor != innerColor ||
        oldDelegate.showRim != showRim ||
        oldDelegate.rimWidth != rimWidth ||
        oldDelegate.doubleLine != doubleLine;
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
      decoration: ShapeDecoration(
        color: colors.surfaceElevated,
        shape: ShioriWhiplashBorder(
          borderRadius: ShioriRadius.seedBorder,
          side: BorderSide(color: colors.borderGold, width: 1.0),
          doubleRule: false,
          cornerCurls: false,
        ),
        shadows: ShioriShadows.softForest(colors),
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
    required this.innerRingColor,
    required this.pearlColor,
    required this.auraColor,
  });

  final Color highlight;
  final Color mid;
  final Color deep;
  final Color foreground;
  final Color stamenColor;
  final Color rimColor;
  final Color innerRingColor;
  final Color pearlColor;
  final Color auraColor;
}

Color _luminousJewelDepth(Color base, double darkenAmount) {
  final HSLColor hsl = HSLColor.fromColor(base);
  return hsl
      .withLightness((hsl.lightness - darkenAmount).clamp(0.08, 0.92))
      .withSaturation((hsl.saturation + 0.04).clamp(0.0, 1.0))
      .toColor();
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
      0.16,
    )!;
    final Color mutedInk = colors.inkSubtle.withValues(alpha: 0.62);
    return _SealPalette(
      highlight: dryClay,
      mid: dryClay,
      deep: dryClay,
      foreground: mutedInk,
      stamenColor: mutedInk,
      rimColor: colors.inkSubtle.withValues(alpha: 0.28),
      innerRingColor: colors.inkSubtle.withValues(alpha: 0.18),
      pearlColor: colors.inkSubtle.withValues(alpha: 0.28),
      auraColor: const Color(0x00000000),
    );
  }

  final Color baseMid;
  final Color baseInk;
  final Color baseStamen;
  final Color baseRim;
  final Color baseAura;
  final Color highlight;
  final Color deep;
  final Color pearl;

  switch (variant) {
    case ShioriButtonVariant.gilded:
      baseMid = colors.gold;
      baseInk = colors.onGold;
      baseStamen = colors.onGold;
      highlight = Color.lerp(
        colors.gold,
        const Color(0xFFFFF8E5),
        lerpDouble(0.36, 0.50, hoverProgress)!,
      )!;
      deep = Color.lerp(
        colors.gold,
        const Color(0xFFF5A623),
        isDark ? 0.14 : 0.10,
      )!;
      baseRim = Color.lerp(colors.gold, const Color(0xFFFFF8E5), 0.44)!;
      baseAura = colors.gold.withValues(alpha: 0.34);
      pearl = const Color(0xFFFFFDF7).withValues(alpha: 0.90);
    case ShioriButtonVariant.primary:
      final Color hoverBlend = Color.lerp(colors.primary, colors.leaf, 0.25)!;
      baseMid = Color.lerp(colors.primary, hoverBlend, hoverProgress)!;
      baseInk = colors.onPrimary;
      baseStamen = Color.lerp(colors.onPrimary, colors.gold, 0.40 * hoverProgress)!;
      highlight = Color.lerp(
        baseMid,
        const Color(0xFFFFFFFF),
        lerpDouble(0.22, 0.34, hoverProgress)!,
      )!;
      deep = _luminousJewelDepth(baseMid, isDark ? 0.06 : 0.05);
      baseRim = Color.lerp(baseMid, const Color(0xFFFFFFFF), 0.28)!;
      baseAura = colors.primary.withValues(alpha: 0.34);
      pearl = const Color(0xFFFFFFFF).withValues(alpha: 0.86);
    case ShioriButtonVariant.wisteria:
      baseMid = colors.wisteria;
      baseInk = colors.onWisteria;
      baseStamen = colors.gold;
      highlight = Color.lerp(
        baseMid,
        const Color(0xFFFFFFFF),
        lerpDouble(0.22, 0.34, hoverProgress)!,
      )!;
      deep = _luminousJewelDepth(baseMid, isDark ? 0.06 : 0.05);
      baseRim = Color.lerp(baseMid, const Color(0xFFFFFFFF), 0.28)!;
      baseAura = colors.wisteria.withValues(alpha: 0.32);
      pearl = const Color(0xFFFFFFFF).withValues(alpha: 0.86);
    case ShioriButtonVariant.sage:
      baseMid = Color.lerp(
        colors.leafContainer,
        colors.primaryContainer,
        0.35,
      )!;
      baseInk = isDark ? colors.ink : colors.onPrimaryContainer;
      baseStamen = colors.gold;
      highlight = Color.lerp(
        baseMid,
        const Color(0xFFFFFFFF),
        lerpDouble(0.24, 0.36, hoverProgress)!,
      )!;
      deep = Color.lerp(
        baseMid,
        colors.leaf,
        isDark ? 0.26 : 0.16,
      )!;
      baseRim = colors.leaf.withValues(alpha: 0.55);
      baseAura = colors.leaf.withValues(alpha: 0.28);
      pearl = const Color(0xFFFFFFFF).withValues(alpha: 0.88);
    case ShioriButtonVariant.outline:
    case ShioriButtonVariant.ghost:
      baseMid = colors.surfaceElevated;
      baseInk = Color.lerp(colors.ink, colors.primary, hoverProgress)!;
      baseStamen = colors.gold;
      highlight = Color.lerp(
        colors.surfaceElevated,
        const Color(0xFFFFFFFF),
        isDark ? 0.08 : 0.25,
      )!;
      deep = Color.lerp(
        colors.surfaceElevated,
        colors.surfaceAlcove,
        isDark ? 0.22 : 0.35,
      )!;
      baseRim = Color.lerp(
        colors.borderGold,
        colors.primary.withValues(alpha: 0.50),
        hoverProgress,
      )!;
      baseAura = colors.primary.withValues(alpha: 0.22);
      pearl = Color.lerp(
        colors.inkSubtle.withValues(alpha: 0.45),
        colors.primary.withValues(alpha: 0.72),
        hoverProgress,
      )!;
  }

  final Color fg = shioriEnsureContrast(baseInk, baseMid, minContrast: 4.5);

  return _SealPalette(
    highlight: highlight,
    mid: baseMid,
    deep: deep,
    foreground: fg,
    stamenColor: baseStamen,
    rimColor: baseRim,
    innerRingColor: Color.lerp(fg, baseRim, 0.45)!.withValues(alpha: 0.44),
    pearlColor: pearl,
    auraColor: baseAura,
  );
}

class _WaxSealPainter extends CustomPainter {
  const _WaxSealPainter({
    required this.palette,
    required this.auraColor,
    required this.forestShadow,
    required this.elevation,
    required this.hoverProgress,
    required this.disabled,
    this.drawPearlRing = true,
    this.lobeCount = 12,
  });

  final _SealPalette palette;
  final Color auraColor;
  final Color forestShadow;
  final bool elevation;
  final double hoverProgress;
  final bool disabled;
  final bool drawPearlRing;
  final int lobeCount;

  Path _buildScallopedSealPath(Offset center, double outerRadius) {
    final Path path = Path();
    const int samples = 96;
    const double depth = 0.095;
    for (int i = 0; i <= samples; i++) {
      final double theta = (i / samples) * 2.0 * math.pi;
      final double wave = 0.5 + 0.5 * math.cos(lobeCount * theta);
      final double r = outerRadius * (1.0 - depth + depth * wave);
      final Offset pt = Offset(
        center.dx + r * math.cos(theta),
        center.dy + r * math.sin(theta),
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Offset center = size.center(Offset.zero);
    final double outerRadius = size.shortestSide * 0.5;
    final Path sealPath = _buildScallopedSealPath(center, outerRadius);
    final Rect bounds = Rect.fromCircle(center: center, radius: outerRadius);

    // Clean floating elevation shadow & variant-matched hover glow.
    if (elevation && !disabled) {
      final Color effectiveAura = palette.auraColor.a > 0.0
          ? palette.auraColor
          : auraColor;
      final Paint auraPaint = Paint()
        ..color = effectiveAura.withValues(
          alpha: (effectiveAura.a * lerpDouble(0.55, 1.15, hoverProgress)!)
              .clamp(0.0, 1.0),
        )
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          lerpDouble(10.0, 18.0, hoverProgress)!,
        );
      canvas.drawPath(sealPath, auraPaint);

      canvas
        ..save()
        ..translate(0.0, lerpDouble(4.0, 6.0, hoverProgress)!)
        ..drawPath(
          sealPath,
          Paint()
            ..color = forestShadow
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12.0),
        )
        ..restore();
    }

    // Metallic/wax radial sheen body.
    final Paint bodyPaint = Paint()
      ..shader = disabled
          ? null
          : LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[palette.highlight, palette.mid, palette.deep],
              stops: const <double>[0.0, 0.50, 1.0],
            ).createShader(bounds)
      ..color = palette.mid
      ..style = PaintingStyle.fill;
    canvas.drawPath(sealPath, bodyPaint);

    // Scalloped embossed outer rim bevel.
    final Paint rimPaint = Paint()
      ..color = palette.rimColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    canvas.drawPath(sealPath, rimPaint);

    // Engraved inner wax ring framing the pressed glyph.
    final double innerRingRadius = outerRadius * 0.64;
    final Paint innerRingPaint = Paint()
      ..color = palette.innerRingColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    canvas.drawCircle(center, innerRingRadius, innerRingPaint);

    // Delicate pearl ring dots between the scalloped margin and central emblem.
    if (drawPearlRing && outerRadius >= 18.0) {
      final int pearlCount = lobeCount + 4;
      final double pearlRingRadius = outerRadius * 0.765;
      final double pearlRadius = (outerRadius * 0.044).clamp(0.9, 1.75);
      final Paint pearlPaint = Paint()
        ..color = palette.pearlColor
        ..style = PaintingStyle.fill;

      for (int i = 0; i < pearlCount; i++) {
        final double theta = (i / pearlCount) * 2.0 * math.pi;
        final Offset dotCenter = Offset(
          center.dx + pearlRingRadius * math.cos(theta),
          center.dy + pearlRingRadius * math.sin(theta),
        );
        canvas.drawCircle(dotCenter, pearlRadius, pearlPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WaxSealPainter oldDelegate) {
    return oldDelegate.palette != palette ||
        oldDelegate.auraColor != auraColor ||
        oldDelegate.forestShadow != forestShadow ||
        oldDelegate.elevation != elevation ||
        oldDelegate.hoverProgress != hoverProgress ||
        oldDelegate.disabled != disabled ||
        oldDelegate.drawPearlRing != drawPearlRing ||
        oldDelegate.lobeCount != lobeCount;
  }
}

class _ExtendedSealRimPainter extends CustomPainter {
  const _ExtendedSealRimPainter({
    required this.pearlColor,
    required this.rimColor,
    required this.disabled,
  });

  final Color pearlColor;
  final Color rimColor;
  final bool disabled;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final RRect inner = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(3.5),
      ShioriRadius.pillBorder.topLeft,
    );
    final Paint hairline = Paint()
      ..color = rimColor.withValues(alpha: disabled ? 0.25 : 0.48)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75;
    canvas.drawRRect(inner, hairline);

    if (!disabled && size.width > 90.0) {
      final Paint pearlPaint = Paint()
        ..color = pearlColor.withValues(alpha: 0.75)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(size.width - 11.0, size.height * 0.5),
        1.5,
        pearlPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ExtendedSealRimPainter oldDelegate) {
    return oldDelegate.pearlColor != pearlColor ||
        oldDelegate.rimColor != rimColor ||
        oldDelegate.disabled != disabled;
  }
}
