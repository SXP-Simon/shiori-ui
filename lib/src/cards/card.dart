import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/theme_barrel.dart';

/// Sculpted modern architectural card featuring a calm `28px`-rounded surface,
/// a crisp `1px` hairline border lifting gently on hover, and optional
/// whisper-thin monochrome corner arcs.
class ShioriCard extends StatefulWidget {
  const ShioriCard({
    super.key,
    required this.child,
    this.header,
    this.footer,
    this.padding,
    this.borderRadius = 28.0,
    this.backgroundColor,
    this.borderColor,
    this.showVine = false,
    this.cornerOrnaments = false,
    this.hoverable = false,
    this.onTap,
    this.semanticLabel,
  });

  /// Primary body content rendered inside the card.
  final Widget child;

  /// Optional header slot placed above [child].
  final Widget? header;

  /// Optional footer slot placed below [child].
  final Widget? footer;

  /// Inner padding around the card slots.
  ///
  /// Defaults to `EdgeInsets.all(ShioriSpacing.cardPadding)` (`36.0`).
  final EdgeInsetsGeometry? padding;

  /// Corner rounding radius in logical pixels (defaults to `28.0`).
  final double borderRadius;

  /// Explicit background fill overriding the ambient [ShioriSurfaceScope].
  final Color? backgroundColor;

  /// Explicit idle border color overriding `colors.borderGold`.
  final Color? borderColor;

  /// Whether to paint a whisper-thin monochrome curved arc at the top-left corner.
  final bool showVine;

  /// Whether to render whisper-thin monochrome curved arcs at all four corners.
  final bool cornerOrnaments;

  /// Enables hover bloom and vine rotation even when [onTap] is `null`.
  final bool hoverable;

  /// Optional tap callback enabling interactive press, focus, and semantics.
  final VoidCallback? onTap;

  /// Optional screen-reader label describing this card.
  final String? semanticLabel;

  @override
  State<ShioriCard> createState() => _ShioriCardState();
}

class _ShioriCardState extends State<ShioriCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hoverController;
  late final CurvedAnimation _hoverCurve;
  bool _isHovered = false;
  bool _isFocused = false;
  bool _isPressed = false;

  bool get _canHover => widget.hoverable || widget.onTap != null;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: ShioriMotion.bloomDuration,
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
      ShioriMotion.bloomDuration,
    );
  }

  @override
  void didUpdateWidget(covariant ShioriCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_canHover && _hoverController.value > 0.0) {
      _isHovered = false;
      _isFocused = false;
      _isPressed = false;
      _syncHoverAnimation(false);
    }
  }

  @override
  void dispose() {
    _hoverCurve.dispose();
    _hoverController.dispose();
    super.dispose();
  }

  void _syncHoverAnimation(bool active) {
    if (!mounted) return;
    final Duration duration = ShioriMotion.resolveDuration(
      context,
      ShioriMotion.bloomDuration,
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

  void _handleHoverChange(bool hovered) {
    if (!_canHover) return;
    if (_isHovered == hovered) return;
    setState(() => _isHovered = hovered);
    _syncHoverAnimation(_isHovered || _isFocused);
  }

  void _handleFocusChange(bool focused) {
    if (widget.onTap == null) return;
    if (_isFocused == focused) return;
    setState(() => _isFocused = focused);
    _syncHoverAnimation(_isHovered || _isFocused);
  }

  void _handlePressChange(bool pressed) {
    if (widget.onTap == null) return;
    if (_isPressed == pressed) return;
    setState(() => _isPressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriSurfaceLevel nextLevel = ShioriSurfaceScope.of(context).next;
    final Color surfaceColor =
        widget.backgroundColor ?? nextLevel.resolveColor(colors);
    final Color idleBorder = widget.borderColor ?? colors.borderGold;
    final Color hoverBorder = widget.borderColor != null
        ? Color.lerp(widget.borderColor!, colors.borderGoldHover, 0.45) ??
              colors.borderGoldHover
        : colors.borderGoldHover;
    final BorderRadius radius = BorderRadius.circular(widget.borderRadius);
    final EdgeInsetsGeometry resolvedPadding =
        widget.padding ?? const EdgeInsets.all(ShioriSpacing.cardPadding);
    final bool interactive = widget.onTap != null;
    final Duration scaleDuration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 180),
    );

    final List<Widget> sections = <Widget>[
      if (widget.header != null) widget.header!,
      if (widget.header != null) const SizedBox(height: ShioriSpacing.md),
      widget.child,
      if (widget.footer != null) const SizedBox(height: ShioriSpacing.md),
      if (widget.footer != null) widget.footer!,
    ];

    Widget cardBody = AnimatedBuilder(
      animation: _hoverCurve,
      builder: (BuildContext context, Widget? content) {
        final double t = _hoverCurve.value;
        final Color currentBorder =
            Color.lerp(idleBorder, hoverBorder, t) ?? idleBorder;
        final List<BoxShadow> currentShadows = ShioriShadows.lerpList(
          ShioriShadows.softForest(colors),
          ShioriShadows.goldBloom(colors),
          t,
        );
        final double bloomAlpha = (colors.isDark ? 0.06 : 0.03) * t;
        final Color arcColor = colors.ink.withValues(alpha: 0.14 + t * 0.08);

        return DecoratedBox(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: radius,
            border: Border.all(color: currentBorder, width: 1.0),
            boxShadow: currentShadows,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              fit: StackFit.passthrough,
              children: <Widget>[
                if (t > 0.001)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(-0.75, -0.75),
                            radius: 1.65,
                            colors: <Color>[
                              colors.primary.withValues(alpha: bloomAlpha),
                              colors.primary.withValues(alpha: 0.0),
                            ],
                            stops: const <double>[0.0, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                if (widget.cornerOrnaments)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _CardCornerOrnamentsPainter(
                          color: arcColor,
                          borderRadius: widget.borderRadius,
                        ),
                      ),
                    ),
                  ),
                if (widget.showVine)
                  Positioned(
                    top: 0.0,
                    left: 0.0,
                    child: IgnorePointer(
                      child: CustomPaint(
                        size: const Size(64.0, 64.0),
                        painter: _ClimbingVinePainter(
                          color: arcColor,
                        ),
                      ),
                    ),
                  ),
                ?content,
              ],
            ),
          ),
        );
      },
      child: ShioriSurfaceScope(
        level: nextLevel,
        child: Padding(
          padding: resolvedPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: sections,
          ),
        ),
      ),
    );

    if (interactive) {
      cardBody = AnimatedScale(
        scale: _isPressed ? ShioriMotion.pressScale : 1.0,
        duration: scaleDuration,
        curve: ShioriMotion.gentleCurve,
        child: cardBody,
      );

      cardBody = FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: _handleHoverChange,
        onShowFocusHighlight: _handleFocusChange,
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
          onTapDown: (_) => _handlePressChange(true),
          onTapUp: (_) => _handlePressChange(false),
          onTapCancel: () => _handlePressChange(false),
          onTap: widget.onTap,
          child: cardBody,
        ),
      );
    } else if (widget.hoverable) {
      cardBody = MouseRegion(
        onEnter: (_) => _handleHoverChange(true),
        onExit: (_) => _handleHoverChange(false),
        child: cardBody,
      );
    }

    return Semantics(
      container: true,
      button: interactive,
      enabled: interactive ? true : null,
      label: widget.semanticLabel,
      onTap: interactive ? widget.onTap : null,
      child: cardBody,
    );
  }
}

