import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// StyleKit *Vine Card* — an organic `32px`-rounded vellum container adorned
/// with a climbing cubic-Bézier botanical vine that gently rotates clockwise
/// and radiates a gilded halo on hover.
class ShioriCard extends StatefulWidget {
  const ShioriCard({
    super.key,
    required this.child,
    this.header,
    this.footer,
    this.padding,
    this.borderRadius = ShioriRadius.card,
    this.backgroundColor,
    this.borderColor,
    this.showVine = true,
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

  /// Corner rounding radius in logical pixels (defaults to `32.0`).
  final double borderRadius;

  /// Explicit background fill overriding the ambient [ShioriSurfaceScope].
  final Color? backgroundColor;

  /// Explicit idle border color overriding `colors.borderGold`.
  final Color? borderColor;

  /// Whether to paint the signature climbing leaf vine at the top-left corner.
  final bool showVine;

  /// Whether to render delicate gilded vine curls at all four corners.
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
        final double bloomAlpha = (colors.isDark ? 0.11 : 0.08) * t;
        final double wisteriaAlpha = (colors.isDark ? 0.08 : 0.06) * t;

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
                              colors.wisteria.withValues(alpha: wisteriaAlpha),
                              colors.primary.withValues(alpha: 0.0),
                            ],
                            stops: const <double>[0.0, 0.45, 1.0],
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
                          color: Color.lerp(
                                colors.borderGold,
                                colors.primary.withValues(alpha: 0.46),
                                0.35 + t * 0.65,
                              ) ??
                              colors.borderGoldHover,
                          secondaryColor: colors.primary.withValues(
                            alpha: 0.18 + t * 0.16,
                          ),
                          borderRadius: widget.borderRadius,
                          opulent:
                              theme.ornamentDensity ==
                              ShioriOrnamentDensity.opulent,
                        ),
                      ),
                    ),
                  ),
                if (widget.showVine)
                  Positioned(
                    top: 0.0,
                    left: 0.0,
                    child: IgnorePointer(
                      child: Transform.rotate(
                        alignment: const Alignment(-0.62, -0.62),
                        angle: ShioriMotion.vineHoverAngle * t,
                        child: CustomPaint(
                          size: const Size(84.0, 96.0),
                          painter: _ClimbingVinePainter(
                            primaryColor: colors.primary,
                            goldColor: colors.gold,
                            hoverProgress: t,
                          ),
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
  const _ClimbingVinePainter({
    required this.primaryColor,
    required this.goldColor,
    required this.hoverProgress,
  });

  final Color primaryColor;
  final Color goldColor;
  final double hoverProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final double vineAlpha = 0.26 + hoverProgress * 0.36;
    final Paint stemPaint = Paint()
      ..color = primaryColor.withValues(alpha: vineAlpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Paint delicatePaint = Paint()
      ..color = primaryColor.withValues(alpha: vineAlpha * 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round;

    final Paint leafFill = Paint()
      ..color = primaryColor.withValues(alpha: vineAlpha * 0.45)
      ..style = PaintingStyle.fill;

    final Paint leafEdge = Paint()
      ..color = primaryColor.withValues(alpha: vineAlpha * 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..strokeJoin = StrokeJoin.round;

    final Paint dewFill = Paint()
      ..color = goldColor.withValues(alpha: 0.56 + hoverProgress * 0.34)
      ..style = PaintingStyle.fill;

    // Graceful cubic-Bézier vine sweeping from upper edge down the left margin.
    final Path mainStem = Path()
      ..moveTo(58.0, 6.0)
      ..cubicTo(32.0, 4.0, 12.0, 18.0, 14.0, 42.0)
      ..cubicTo(16.0, 64.0, 8.0, 74.0, 18.0, 88.0);

    // Secondary curling tendril tucked near the top shoulder.
    final Path tendril = Path()
      ..moveTo(26.0, 12.0)
      ..cubicTo(34.0, 20.0, 28.0, 31.0, 36.0, 32.0)
      ..cubicTo(42.0, 33.0, 44.0, 26.0, 39.0, 24.0);

    canvas
      ..drawPath(mainStem, stemPaint)
      ..drawPath(tendril, delicatePaint);

    // Three tapering asymmetric Art Nouveau leaves along the vine.
    final List<({Offset base, Offset tip, double width, double bend})> leaves =
        <({Offset base, Offset tip, double width, double bend})>[
          (
            base: const Offset(39.0, 7.0),
            tip: const Offset(62.0, 18.0),
            width: 0.44,
            bend: -0.14,
          ),
          (
            base: const Offset(15.0, 29.0),
            tip: const Offset(34.0, 45.0),
            width: 0.46,
            bend: 0.16,
          ),
          (
            base: const Offset(13.0, 58.0),
            tip: const Offset(27.0, 76.0),
            width: 0.42,
            bend: -0.12,
          ),
        ];

    for (final leaf in leaves) {
      final Path blade = buildNouveauLeafPath(
        base: leaf.base,
        tip: leaf.tip,
        widthFactor: leaf.width,
        curveOffset: leaf.bend,
      );
      canvas
        ..drawPath(blade, leafFill)
        ..drawPath(blade, leafEdge);

      // Subtle central midrib vein running most of the leaf length.
      final Offset midEnd =
          Offset.lerp(leaf.base, leaf.tip, 0.78) ?? leaf.tip;
      final Offset perp = Offset(
        -(leaf.tip.dy - leaf.base.dy),
        leaf.tip.dx - leaf.base.dx,
      );
      final double len = perp.distance;
      final Offset ctrl =
          (Offset.lerp(leaf.base, leaf.tip, 0.42) ?? leaf.base) +
          (len > 1e-4 ? (perp / len) * (len * leaf.bend * 0.45) : Offset.zero);
      final Path midrib = Path()
        ..moveTo(leaf.base.dx, leaf.base.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, midEnd.dx, midEnd.dy);
      canvas.drawPath(
        midrib,
        Paint()
          ..color = primaryColor.withValues(alpha: vineAlpha * 0.50)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6
          ..strokeCap = StrokeCap.round,
      );
    }

    // Tiny sunlit dewdrop pinpoint buds tipping the vine and tendril.
    canvas
      ..drawCircle(const Offset(18.0, 88.0), 1.7, dewFill)
      ..drawCircle(const Offset(39.0, 24.0), 1.25, dewFill)
      ..drawCircle(const Offset(58.0, 6.0), 1.15, dewFill);
  }

  @override
  bool shouldRepaint(covariant _ClimbingVinePainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.goldColor != goldColor ||
        oldDelegate.hoverProgress != hoverProgress;
  }
}

class _CardCornerOrnamentsPainter extends CustomPainter {
  const _CardCornerOrnamentsPainter({
    required this.color,
    required this.secondaryColor,
    required this.borderRadius,
    required this.opulent,
  });

  final Color color;
  final Color secondaryColor;
  final double borderRadius;
  final bool opulent;

  @override
  void paint(Canvas canvas, Size size) {
    final double minDim = math.min(size.width, size.height);
    if (minDim < 56.0) return;

    final double curlSize = (minDim * 0.24).clamp(24.0, 44.0);
    final Path curl = buildCornerVinePath(size: curlSize, margin: 6.0);
    final Path secondary = opulent
        ? buildSecondaryCornerStemPath(size: curlSize, margin: 6.0)
        : Path();

    final Paint primaryPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Paint secondaryPaint = Paint()
      ..color = secondaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;

    final double inset = (borderRadius * 0.22).clamp(2.0, 8.0);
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
        ..drawPath(curl, primaryPaint);
      if (opulent) {
        canvas.drawPath(secondary, secondaryPaint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CardCornerOrnamentsPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.secondaryColor != secondaryColor ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.opulent != opulent;
  }
}
