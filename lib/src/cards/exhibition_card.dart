import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Alphonse Mucha-inspired exhibition poster card featuring an arched top
/// artwork header, a floating gilded ribbon badge, serif/Fangsong typography,
/// a sinusoidal golden divider, and footer action slot.
class ShioriExhibitionCard extends StatefulWidget {
  const ShioriExhibitionCard({
    super.key,
    required this.title,
    this.subtitle,
    this.badgeText,
    this.artwork,
    this.body,
    this.footer,
    this.artworkHeight = 190.0,
    this.archHeightRatio = 0.36,
    this.padding = const EdgeInsets.fromLTRB(
      ShioriSpacing.lg,
      ShioriSpacing.lg,
      ShioriSpacing.lg,
      ShioriSpacing.lg,
    ),
    this.borderRadius = ShioriRadius.card,
    this.hoverable = false,
    this.onTap,
    this.semanticLabel,
  });

  /// Primary poster heading rendered in display serif typography.
  final String title;

  /// Optional italic / Fangsong editorial subtitle.
  final String? subtitle;

  /// Optional gilded ribbon badge label floating along the arch seam.
  final String? badgeText;

  /// Optional artwork or illustration rendered inside the arched header.
  ///
  /// When omitted, a procedural botanical sunburst backdrop is painted.
  final Widget? artwork;

  /// Optional body description or content slot beneath the wave divider.
  final Widget? body;

  /// Optional footer action row placed at the bottom of the poster card.
  final Widget? footer;

  /// Height of the arched top header region in logical pixels.
  final double artworkHeight;

  /// Fraction of [artworkHeight] occupied by the arched vault crown.
  final double archHeightRatio;

  /// Inner padding around the textual lower half of the poster card.
  final EdgeInsetsGeometry padding;

  /// Outer corner rounding radius in logical pixels (defaults to `32.0`).
  final double borderRadius;

  /// Enables hover glow and artwork lift even when [onTap] is `null`.
  final bool hoverable;

  /// Optional tap callback enabling interactive focus, press, and semantics.
  final VoidCallback? onTap;

  /// Optional screen-reader label for the poster card.
  final String? semanticLabel;

  @override
  State<ShioriExhibitionCard> createState() => _ShioriExhibitionCardState();
}

