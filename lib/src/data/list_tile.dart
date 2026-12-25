import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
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
        ? colors.borderGoldHover
        : colors.borderGold;
    final Color fillColor = highlighted
        ? colors.primaryContainer
        : colors.primaryContainer.withValues(alpha: 0.45);
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fillColor,
          border: Border.all(color: ringColor, width: 0.85),
        ),
        child: Center(
          child: ShioriGlyphIcon(
            glyph,
            size: size * 0.46,
            color: highlighted ? colors.primary : colors.ink,
            stamenColor: highlighted ? colors.primary : colors.inkMuted,
          ),
        ),
      ),
    );
  }
}

/// A `32px`-rounded card grouping rows with optional rubric [header],
/// editorial [footer], and clean straight `1px` inset hairline separators.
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

  /// Ordered row widgets rendered inside the container.
  final List<Widget> children;

  /// Outer corner rounding radius in logical pixels (defaults to `32.0`).
  final double borderRadius;

  /// Inner padding around the grouped rows.
  final EdgeInsetsGeometry? padding;

  /// Whether to render clean straight `1px` inset hairlines between rows.
  final bool showDividers;

  /// Explicit container fill overriding the ambient [ShioriSurfaceScope].
  final Color? backgroundColor;

  /// Explicit border color overriding `colors.borderGold`.
  final Color? borderColor;

  /// Whether to paint whisper-thin monochrome corner arcs.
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
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpacing.md),
            child: ColoredBox(
              color: colors.borderGold,
              child: const SizedBox(height: 1.0, width: double.infinity),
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
                          color: colors.ink,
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
    final double arcSize = (minDim * 0.20).clamp(20.0, 36.0);
    final Path arc = Path()
      ..moveTo(arcSize, 0.0)
      ..cubicTo(arcSize * 0.42, 0.0, 0.0, arcSize * 0.42, 0.0, arcSize);
    final Paint paint = Paint()
      ..color = color.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..strokeCap = StrokeCap.round;
    final double inset = (borderRadius * 0.24).clamp(6.0, 12.0);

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
        ..drawPath(arc, paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ListCornerPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderRadius != borderRadius;
  }
}
