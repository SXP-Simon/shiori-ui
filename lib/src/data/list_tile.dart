import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Botanical hover-bloom list row with optional custom [leading] widget or
/// [leadingGlyph] framed in a twin-leaf gilded medallion, serif [title],
/// italic/Fangsong [subtitle], and [trailing] slot.
class ShioriListTile extends StatefulWidget {
  const ShioriListTile({
    super.key,
    this.leading,
    this.leadingGlyph,
    required this.title,
    this.subtitle,
    this.trailing,
    this.selected = false,
    this.onTap,
    this.enabled = true,
    this.contentPadding,
    this.dense = false,
    this.semanticLabel,
  });

  /// Optional custom leading widget rendered before [title].
  final Widget? leading;

  /// Optional botanical glyph framed in a twin-leaf medallion when [leading]
  /// is omitted.
  final ShioriGlyph? leadingGlyph;

  /// Primary row content styled with `ShioriTypography.title`.
  final Widget title;

  /// Optional secondary row content styled with `ShioriTypography.captionItalic`.
  final Widget? subtitle;

  /// Optional trailing widget (action, badge, chevron, or timestamp).
  final Widget? trailing;

  /// Highlights the row with a gentle gilded wash and left vine accent bar.
  final bool selected;

  /// Optional tap callback enabling hover bloom, focus ring, and keyboard
  /// activation.
  final VoidCallback? onTap;

  /// Whether the tile is interactive.
  final bool enabled;

  /// Overrides default horizontal/vertical padding around row content.
  final EdgeInsetsGeometry? contentPadding;

  /// Reduces vertical padding and medallion scale for tighter lists.
  final bool dense;

  /// Optional screen-reader override label.
  final String? semanticLabel;

  @override
  State<ShioriListTile> createState() => _ShioriListTileState();
}

class _ShioriListTileState extends State<ShioriListTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hoverController;
  late final CurvedAnimation _hoverCurve;
  bool _isHovered = false;
  bool _isFocused = false;

  bool get _interactive => widget.enabled && widget.onTap != null;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: ShioriMotion.gentleDuration,
    );
    _hoverCurve = CurvedAnimation(
      parent: _hoverController,
      curve: ShioriMotion.bloomCurve,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hoverController.duration = ShioriMotion.resolveDuration(
      context,
      ShioriMotion.gentleDuration,
    );
  }

  @override
  void didUpdateWidget(covariant ShioriListTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_interactive && (_isHovered || _isFocused)) {
      _isHovered = false;
      _isFocused = false;
      _syncHover(false);
    }
  }

  @override
  void dispose() {
    _hoverCurve.dispose();
    _hoverController.dispose();
    super.dispose();
  }

  void _syncHover(bool active) {
    if (!mounted) return;
    final Duration duration = ShioriMotion.resolveDuration(
      context,
      ShioriMotion.gentleDuration,
    );
    _hoverController.duration = duration;
    if (duration == Duration.zero) {
      _hoverController.value = active ? 1.0 : 0.0;
    } else if (active) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  void _setHovered(bool value) {
    if (!_interactive || _isHovered == value) return;
    setState(() => _isHovered = value);
    _syncHover(_isHovered || _isFocused);
  }

  void _setFocused(bool value) {
    if (!_interactive || _isFocused == value) return;
    setState(() => _isFocused = value);
    _syncHover(_isHovered || _isFocused);
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    final EdgeInsetsGeometry resolvedPadding =
        widget.contentPadding ??
        EdgeInsets.symmetric(
          horizontal: ShioriSpacing.md,
          vertical: widget.dense ? 10.0 : ShioriSpacing.md,
        );
    final double medallionSize = widget.dense ? 34.0 : 40.0;

    final Widget? resolvedLeading =
        widget.leading ??
        (widget.leadingGlyph != null
            ? _TwinLeafMedallion(
                glyph: widget.leadingGlyph!,
                size: medallionSize,
                colors: colors,
                highlighted: widget.selected || _isHovered || _isFocused,
              )
            : null);

    final Widget rowContent = Padding(
      padding: resolvedPadding,
      child: Opacity(
        opacity: widget.enabled ? 1.0 : 0.48,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            if (resolvedLeading != null) ...<Widget>[
              resolvedLeading,
              SizedBox(width: widget.dense ? ShioriSpacing.sm + 4.0 : ShioriSpacing.md),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  DefaultTextStyle.merge(
                    style: text.title.copyWith(
                      fontSize: widget.dense ? 15.5 : 17.0,
                      fontWeight: widget.selected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      height: 1.32,
                      color: widget.selected ? colors.primary : colors.ink,
                    ),
                    child: widget.title,
                  ),
                  if (widget.subtitle != null) ...<Widget>[
                    const SizedBox(height: 2.0),
                    DefaultTextStyle.merge(
                      style: text.captionItalic.copyWith(
                        fontSize: widget.dense ? 12.5 : 13.5,
                        color: colors.inkMuted,
                      ),
                      child: widget.subtitle!,
                    ),
                  ],
                ],
              ),
            ),
            if (widget.trailing != null) ...<Widget>[
              const SizedBox(width: ShioriSpacing.md),
              widget.trailing!,
            ],
          ],
        ),
      ),
    );

    Widget tile = AnimatedBuilder(
      animation: _hoverCurve,
      builder: (BuildContext context, Widget? child) {
        final double t = _hoverCurve.value;
        final double baseTint = widget.selected
            ? (colors.isDark ? 0.13 : 0.09)
            : 0.0;
        final double hoverTint = (colors.isDark ? 0.08 : 0.05) * t;
        final double totalAlpha = (baseTint + hoverTint).clamp(0.0, 0.22);

        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: ShioriRadius.petalBorder,
            gradient: totalAlpha > 0.001
                ? LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: <Color>[
                      colors.primary.withValues(alpha: totalAlpha),
                      colors.wisteria.withValues(alpha: totalAlpha * 0.35),
                      colors.primary.withValues(alpha: 0.0),
                    ],
                    stops: const <double>[0.0, 0.65, 1.0],
                  )
                : null,
            border: _isFocused
                ? Border.all(color: colors.borderGoldHover, width: 1.2)
                : null,
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: <Widget>[
              if (widget.selected || t > 0.05)
                Positioned(
                  left: 3.0,
                  top: widget.dense ? 9.0 : 12.0,
                  bottom: widget.dense ? 9.0 : 12.0,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: ShioriRadius.pillBorder,
                        color: colors.primary.withValues(
                          alpha: widget.selected ? 0.90 : (0.55 * t),
                        ),
                      ),
                      child: const SizedBox(width: 2.5),
                    ),
                  ),
                ),
              ?child,
            ],
          ),
        );
      },
      child: rowContent,
    );

    if (_interactive) {
      tile = FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: _setHovered,
        onShowFocusHighlight: _setFocused,
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent _) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: tile,
        ),
      );
    }

    return Semantics(
      container: true,
      button: _interactive,
      enabled: widget.enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      onTap: _interactive ? widget.onTap : null,
      child: tile,
    );
  }
}

