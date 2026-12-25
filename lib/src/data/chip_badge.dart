import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Semantic pigment variants for [ShioriBadge] and [ShioriChip].
enum ShioriBadgeVariant {
  forest,
  gilded,
  wisteria,

  /// Vibrant fresh shoot green (`#4BC542`) reserved strictly for compact
  /// sprout / "New" / "新增" accents paired with WCAG-safe dark ink.
  springBud,

  berry,
  neutral,
}

({Color fill, Color border, Color ink, Color dot}) _resolveVariantPalette(
  ShioriColorScheme colors,
  ShioriBadgeVariant variant,
  Color backdrop, {
  bool selected = false,
}) {
  switch (variant) {
    case ShioriBadgeVariant.springBud:
      final Color fill = colors.springBud;
      final Color ink = shioriOnSolidColor(fill);
      final Color border = colors.isDark
          ? colors.springBud.withValues(alpha: 0.72)
          : colors.primary.withValues(alpha: 0.28);
      return (fill: fill, border: border, ink: ink, dot: ink);

    case ShioriBadgeVariant.forest:
      final Color fill = colors.primaryContainer;
      final Color ink = shioriEnsureContrast(
        selected ? colors.primary : colors.onPrimaryContainer,
        fill,
        minContrast: 4.5,
        preferLighter: colors.isDark,
      );
      return (
        fill: fill,
        border: colors.primary.withValues(alpha: selected ? 0.56 : 0.30),
        ink: ink,
        dot: colors.primary,
      );

    case ShioriBadgeVariant.gilded:
      final Color fill = colors.goldContainer;
      final Color ink = shioriEnsureContrast(
        colors.gold,
        fill,
        minContrast: 4.5,
        preferLighter: colors.isDark,
      );
      return (
        fill: fill,
        border: colors.gold.withValues(alpha: selected ? 0.58 : 0.38),
        ink: ink,
        dot: colors.gold,
      );

    case ShioriBadgeVariant.wisteria:
      final Color fill = colors.wisteriaContainer;
      final Color ink = shioriEnsureContrast(
        colors.wisteria,
        fill,
        minContrast: 4.5,
        preferLighter: colors.isDark,
      );
      return (
        fill: fill,
        border: colors.wisteria.withValues(alpha: selected ? 0.56 : 0.34),
        ink: ink,
        dot: colors.wisteria,
      );

    case ShioriBadgeVariant.berry:
      final Color fill = colors.errorContainer;
      final Color ink = shioriEnsureContrast(
        colors.error,
        fill,
        minContrast: 4.5,
        preferLighter: colors.isDark,
      );
      return (
        fill: fill,
        border: colors.error.withValues(alpha: selected ? 0.56 : 0.34),
        ink: ink,
        dot: colors.error,
      );

    case ShioriBadgeVariant.neutral:
      final Color fill = selected
          ? Color.lerp(backdrop, colors.ink, 0.10) ?? colors.surfaceAlcove
          : colors.surfaceAlcove;
      final Color ink = shioriEnsureContrast(
        selected ? colors.ink : colors.inkMuted,
        fill,
        minContrast: 4.5,
        preferLighter: colors.isDark,
      );
      return (
        fill: fill,
        border: selected ? colors.borderGoldHover : colors.borderGold,
        ink: ink,
        dot: ink,
      );
  }
}

/// Selectable organic pill/petal chip with an animated sprouting checkmark,
/// clean idle pill surface, crisp primary hover bloom, and optional delete
/// tendril.
class ShioriChip extends StatefulWidget {
  const ShioriChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.leadingGlyph,
    this.onDeleted,
    this.variant = ShioriBadgeVariant.forest,
    this.enabled = true,
    this.semanticLabel,
  });

  /// Display text inside the chip.
  final String label;

  /// Whether the chip is currently selected.
  final bool selected;

  /// Callback invoked with the toggled state on tap or keyboard activation.
  final ValueChanged<bool>? onSelected;

  /// Optional botanical glyph displayed when unselected (or alongside text).
  final ShioriGlyph? leadingGlyph;

  /// Optional callback rendering a delicate close glyph button.
  final VoidCallback? onDeleted;

  /// Pigment family styling the chip's resting and selected states.
  final ShioriBadgeVariant variant;

  /// Whether the chip responds to pointer and keyboard input.
  final bool enabled;

  /// Optional accessibility label overriding [label].
  final String? semanticLabel;

  @override
  State<ShioriChip> createState() => _ShioriChipState();
}