class _ShioriExhibitionCardState extends State<ShioriExhibitionCard>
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
  void didUpdateWidget(covariant ShioriExhibitionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_canHover && _hoverController.value > 0.0) {
      _isHovered = false;
      _isFocused = false;
      _isPressed = false;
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

  void _setHovered(bool value) {
    if (!_canHover || _isHovered == value) return;
    setState(() => _isHovered = value);
    _syncHover(_isHovered || _isFocused);
  }

  void _setFocused(bool value) {
    if (widget.onTap == null || _isFocused == value) return;
    setState(() => _isFocused = value);
    _syncHover(_isHovered || _isFocused);
  }

  void _setPressed(bool value) {
    if (widget.onTap == null || _isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    final ShioriSurfaceLevel nextLevel = ShioriSurfaceScope.of(context).next;
    final Color surfaceColor = nextLevel.resolveColor(colors);
    final BorderRadius outerRadius = BorderRadius.circular(widget.borderRadius);
    final bool interactive = widget.onTap != null;
    final bool hasBadge =
        widget.badgeText != null && widget.badgeText!.trim().isNotEmpty;
    final Duration scaleDuration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 180),
    );

    final Color badgeBg = Color.lerp(
      colors.surfaceElevated,
      colors.primaryContainer,
      colors.isDark ? 0.42 : 0.45,
    )!;
    final Color badgeInk = shioriEnsureContrast(
      colors.primary,
      badgeBg,
      minContrast: 4.5,
      preferLighter: colors.isDark,
    );

    Widget content = AnimatedBuilder(
      animation: _hoverCurve,
      builder: (BuildContext context, Widget? lowerSlot) {
        final double t = _hoverCurve.value;
        final Color borderColor =
            Color.lerp(colors.borderGold, colors.borderGoldHover, t) ??
            colors.borderGold;
        final Color archStrokeColor =
            Color.lerp(colors.borderGold, colors.borderGoldHover, 0.35 + t * 0.65) ??
            colors.borderGoldHover;
        final List<BoxShadow> shadows = ShioriShadows.lerpList(
          ShioriShadows.softForest(colors),
          ShioriShadows.goldBloom(colors),
          t,
        );
        final double bloomAlpha = (colors.isDark ? 0.06 : 0.035) * t;
        final double artworkScale = 1.0 + t * 0.025;

        return DecoratedBox(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: outerRadius,
            border: Border.all(color: borderColor, width: 1.0),
            boxShadow: shadows,
          ),
          child: ClipRRect(
            borderRadius: outerRadius,
            child: Stack(
              fit: StackFit.passthrough,
              children: <Widget>[
                if (t > 0.001)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(0.0, -0.65),
                            radius: 1.4,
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
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        ShioriSpacing.sm + 4.0,
                        ShioriSpacing.sm + 4.0,
                        ShioriSpacing.sm + 4.0,
                        0.0,
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.bottomCenter,
                        children: <Widget>[
                          SizedBox(
                            height: widget.artworkHeight,
                            width: double.infinity,
                            child: Stack(
                              fit: StackFit.expand,
                              children: <Widget>[
                                ClipPath(
                                  clipper: ShioriArchClipper(
                                    archHeightRatio: widget.archHeightRatio,
                                    bottomRadius: 16.0,
                                  ),
                                  child: Transform.scale(
                                    scale: artworkScale,
                                    child:
                                        widget.artwork ??
                                        _DefaultMuchaArtwork(
                                          colors: colors,
                                          hoverProgress: t,
                                        ),
                                  ),
                                ),
                                IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: ShapeDecoration(
                                      shape: ShioriArchBorder(
                                        archHeightRatio: widget.archHeightRatio,
                                        bottomRadius: 16.0,
                                        side: BorderSide(
                                          color: archStrokeColor,
                                          width: 0.85,
                                        ),
                                        doubleRule: false,
                                        showSpandrels: false,
                                        showCornerBuds: false,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (hasBadge)
                            Positioned(
                              bottom: -13.0,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: badgeBg.withValues(alpha: 0.92),
                                  borderRadius: ShioriRadius.pillBorder,
                                  border: Border.all(
                                    color: colors.borderGold,
                                    width: 0.85,
                                  ),
                                  boxShadow: <BoxShadow>[
                                    BoxShadow(
                                      color: colors.auraForest.withValues(
                                        alpha: colors.auraForest.a * 0.5,
                                      ),
                                      blurRadius: 10.0,
                                      offset: const Offset(0.0, 2.0),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: ShioriSpacing.md,
                                    vertical: 5.0,
                                  ),
                                  child: Text(
                                    widget.badgeText!,
                                    style: text.rubric.copyWith(
                                      color: badgeInk,
                                      fontSize: 11.0,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (hasBadge) const SizedBox(height: ShioriSpacing.sm + 4.0),
                    ?lowerSlot,
                  ],
                ),
              ],
            ),
          ),
        );
      },
      child: ShioriSurfaceScope(
        level: nextLevel,
        child: Padding(
          padding: widget.padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: text.title.copyWith(fontSize: 22.0),
              ),
              if (widget.subtitle != null &&
                  widget.subtitle!.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: ShioriSpacing.xs + 2.0),
                Text(
                  widget.subtitle!,
                  textAlign: TextAlign.center,
                  style: text.captionItalic.copyWith(fontSize: 15.0),
                ),
              ],
              const SizedBox(height: ShioriSpacing.md),
              ColoredBox(
                color: colors.borderGold,
                child: const SizedBox(height: 0.85, width: double.infinity),
              ),
              if (widget.body != null) ...<Widget>[
                const SizedBox(height: ShioriSpacing.md),
                DefaultTextStyle.merge(
                  style: text.bodySm.copyWith(color: colors.ink),
                  textAlign: TextAlign.center,
                  child: widget.body!,
                ),
              ],
              if (widget.footer != null) ...<Widget>[
                const SizedBox(height: ShioriSpacing.lg),
                widget.footer!,
              ],
            ],
          ),
        ),
      ),
    );

    if (interactive) {
      content = AnimatedScale(
        scale: _isPressed ? ShioriMotion.pressScale : 1.0,
        duration: scaleDuration,
        curve: ShioriMotion.gentleCurve,
        child: content,
      );

      content = FocusableActionDetector(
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
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: widget.onTap,
          child: content,
        ),
      );
    } else if (widget.hoverable) {
      content = MouseRegion(
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: content,
      );
    }

    return Semantics(
      container: true,
      button: interactive,
      enabled: interactive ? true : null,
      label: widget.semanticLabel,
      onTap: interactive ? widget.onTap : null,
      child: content,
    );
  }
}

class _DefaultMuchaArtwork extends StatelessWidget {
  const _DefaultMuchaArtwork({
    required this.colors,
    required this.hoverProgress,
  });

  final ShioriColorScheme colors;
  final double hoverProgress;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DefaultMuchaArtworkPainter(
        colors: colors,
        hoverProgress: hoverProgress,
      ),
    );
  }
}