class _TwinLeafMedallion extends StatelessWidget {
  const _TwinLeafMedallion({
    required this.glyph,
    required this.size,
    required this.colors,
    required this.highlighted,
  });

  final ShioriGlyph glyph;
  final double size;
  final ShioriColorScheme colors;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final Color ringColor = highlighted
        ? colors.primary.withValues(alpha: 0.55)
        : colors.borderGold;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _TwinLeafMedallionPainter(
          ringColor: ringColor,
          leafColor: colors.primary,
          fillColor: highlighted
              ? colors.primaryContainer
              : colors.primaryContainer.withValues(alpha: 0.58),
        ),
        child: Center(
          child: ShioriGlyphIcon(
            glyph,
            size: size * 0.46,
            color: colors.primary,
            stamenColor: colors.gold,
          ),
        ),
      ),
    );
  }
}

class _TwinLeafMedallionPainter extends CustomPainter {
  const _TwinLeafMedallionPainter({
    required this.ringColor,
    required this.leafColor,
    required this.fillColor,
  });

  final Color ringColor;
  final Color leafColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    final double r = math.min(size.width, size.height) * 0.40;

    // Subtle twin flanking Nouveau leaves cradling the bottom of the medallion.
    final Path leftLeaf = buildNouveauLeafPath(
      base: Offset(center.dx - r * 0.16, center.dy + r * 0.96),
      tip: Offset(center.dx - r * 1.18, center.dy + r * 0.34),
      widthFactor: 0.44,
      curveOffset: 0.16,
    );
    final Path rightLeaf = buildNouveauLeafPath(
      base: Offset(center.dx + r * 0.16, center.dy + r * 0.96),
      tip: Offset(center.dx + r * 1.18, center.dy + r * 0.34),
      widthFactor: 0.44,
      curveOffset: -0.16,
    );

    final Paint leafPaint = Paint()
      ..color = leafColor.withValues(alpha: 0.24)
      ..style = PaintingStyle.fill;
    final Paint leafStroke = Paint()
      ..color = leafColor.withValues(alpha: 0.44)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.65;

    canvas
      ..drawPath(leftLeaf, leafPaint)
      ..drawPath(rightLeaf, leafPaint)
      ..drawPath(leftLeaf, leafStroke)
      ..drawPath(rightLeaf, leafStroke)
      ..drawCircle(
        center,
        r,
        Paint()
          ..color = fillColor
          ..style = PaintingStyle.fill,
      )
      ..drawCircle(
        center,
        r,
        Paint()
          ..color = ringColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.95,
      )
      ..drawCircle(
        center,
        r * 0.84,
        Paint()
          ..color = ringColor.withValues(alpha: 0.30)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6,
      );
  }

  @override
  bool shouldRepaint(covariant _TwinLeafMedallionPainter oldDelegate) {
    return oldDelegate.ringColor != ringColor ||
        oldDelegate.leafColor != leafColor ||
        oldDelegate.fillColor != fillColor;
  }
}