class _ShioriChipState extends State<ShioriChip>
    with TickerProviderStateMixin {
  late final AnimationController _selectController;
  late final CurvedAnimation _selectCurve;
  late final AnimationController _hoverController;
  bool _isHovered = false;
  bool _isFocused = false;

  bool get _interactive => widget.enabled && widget.onSelected != null;

  @override
  void initState() {
    super.initState();
    _selectController = AnimationController(
      vsync: this,
      duration: ShioriMotion.gentleDuration,
      value: widget.selected ? 1.0 : 0.0,
    );
    _selectCurve = CurvedAnimation(
      parent: _selectController,
      curve: ShioriMotion.unfurlCurve,
    );
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _selectController.duration = ShioriMotion.resolveDuration(
      context,
      ShioriMotion.gentleDuration,
    );
    _hoverController.duration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 280),
    );
  }

  @override
  void didUpdateWidget(covariant ShioriChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      final Duration resolved = ShioriMotion.resolveDuration(
        context,
        ShioriMotion.gentleDuration,
      );
      _selectController.duration = resolved;
      if (resolved == Duration.zero) {
        _selectController.value = widget.selected ? 1.0 : 0.0;
      } else if (widget.selected) {
        _selectController.forward();
      } else {
        _selectController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _selectCurve.dispose();
    _selectController.dispose();
    super.dispose();
  }

  void _syncHover(bool active) {
    final Duration resolved = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 280),
    );
    _hoverController.duration = resolved;
    if (resolved == Duration.zero) {
      _hoverController.value = active ? 1.0 : 0.0;
    } else if (active) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  void _toggle() {
    if (!_interactive) return;
    widget.onSelected?.call(!widget.selected);
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    final ShioriLocalizations l10n = context.shioriL10n;
    final Color backdrop = ShioriSurfaceScope.of(context).resolveColor(colors);
    final ({Color fill, Color border, Color ink, Color dot}) activePalette =
        _resolveVariantPalette(colors, widget.variant, backdrop, selected: true);
    final Color idleFill = widget.variant == ShioriBadgeVariant.springBud
        ? _resolveVariantPalette(colors, widget.variant, backdrop).fill
        : (colors.isDark ? colors.surfaceElevated : colors.surfaceAlcove);
    final Color idleInk = widget.variant == ShioriBadgeVariant.springBud
        ? shioriOnSolidColor(idleFill)
        : shioriEnsureContrast(
            colors.ink,
            idleFill,
            minContrast: 4.5,
            preferLighter: colors.isDark,
          );
    final ({Color fill, Color border, Color ink, Color dot}) idlePalette = (
      fill: idleFill,
      border: colors.borderGold,
      ink: idleInk,
      dot: activePalette.dot,
    );

    Widget chip = AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_selectCurve, _hoverController]),
      builder: (BuildContext context, Widget? _) {
        final double st = _selectCurve.value;
        final double ht = _hoverController.value;
        final Color fill =
            Color.lerp(idlePalette.fill, activePalette.fill, st) ??
            idlePalette.fill;
        final Color border =
            Color.lerp(
              Color.lerp(idlePalette.border, activePalette.border, st) ??
                  idlePalette.border,
              colors.borderGoldHover,
              ht * 0.72,
            ) ??
            idlePalette.border;
        final Color ink =
            Color.lerp(idlePalette.ink, activePalette.ink, st) ??
            idlePalette.ink;

        final List<BoxShadow> shadows = ht > 0.001 || st > 0.001
            ? <BoxShadow>[
                BoxShadow(
                  color: colors.auraGold.withValues(
                    alpha: (colors.auraGold.a * (0.24 * st + 0.50 * ht)).clamp(
                      0.0,
                      1.0,
                    ),
                  ),
                  blurRadius: 10.0 + 6.0 * ht,
                ),
              ]
            : const <BoxShadow>[];

        return Opacity(
          opacity: widget.enabled ? 1.0 : 0.48,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: ShioriRadius.pillBorder,
              border: Border.all(color: border, width: _isFocused ? 1.6 : 1.0),
              boxShadow: shadows,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                st > 0.05 || widget.leadingGlyph != null ? 10.0 : 14.0,
                7.0,
                widget.onDeleted != null ? 8.0 : 14.0,
                7.0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  if (st > 0.01)
                    ClipRect(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: st.clamp(0.0, 1.0),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6.0),
                          child: ShioriGlyphIcon(
                            ShioriGlyphs.sproutCheck,
                            size: 14.0,
                            color: ink,
                            stamenColor:
                                widget.variant == ShioriBadgeVariant.springBud
                                ? ink
                                : colors.gold,
                            growthProgress: st.clamp(0.0, 1.0),
                          ),
                        ),
                      ),
                    )
                  else if (widget.leadingGlyph != null) ...<Widget>[
                    ShioriGlyphIcon(
                      widget.leadingGlyph!,
                      size: 14.0,
                      color: ink,
                      stamenColor: colors.gold,
                    ),
                    const SizedBox(width: 6.0),
                  ],
                  Text(
                    widget.label,
                    style: text.label.copyWith(
                      fontSize: 13.0,
                      letterSpacing: 0.7,
                      color: ink,
                      height: 1.2,
                    ),
                  ),
                  if (widget.onDeleted != null) ...<Widget>[
                    const SizedBox(width: 6.0),
                    Semantics(
                      button: true,
                      enabled: widget.enabled,
                      label: '${l10n.close} ${widget.label}',
                      onTap: widget.enabled ? widget.onDeleted : null,
                      child: MouseRegion(
                        cursor: widget.enabled
                            ? SystemMouseCursors.click
                            : SystemMouseCursors.basic,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: widget.enabled ? widget.onDeleted : null,
                          child: Padding(
                            padding: const EdgeInsets.all(2.0),
                            child: ShioriGlyphIcon(
                              ShioriGlyphs.crossedStemsClose,
                              size: 13.0,
                              color: ink.withValues(alpha: 0.85),
                              stamenColor: ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );

    if (_interactive) {
      chip = FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (bool value) {
          if (_isHovered != value) {
            setState(() => _isHovered = value);
            _syncHover(_isHovered || _isFocused);
          }
        },
        onShowFocusHighlight: (bool value) {
          if (_isFocused != value) {
            setState(() => _isFocused = value);
            _syncHover(_isHovered || _isFocused);
          }
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent _) {
              _toggle();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _toggle,
          child: chip,
        ),
      );
    }

    return Semantics(
      container: true,
      button: _interactive,
      selected: widget.selected,
      enabled: widget.enabled,
      label: widget.semanticLabel ?? widget.label,
      onTap: _interactive ? _toggle : null,
      child: chip,
    );
  }
}

/// Compact organic pill tag supporting semantic Art Nouveau pigment variants.
///
/// Use [ShioriBadgeVariant.springBud] strictly for small sprout, "New", or
/// "新增" accents — it pairs `#4BC542` with WCAG-safe dark ink.
class ShioriBadge extends StatelessWidget {
  const ShioriBadge({
    super.key,
    required this.label,
    this.variant = ShioriBadgeVariant.gilded,
    this.leadingGlyph,
    this.showDot = false,
    this.compact = false,
  });

  /// Short tag label.
  final String label;

  /// Pigment variant controlling fill, hairline border, and ink contrast.
  final ShioriBadgeVariant variant;

  /// Optional tiny botanical glyph preceding [label].
  final ShioriGlyph? leadingGlyph;

  /// Whether to render a delicate dewdrop indicator dot before [label].
  final bool showDot;

  /// Renders with slightly tighter padding for dense cards and tables.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    final Color backdrop = ShioriSurfaceScope.of(context).resolveColor(colors);
    final ({Color fill, Color border, Color ink, Color dot}) palette =
        _resolveVariantPalette(colors, variant, backdrop);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.fill,
        borderRadius: ShioriRadius.pillBorder,
        border: Border.all(color: palette.border, width: 0.9),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8.0 : 11.0,
          vertical: compact ? 3.0 : 4.5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            if (showDot) ...<Widget>[
              SizedBox.square(
                dimension: compact ? 5.0 : 6.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.dot,
                  ),
                ),
              ),
              SizedBox(width: compact ? 5.0 : 6.0),
            ],
            if (leadingGlyph != null) ...<Widget>[
              ShioriGlyphIcon(
                leadingGlyph!,
                size: compact ? 11.0 : 12.5,
                color: palette.ink,
                stamenColor: variant == ShioriBadgeVariant.springBud
                    ? palette.ink
                    : colors.gold,
              ),
              SizedBox(width: compact ? 4.0 : 5.0),
            ],
            Text(
              label,
              style: text.rubric.copyWith(
                fontSize: compact ? 10.5 : 11.5,
                letterSpacing: 1.0,
                height: 1.15,
                color: palette.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Circular portrait or serif monogram framed inside a custom-painted gilded
/// laurel/vine wreath ring with an optional dewdrop status indicator.
class ShioriAvatar extends StatelessWidget {
  const ShioriAvatar({
    super.key,
    this.image,
    this.initials,
    this.glyph,
    this.size = 48.0,
    this.showWreath = true,
    this.statusColor,
    this.backgroundColor,
    this.foregroundColor,
    this.semanticLabel,
  });

  /// Optional portrait image rendered inside the inner circular frame.
  final ImageProvider? image;

  /// Optional serif initials shown when [image] is `null` or fails to load.
  final String? initials;

  /// Optional botanical glyph fallback when neither [image] nor [initials] is
  /// supplied.
  final ShioriGlyph? glyph;

  /// Overall square footprint in logical pixels (defaults to `48.0`).
  final double size;

  /// Whether to paint the gilded laurel wreath encircling the portrait.
  final bool showWreath;

  /// Optional dewdrop status indicator color perched at the lower-right edge.
  final Color? statusColor;

  /// Custom inner circle fill color.
  final Color? backgroundColor;

  /// Custom monogram / glyph color.
  final Color? foregroundColor;

  /// Optional screen-reader description for this avatar.
  final String? semanticLabel;

  Widget _buildFallback(
    ShioriColorScheme colors,
    ShioriTypography text,
    double innerSize,
    Color ink,
  ) {
    if (initials != null && initials!.trim().isNotEmpty) {
      return Center(
        child: Text(
          initials!.trim(),
          maxLines: 1,
          style: text.title.copyWith(
            fontSize: innerSize * 0.40,
            letterSpacing: 0.4,
            height: 1.0,
            color: ink,
          ),
        ),
      );
    }
    return Center(
      child: ShioriGlyphIcon(
        glyph ?? ShioriGlyphs.lily,
        size: innerSize * 0.56,
        color: ink,
        stamenColor: colors.gold,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    final Color surface = ShioriSurfaceScope.of(context).resolveColor(colors);
    final Color fill = backgroundColor ?? colors.wisteriaContainer;
    final Color ink =
        foregroundColor ??
        shioriEnsureContrast(
          colors.ink,
          fill,
          minContrast: 4.5,
          preferLighter: colors.isDark,
        );
    final double innerSize = showWreath ? size * 0.72 : size;
    final double badgeSize = (size * 0.23).clamp(8.0, 15.0);

    final Widget portrait = SizedBox.square(
      dimension: innerSize,
      child: ClipOval(
        child: DecoratedBox(
          decoration: BoxDecoration(color: fill),
          child: image != null
              ? Image(
                  image: image!,
                  fit: BoxFit.cover,
                  width: innerSize,
                  height: innerSize,
                  errorBuilder: (BuildContext _, Object _, StackTrace? _) {
                    return _buildFallback(colors, text, innerSize, ink);
                  },
                )
              : _buildFallback(colors, text, innerSize, ink),
        ),
      ),
    );

    return Semantics(
      image: semanticLabel != null,
      label: semanticLabel,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: <Widget>[
            if (showWreath)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _LaurelWreathPainter(
                      primaryColor: colors.primary,
                      wisteriaColor: colors.wisteria,
                      goldColor: colors.gold,
                    ),
                  ),
                ),
              )
            else
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.borderGoldHover, width: 1.1),
                  ),
                ),
              ),
            portrait,
            if (statusColor != null)
              Positioned(
                right: showWreath ? size * 0.08 : 0.0,
                bottom: showWreath ? size * 0.08 : 0.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: statusColor,
                    border: Border.all(color: surface, width: 1.8),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: statusColor!.withValues(alpha: 0.42),
                        blurRadius: 6.0,
                      ),
                    ],
                  ),
                  child: SizedBox.square(dimension: badgeSize),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LaurelWreathPainter extends CustomPainter {
  const _LaurelWreathPainter({
    required this.primaryColor,
    required this.wisteriaColor,
    required this.goldColor,
  });

  final Color primaryColor;
  final Color wisteriaColor;
  final Color goldColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    final double outerR = math.min(size.width, size.height) * 0.46;
    final double innerR = outerR * 0.80;

    final Paint ringPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.85, size.width * 0.019);

    final Paint stemPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.75, size.width * 0.016)
      ..strokeCap = StrokeCap.round;

    final Paint leafFill = Paint()
      ..color = primaryColor.withValues(alpha: 0.42)
      ..style = PaintingStyle.fill;

    final Paint wisteriaAccent = Paint()
      ..color = wisteriaColor.withValues(alpha: 0.40)
      ..style = PaintingStyle.fill;

    // Inner portrait hairline ring.
    canvas.drawCircle(center, innerR, ringPaint);

    // Twin semicircular wreath stems sweeping from bottom knot toward crown.
    final Rect stemRect = Rect.fromCircle(center: center, radius: outerR * 0.94);
    canvas
      ..drawArc(stemRect, math.pi * 0.56, math.pi * 0.82, false, stemPaint)
      ..drawArc(stemRect, math.pi * 0.44, -math.pi * 0.82, false, stemPaint);

    // Paired tapering laurel leaves along left and right arcs.
    final int leafPairs = size.width >= 60.0 ? 7 : 5;
    final double leafLen = (size.width * 0.125).clamp(4.8, 13.0);

    for (final double side in <double>[-1.0, 1.0]) {
      for (int i = 0; i < leafPairs; i++) {
        final double t = (i + 0.55) / (leafPairs + 0.35);
        // Sweep from bottom (pi/2) upward toward top crown (-pi/2).
        final double angle = math.pi * 0.5 + side * (0.20 + t * 2.28);
        final Offset base =
            center + Offset(math.cos(angle), math.sin(angle)) * (outerR * 0.94);
        final double tangentAngle = angle + side * (math.pi * 0.5);
        final double flare = i.isEven ? 0.38 : -0.34;
        final double tipAngle = tangentAngle + side * flare;
        final Offset tip =
            base +
            Offset(math.cos(tipAngle), math.sin(tipAngle)) *
                (leafLen * (1.0 - t * 0.18));

        final Path blade = buildNouveauLeafPath(
          base: base,
          tip: tip,
          widthFactor: 0.48,
          curveOffset: side * (i.isEven ? 0.10 : -0.10),
        );
        canvas.drawPath(blade, i % 3 == 1 ? wisteriaAccent : leafFill);
      }
    }

    // Tiny bottom gold knot pearl & delicate wisteria crown bud.
    final double pearlR = math.max(1.3, size.width * 0.036);
    canvas
      ..drawCircle(
        Offset(center.dx, center.dy + outerR * 0.95),
        pearlR,
        Paint()
          ..color = goldColor
          ..style = PaintingStyle.fill,
      )
      ..drawCircle(
        Offset(center.dx, center.dy - outerR * 0.95),
        pearlR * 0.78,
        Paint()
          ..color = wisteriaColor.withValues(alpha: 0.86)
          ..style = PaintingStyle.fill,
      );
  }

  @override
  bool shouldRepaint(covariant _LaurelWreathPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.wisteriaColor != wisteriaColor ||
        oldDelegate.goldColor != goldColor;
  }
}