class _ClimbingVinePainter extends CustomPainter {
  const _ClimbingVinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double span = math.min(size.width, size.height);
    if (span < 12.0) return;

    const double inset = 10.0;
    final double arcEnd = (span - inset).clamp(16.0, 52.0);
    final Path arc = Path()
      ..moveTo(arcEnd, inset)
      ..cubicTo(
        inset + (arcEnd - inset) * 0.42,
        inset,
        inset,
        inset + (arcEnd - inset) * 0.42,
        inset,
        arcEnd,
      );

    canvas.drawPath(
      arc,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ClimbingVinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _CardCornerOrnamentsPainter extends CustomPainter {
  const _CardCornerOrnamentsPainter({
    required this.color,
    required this.borderRadius,
  });

  final Color color;
  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final double minDim = math.min(size.width, size.height);
    if (minDim < 56.0) return;

    final double arcSize = (minDim * 0.20).clamp(20.0, 38.0);
    final Path arc = Path()
      ..moveTo(arcSize, 0.0)
      ..cubicTo(arcSize * 0.42, 0.0, 0.0, arcSize * 0.42, 0.0, arcSize);

    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..strokeCap = StrokeCap.round;

    final double inset = (borderRadius * 0.24).clamp(6.0, 12.0);
    final List<({Offset origin, double sx, double sy})> corners =
        <({Offset origin, double sx, double sy})>[
          (origin: Offset(inset, inset), sx: 1.0, sy: 1.0),
          (origin: Offset(size.width - inset, inset), sx: -1.0, sy: 1.0),
          (origin: Offset(inset, size.height - inset), sx: 1.0, sy: -1.0),
          (
            origin: Offset(size.width - inset, size.height - inset),
            sx: -1.0,
            sy: -1.0,
          ),
        ];

    for (final corner in corners) {
      canvas
        ..save()
        ..translate(corner.origin.dx, corner.origin.dy)
        ..scale(corner.sx, corner.sy)
        ..drawPath(arc, paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CardCornerOrnamentsPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderRadius != borderRadius;
  }
}