/// A `32px`-rounded vellum card grouping rows with optional rubric [header],
/// editorial [footer], and sinusoidal hairline separators.
class ShioriGroupedList extends StatelessWidget {
  const ShioriGroupedList({
    super.key,
    this.header,
    this.footer,
    required this.children,
    this.borderRadius = ShioriRadius.card,
    this.padding,
    this.showDividers = true,
    this.backgroundColor,
    this.borderColor,
    this.cornerOrnaments = false,
  });

  /// Optional rubric section heading placed above the list.
  final Widget? header;

  /// Optional editorial caption placed below the list.
  final Widget? footer;

  /// Ordered row widgets rendered inside the vellum container.
  final List<Widget> children;

  /// Outer corner rounding radius in logical pixels (defaults to `32.0`).
  final double borderRadius;

  /// Inner padding around the grouped rows.
  final EdgeInsetsGeometry? padding;

  /// Whether to paint delicate sinusoidal hairlines between rows.
  final bool showDividers;

  /// Explicit container fill overriding the ambient [ShioriSurfaceScope].
  final Color? backgroundColor;

  /// Explicit border color overriding `colors.borderGold`.
  final Color? borderColor;

  /// Whether to paint subtle four-corner vine curls.
  final bool cornerOrnaments;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    final ShioriSurfaceLevel nextLevel = ShioriSurfaceScope.of(context).next;
    final Color surfaceColor =
        backgroundColor ?? nextLevel.resolveColor(colors);
    final Color strokeColor = borderColor ?? colors.borderGold;
    final BorderRadius radius = BorderRadius.circular(borderRadius);
    final EdgeInsetsGeometry resolvedPadding =
        padding ??
        const EdgeInsets.symmetric(
          horizontal: ShioriSpacing.md,
          vertical: ShioriSpacing.sm + 4.0,
        );
    final Color rubricColor = shioriEnsureContrast(
      colors.primary,
      colors.background,
      minContrast: 4.5,
      preferLighter: colors.isDark,
    );

    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (showDividers && i < children.length - 1) {
        rows.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpacing.sm),
            child: SizedBox(
              height: 8.0,
              width: double.infinity,
              child: CustomPaint(
                painter: _SinusoidalHairlinePainter(color: colors.borderGold),
              ),
            ),
          ),
        );
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (header != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ShioriSpacing.md,
              0.0,
              ShioriSpacing.md,
              ShioriSpacing.sm,
            ),
            child: DefaultTextStyle.merge(
              style: text.rubric.copyWith(color: rubricColor),
              child: header!,
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: radius,
            border: Border.all(color: strokeColor, width: 1.0),
            boxShadow: ShioriShadows.softForest(colors),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              fit: StackFit.passthrough,
              children: <Widget>[
                if (cornerOrnaments)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _ListCornerPainter(
                          color: colors.borderGold,
                          borderRadius: borderRadius,
                        ),
                      ),
                    ),
                  ),
                ShioriSurfaceScope(
                  level: nextLevel,
                  child: Padding(
                    padding: resolvedPadding,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: rows,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ShioriSpacing.md,
              ShioriSpacing.sm,
              ShioriSpacing.md,
              0.0,
            ),
            child: DefaultTextStyle.merge(
              style: text.captionItalic.copyWith(color: colors.inkSubtle),
              child: footer!,
            ),
          ),
      ],
    );
  }
}

class _SinusoidalHairlinePainter extends CustomPainter {
  const _SinusoidalHairlinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 4.0) return;
    final Path wave = buildSinusoidalVinePath(
      width: size.width,
      centerY: size.height * 0.5,
      amplitude: 1.3,
      wavelength: 78.0,
    );
    final Paint paint = Paint()
      ..shader = LinearGradient(
        colors: <Color>[
          color.withValues(alpha: color.a * 0.15),
          color,
          color.withValues(alpha: color.a * 0.15),
        ],
        stops: const <double>[0.0, 0.5, 1.0],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(wave, paint);
  }

  @override
  bool shouldRepaint(covariant _SinusoidalHairlinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _ListCornerPainter extends CustomPainter {
  const _ListCornerPainter({
    required this.color,
    required this.borderRadius,
  });

  final Color color;
  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final double minDim = math.min(size.width, size.height);
    if (minDim < 56.0) return;
    final double curlSize = (minDim * 0.22).clamp(20.0, 36.0);
    final Path curl = buildCornerVinePath(size: curlSize, margin: 6.0);
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round;
    final double inset = (borderRadius * 0.2).clamp(2.0, 8.0);

    for (final corner in <({Offset o, double sx, double sy})>[
      (o: Offset(inset, inset), sx: 1.0, sy: 1.0),
      (o: Offset(size.width - inset, inset), sx: -1.0, sy: 1.0),
      (o: Offset(inset, size.height - inset), sx: 1.0, sy: -1.0),
      (o: Offset(size.width - inset, size.height - inset), sx: -1.0, sy: -1.0),
    ]) {
      canvas
        ..save()
        ..translate(corner.o.dx, corner.o.dy)
        ..scale(corner.sx, corner.sy)
        ..drawPath(curl, paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ListCornerPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderRadius != borderRadius;
  }
}
