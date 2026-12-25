import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// An organic botanical toggle switch (`56x32`) whose thumb is a custom-painted
/// 5-petal blossom medallion.
///
/// When toggled on over `550ms` ([ShioriMotion.unfurlCurve]), the closed sage
/// bud glides across the capsule track, rotates `72°` (`2π/5`), and unfurls
/// into a gilded blossom with a luminous golden stamen core and soft aura.
class ShioriSwitch extends StatefulWidget {
  const ShioriSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.subtitle,
    this.activeColor,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
  });

  /// Whether the switch is currently toggled on.
  final bool value;

  /// Called with the negated value when toggled. When `null`, the switch is
  /// treated as disabled.
  final ValueChanged<bool>? onChanged;

  /// Optional primary label rendered beside the switch.
  final String? label;

  /// Optional italic secondary caption rendered below [label].
  final String? subtitle;

  /// Optional active track tint override. Defaults to `colors.primary`.
  final Color? activeColor;

  /// Whether the switch accepts user interaction.
  final bool enabled;

  /// Optional external focus node for keyboard navigation.
  final FocusNode? focusNode;

  /// Whether the switch requests focus automatically on mount.
  final bool autofocus;

  @override
  State<ShioriSwitch> createState() => _ShioriSwitchState();
}

class _ShioriSwitchState extends State<ShioriSwitch>
    with TickerProviderStateMixin {
  static const double _trackWidth = 56.0;
  static const double _trackHeight = 32.0;

  late final AnimationController _toggleController;
  late final AnimationController _hoverController;
  late final CurvedAnimation _toggleAnimation;
  late final CurvedAnimation _hoverAnimation;

  bool _isHovered = false;
  bool _isFocused = false;
  bool _isPressed = false;

  bool get _isInteractive => widget.enabled && widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    _toggleController = AnimationController(
      vsync: this,
      duration: ShioriMotion.unfurlDuration,
      value: widget.value ? 1.0 : 0.0,
    );
    _toggleAnimation = CurvedAnimation(
      parent: _toggleController,
      curve: ShioriMotion.unfurlCurve,
    );

    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _hoverAnimation = CurvedAnimation(
      parent: _hoverController,
      curve: ShioriMotion.gentleCurve,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Duration toggleDuration =
        ShioriMotion.resolveDuration(context, ShioriMotion.unfurlDuration);
    final Duration hoverDuration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 240),
    );
    _toggleController.duration = toggleDuration;
    _hoverController.duration = hoverDuration;

    if (toggleDuration == Duration.zero) {
      _toggleController.value = widget.value ? 1.0 : 0.0;
    }
    if (hoverDuration == Duration.zero) {
      _hoverController.value =
          (_isInteractive && (_isHovered || _isFocused)) ? 1.0 : 0.0;
    }
  }

  @override
  void didUpdateWidget(ShioriSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      final Duration duration =
          ShioriMotion.resolveDuration(context, ShioriMotion.unfurlDuration);
      if (duration == Duration.zero) {
        _toggleController.value = widget.value ? 1.0 : 0.0;
      } else if (widget.value) {
        _toggleController.forward();
      } else {
        _toggleController.reverse();
      }
    }
    if (!_isInteractive && (_isHovered || _isPressed)) {
      _isHovered = false;
      _isPressed = false;
      _animateHover();
    }
  }

  @override
  void dispose() {
    _toggleAnimation.dispose();
    _hoverAnimation.dispose();
    _toggleController.dispose();
    _hoverController.dispose();
    super.dispose();
  }

  void _animateHover() {
    final bool target = _isInteractive && (_isHovered || _isFocused);
    final Duration duration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 240),
    );
    if (duration == Duration.zero) {
      _hoverController.value = target ? 1.0 : 0.0;
    } else if (target) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  void _handleToggle() {
    if (!_isInteractive) {
      return;
    }
    widget.onChanged!(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography text = theme.typography;
    final bool isDark = colors.brightness == Brightness.dark;
    final Color effectiveActive = widget.activeColor ?? colors.primary;
    final TextDirection textDirection =
        Directionality.maybeOf(context) ?? TextDirection.ltr;

    final Widget track = AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        _toggleAnimation,
        _hoverAnimation,
      ]),
      builder: (BuildContext context, Widget? _) {
        final double t = _toggleAnimation.value.clamp(0.0, 1.0);
        final double hoverT = _hoverAnimation.value.clamp(0.0, 1.0);
        final double pressScale = _isPressed ? 0.96 : 1.0;

        return Transform.scale(
          scale: pressScale,
          child: SizedBox(
            width: _trackWidth,
            height: _trackHeight,
            child: CustomPaint(
              painter: _ShioriSwitchPainter(
                progress: t,
                hoverProgress: hoverT,
                isFocused: _isFocused && _isInteractive,
                colors: colors,
                activeColor: effectiveActive,
                isDark: isDark,
                textDirection: textDirection,
              ),
            ),
          ),
        );
      },
    );

    final Widget rowContent;
    if (widget.label != null || widget.subtitle != null) {
      rowContent = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          track,
          const SizedBox(width: ShioriSpacing.sm + 4.0),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (widget.label != null)
                  Text(
                    widget.label!,
                    style: text.body.copyWith(
                      color: _isInteractive ? colors.ink : colors.inkSubtle,
                      height: 1.3,
                    ),
                  ),
                if (widget.subtitle != null) ...<Widget>[
                  const SizedBox(height: 2.0),
                  Text(
                    widget.subtitle!,
                    style: text.captionItalic.copyWith(
                      color:
                          _isInteractive ? colors.inkMuted : colors.inkSubtle,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    } else {
      rowContent = track;
    }

    return Semantics(
      toggled: widget.value,
      enabled: _isInteractive,
      label: widget.label,
      onTap: _isInteractive ? _handleToggle : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: _isInteractive,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus && _isInteractive,
        mouseCursor: _isInteractive
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _handleToggle();
              return null;
            },
          ),
        },
        onShowHoverHighlight: (bool hovered) {
          if (_isHovered != hovered) {
            setState(() {
              _isHovered = hovered;
            });
            _animateHover();
          }
        },
        onShowFocusHighlight: (bool focused) {
          if (_isFocused != focused) {
            setState(() {
              _isFocused = focused;
            });
            _animateHover();
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _isInteractive ? _handleToggle : null,
          onTapDown: _isInteractive
              ? (_) => setState(() => _isPressed = true)
              : null,
          onTapUp: _isInteractive
              ? (_) => setState(() => _isPressed = false)
              : null,
          onTapCancel: _isInteractive
              ? () => setState(() => _isPressed = false)
              : null,
          child: AnimatedOpacity(
            opacity: _isInteractive ? 1.0 : 0.52,
            duration: ShioriMotion.resolveDuration(
              context,
              const Duration(milliseconds: 220),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: rowContent,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShioriSwitchPainter extends CustomPainter {
  const _ShioriSwitchPainter({
    required this.progress,
    required this.hoverProgress,
    required this.isFocused,
    required this.colors,
    required this.activeColor,
    required this.isDark,
    required this.textDirection,
  });

  final double progress;
  final double hoverProgress;
  final bool isFocused;
  final ShioriColorScheme colors;
  final Color activeColor;
  final bool isDark;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final double h = size.height;
    final double w = size.width;
    final double r = h * 0.5;
    final Rect trackRect = Offset.zero & size;
    final RRect trackRRect = RRect.fromRectAndRadius(
      trackRect,
      Radius.circular(r),
    );

    // Outer ambient bloom when active, hovered, or keyboard-focused.
    final double auraIntensity =
        math.max(progress * 0.72, hoverProgress * 0.56).clamp(0.0, 1.0);
    if (auraIntensity > 0.01) {
      final Paint auraPaint = Paint()
        ..color = colors.auraGold.withValues(
          alpha: (colors.auraGold.a * auraIntensity * 0.85).clamp(0.0, 1.0),
        )
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          lerpDouble(5.0, 11.0, auraIntensity)!,
        );
      canvas.drawRRect(trackRRect, auraPaint);
    }

    // Track interior crossfading from recessed alcove to botanical tint.
    final Color trackFill = Color.lerp(
      colors.surfaceAlcove,
      activeColor,
      progress,
    )!;
    canvas.drawRRect(trackRRect, Paint()..color = trackFill);

    // Subtle upper watercolor sheen inside active track.
    if (progress > 0.01) {
      final Paint sheenPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            colors.surfaceElevated.withValues(alpha: 0.14 * progress),
            colors.surfaceElevated.withValues(alpha: 0.0),
          ],
        ).createShader(trackRect);
      canvas.drawRRect(trackRRect, sheenPaint);
    }

    // Delicate inner filigree dots indicating resting endpoints.
    final bool isRtl = textDirection == TextDirection.rtl;
    final double leftX = r;
    final double rightX = w - r;
    final double offPipX = isRtl ? leftX : rightX;
    final double onPipX = isRtl ? rightX : leftX;

    if (progress < 0.9) {
      final Paint offPipPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = colors.borderGoldHover.withValues(alpha: 0.65 * (1.0 - progress));
      canvas.drawCircle(Offset(offPipX, r), 3.0, offPipPaint);
    }
    if (progress > 0.1) {
      final Color onPipColor = shioriContrastRatio(activeColor, colors.gold) >= 1.8
          ? colors.gold
          : shioriOnSolidColor(activeColor);
      final Paint onPipPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = onPipColor.withValues(alpha: 0.78 * progress);
      canvas.drawCircle(Offset(onPipX, r), 2.1, onPipPaint);
      final Paint sparkleLine = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85
        ..strokeCap = StrokeCap.round
        ..color = onPipColor.withValues(alpha: 0.56 * progress);
      canvas.drawLine(
        Offset(onPipX - 4.2, r),
        Offset(onPipX + 4.2, r),
        sparkleLine,
      );
      canvas.drawLine(
        Offset(onPipX, r - 4.2),
        Offset(onPipX, r + 4.2),
        sparkleLine,
      );
    }

    // Gilded track rim.
    final Color rimColor = Color.lerp(
      Color.lerp(colors.borderGold, colors.borderGoldHover, hoverProgress)!,
      colors.gold,
      progress,
    )!;
    final double rimWidth = lerpDouble(
      lerpDouble(1.1, 1.35, hoverProgress)!,
      1.6,
      progress,
    )!;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        trackRect.deflate(rimWidth * 0.5),
        Radius.circular(r - rimWidth * 0.5),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimWidth
        ..color = rimColor,
    );

    // Keyboard focus halo ring.
    if (isFocused) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          trackRect.inflate(2.5),
          Radius.circular(r + 2.5),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = colors.gold.withValues(alpha: 0.85),
      );
    }

    // Gliding 5-petal blossom medallion thumb.
    final double startX = isRtl ? rightX : leftX;
    final double endX = isRtl ? leftX : rightX;
    final Offset thumbCenter = Offset(
      lerpDouble(startX, endX, progress)!,
      r,
    );

    // Rotates 72° (2π/5) and blooms open from a tucked sage bud.
    final double rotation =
        -math.pi * 0.5 + progress * ((2.0 * math.pi) / 5.0);
    final double baseRadius = lerpDouble(9.4, 11.8, progress)!;
    final double thumbRadius = baseRadius * (1.0 + 0.06 * hoverProgress);
    final double innerRatio = lerpDouble(0.62, 0.30, progress)!;
    final double petalSpread = lerpDouble(0.50, 0.60, progress)!;

    // Soft thumb elevation & golden aura.
    final Paint thumbShadow = Paint()
      ..color = Color.lerp(colors.auraForest, colors.auraGold, progress)!
          .withValues(alpha: lerpDouble(0.28, 0.55, progress)!)
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        lerpDouble(3.5, 7.0, progress)!,
      );
    canvas.drawCircle(
      thumbCenter.translate(0.0, lerpDouble(1.0, 0.0, progress)!),
      thumbRadius * 0.92,
      thumbShadow,
    );

    final Path blossomPath = buildBlossomPath(
      center: thumbCenter,
      outerRadius: thumbRadius,
      petals: 5,
      innerRadiusRatio: innerRatio,
      petalWidthRatio: petalSpread,
      rotation: rotation,
    );

    final Color offPetalFill = isDark
        ? Color.lerp(colors.surfaceElevated, colors.leaf, 0.28)!
        : Color.lerp(colors.surfaceElevated, colors.leafContainer, 0.68)!;
    final Color onPetalFill = isDark
        ? Color.lerp(colors.ink, colors.gold, 0.22)!
        : colors.surfaceElevated;
    final Color petalFill = Color.lerp(offPetalFill, onPetalFill, progress)!;

    final Color petalRim = Color.lerp(
      colors.leaf.withValues(alpha: isDark ? 0.85 : 0.72),
      colors.gold,
      progress,
    )!;

    canvas.drawPath(blossomPath, Paint()..color = petalFill);
    canvas.drawPath(
      blossomPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = lerpDouble(1.05, 1.35, progress)!
        ..strokeJoin = StrokeJoin.round
        ..color = petalRim,
    );

    // Subtle petal crease lines fanning out as the flower opens.
    if (progress > 0.25) {
      final double creaseAlpha = ((progress - 0.25) / 0.75).clamp(0.0, 1.0);
      final Paint creasePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..strokeCap = StrokeCap.round
        ..color = colors.gold.withValues(alpha: 0.45 * creaseAlpha);
      for (int i = 0; i < 5; i++) {
        final double a = rotation + i * (2.0 * math.pi / 5.0);
        final Offset p0 = thumbCenter + Offset(math.cos(a), math.sin(a)) * 3.8;
        final Offset p1 =
            thumbCenter + Offset(math.cos(a), math.sin(a)) * (thumbRadius * 0.72);
        canvas.drawLine(p0, p1, creasePaint);
      }
    }

    // Golden stamen core blooming inside the blossom.
    final double coreRadius = lerpDouble(2.2, 3.6, progress)!;
    final Color coreColor = Color.lerp(
      colors.leaf.withValues(alpha: 0.65),
      colors.gold,
      progress,
    )!;
    canvas.drawCircle(thumbCenter, coreRadius, Paint()..color = coreColor);
    if (progress > 0.2) {
      canvas.drawCircle(
        thumbCenter.translate(-coreRadius * 0.25, -coreRadius * 0.25),
        coreRadius * 0.36,
        Paint()..color = colors.surfaceElevated.withValues(alpha: 0.72 * progress),
      );
    }
  }

  @override
  bool shouldRepaint(_ShioriSwitchPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.hoverProgress != hoverProgress ||
        oldDelegate.isFocused != isFocused ||
        oldDelegate.colors != colors ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.isDark != isDark ||
        oldDelegate.textDirection != textDirection;
  }
}