class _DefaultMuchaArtworkPainter extends CustomPainter {
  const _DefaultMuchaArtworkPainter({
    required this.colors,
    required this.hoverProgress,
  });

  final ShioriColorScheme colors;
  final double hoverProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect bounds = Offset.zero & size;
    final Offset center = Offset(size.width * 0.5, size.height * 0.48);

    // Calm tonal vertical architectural arch gradient.
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color.lerp(
              colors.surfaceAlcove,
              colors.primaryContainer,
              colors.isDark ? 0.28 : 0.34,
            )!,
            colors.surfaceAlcove,
            colors.surface,
          ],
          stops: const <double>[0.0, 0.62, 1.0],
        ).createShader(bounds),
    );

    final double ringR = math.min(size.width, size.height) * 0.34;

    // Quiet central ambient spotlight.
    canvas.drawCircle(
      center,
      ringR * 1.15,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            colors.primary.withValues(
              alpha: (colors.isDark ? 0.11 : 0.06) + hoverProgress * 0.03,
            ),
            colors.primary.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: ringR * 1.15)),
    );

    // Minimal celestial hairline rings (zero sunburst/flower clutter).
    final Paint outerArcPaint = Paint()
      ..color = Color.lerp(
        colors.borderGold,
        colors.borderGoldHover,
        0.25 + hoverProgress * 0.45,
      )!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;

    final Paint innerArcPaint = Paint()
      ..color = colors.borderGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..strokeCap = StrokeCap.round;

    final Rect outerRect = Rect.fromCircle(center: center, radius: ringR);
    final Rect innerRect = Rect.fromCircle(center: center, radius: ringR * 0.72);

    canvas
      ..drawArc(outerRect, -math.pi * 0.82, math.pi * 0.64, false, outerArcPaint)
      ..drawArc(outerRect, math.pi * 0.18, math.pi * 0.64, false, outerArcPaint)
      ..drawArc(innerRect, -math.pi * 0.28, math.pi * 0.56, false, innerArcPaint)
      ..drawArc(innerRect, math.pi * 0.72, math.pi * 0.56, false, innerArcPaint);

    // Single whisper-thin horizontal horizon rule & 2 tiny cardinal points.
    final Paint pointPaint = Paint()
      ..color = colors.borderGoldHover.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;
    for (final Offset offset in <Offset>[
      Offset(center.dx, center.dy - ringR),
      Offset(center.dx, center.dy + ringR),
    ]) {
      final Path d = Path()
        ..moveTo(offset.dx, offset.dy - 2.0)
        ..lineTo(offset.dx + 2.0, offset.dy)
        ..lineTo(offset.dx, offset.dy + 2.0)
        ..lineTo(offset.dx - 2.0, offset.dy)
        ..close();
      canvas.drawPath(d, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DefaultMuchaArtworkPainter oldDelegate) {
    return oldDelegate.colors != colors ||
        oldDelegate.hoverProgress != hoverProgress;
  }
}
