import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme_barrel.dart';

/// A clean `48x28` stadium toggle switch with a pure `#FFFFFF` porcelain thumb
/// and smooth glide motion.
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
  static const double _trackWidth = 48.0;
  static const double _trackHeight = 28.0;
  static const Duration _toggleDuration = Duration(milliseconds: 320);

  late final AnimationController _toggleController;
  late final AnimationController _hoverController;
  late final AnimationController _pressController;
  late final CurvedAnimation _toggleAnimation;
  late final CurvedAnimation _hoverAnimation;
  late final CurvedAnimation _pressAnimation;

  bool _isHovered = false;
  bool _isFocused = false;
  bool _isPressed = false;

  bool get _isInteractive => widget.enabled && widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    _toggleController = AnimationController(
      vsync: this,
      duration: _toggleDuration,
      value: widget.value ? 1.0 : 0.0,
    );
    _toggleAnimation = CurvedAnimation(
      parent: _toggleController,
      curve: ShioriMotion.unfurlCurve,
      reverseCurve: ShioriMotion.unfurlCurve.flipped,
    );

    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _hoverAnimation = CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOutCubic,
    );

    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
    );
    _pressAnimation = CurvedAnimation(
      parent: _pressController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Duration toggleDuration =
        ShioriMotion.resolveDuration(context, _toggleDuration);
    final Duration hoverDuration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 220),
    );
    final Duration pressDuration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 140),
    );
    _toggleController.duration = toggleDuration;
    _hoverController.duration = hoverDuration;
    _pressController.duration = pressDuration;

    if (toggleDuration == Duration.zero) {
      _toggleController.value = widget.value ? 1.0 : 0.0;
    }
    if (hoverDuration == Duration.zero) {
      _hoverController.value =
          (_isInteractive && (_isHovered || _isFocused)) ? 1.0 : 0.0;
    }
    if (pressDuration == Duration.zero) {
      _pressController.value = (_isInteractive && _isPressed) ? 1.0 : 0.0;
    }
  }

  @override
  void didUpdateWidget(ShioriSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      final Duration duration =
          ShioriMotion.resolveDuration(context, _toggleDuration);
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
      _animatePress();
    }
  }

  @override
  void dispose() {
    _toggleAnimation.dispose();
    _hoverAnimation.dispose();
    _pressAnimation.dispose();
    _toggleController.dispose();
    _hoverController.dispose();
    _pressController.dispose();
    super.dispose();
  }

  void _animateHover() {
    final bool target = _isInteractive && (_isHovered || _isFocused);
    final Duration duration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 220),
    );
    if (duration == Duration.zero) {
      _hoverController.value = target ? 1.0 : 0.0;
    } else if (target) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  void _animatePress() {
    final bool target = _isInteractive && _isPressed;
    final Duration duration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 140),
    );
    if (duration == Duration.zero) {
      _pressController.value = target ? 1.0 : 0.0;
    } else if (target) {
      _pressController.forward();
    } else {
      _pressController.reverse();
    }
  }

  void _setPressed(bool pressed) {
    if (_isPressed != pressed) {
      setState(() => _isPressed = pressed);
      _animatePress();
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
        _pressAnimation,
      ]),
      builder: (BuildContext context, Widget? _) {
        final double t = _toggleAnimation.value.clamp(0.0, 1.0);
        final double hoverT = _hoverAnimation.value.clamp(0.0, 1.0);
        final double pressT = _pressAnimation.value.clamp(0.0, 1.0);

        return SizedBox(
          width: _trackWidth,
          height: _trackHeight,
          child: CustomPaint(
            painter: _ShioriSwitchPainter(
              progress: t,
              hoverProgress: hoverT,
              pressProgress: pressT,
              isFocused: _isFocused && _isInteractive,
              colors: colors,
              activeColor: effectiveActive,
              isDark: isDark,
              textDirection: textDirection,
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
          onTapDown: _isInteractive ? (_) => _setPressed(true) : null,
          onTapUp: _isInteractive ? (_) => _setPressed(false) : null,
          onTapCancel: _isInteractive ? () => _setPressed(false) : null,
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
    required this.pressProgress,
    required this.isFocused,
    required this.colors,
    required this.activeColor,
    required this.isDark,
    required this.textDirection,
  });

  final double progress;
  final double hoverProgress;
  final double pressProgress;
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

    // Subtle hover/active ambient glow.
    final double auraIntensity =
        math.max(progress * 0.55, hoverProgress * 0.65).clamp(0.0, 1.0);
    if (auraIntensity > 0.01) {
      canvas.drawRRect(
        trackRRect,
        Paint()
          ..color = activeColor.withValues(
            alpha: ((isDark ? 0.22 : 0.14) * auraIntensity).clamp(0.0, 1.0),
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0),
      );
    }

    // Track interior crossfading from recessed alcove to vibrant primary.
    final Color trackFill = Color.lerp(
      colors.surfaceAlcove,
      activeColor,
      progress,
    )!;
    canvas.drawRRect(trackRRect, Paint()..color = trackFill);

    // Quiet top sheen inside the active track.
    if (progress > 0.01) {
      canvas.drawRRect(
        trackRRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              const Color(0xFFFFFFFF).withValues(alpha: 0.14 * progress),
              const Color(0xFFFFFFFF).withValues(alpha: 0.0),
            ],
          ).createShader(trackRect),
      );
    }

    // Crisp hairline track rim (reinforced slightly on off track so it reads clearly).
    final Color offRim = colors.borderGold.withValues(
      alpha: math.max(colors.borderGold.a, isDark ? 0.18 : 0.14),
    );
    final Color rimColor = Color.lerp(
      Color.lerp(
        offRim,
        activeColor.withValues(alpha: 0.42),
        hoverProgress,
      )!,
      activeColor,
      progress,
    )!;
    const double rimWidth = 1.0;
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

    // Crisp single keyboard focus halo ring.
    if (isFocused) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          trackRect.inflate(2.5),
          Radius.circular(r + 2.5),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = activeColor.withValues(alpha: 0.55),
      );
    }

    // Pure circular/oval #FFFFFF porcelain thumb (22px) with subtle tactile stretch.
    final bool isRtl = textDirection == TextDirection.rtl;
    const double thumbDiameter = 22.0;
    final double inset = (h - thumbDiameter) * 0.5;
    final double midGlideStretch = math.sin(progress * math.pi) * 2.8;
    final double pressStretch = pressProgress * 4.0;
    final double thumbWidth = thumbDiameter + math.max(midGlideStretch, pressStretch);

    final double minLeft = inset;
    final double maxLeft = w - inset - thumbWidth;
    final double thumbLeft = isRtl
        ? lerpDouble(maxLeft, minLeft, progress)!
        : lerpDouble(minLeft, maxLeft, progress)!;

    final Rect thumbRect = Rect.fromLTWH(
      thumbLeft,
      inset,
      thumbWidth,
      thumbDiameter,
    );
    final RRect thumbRRect = RRect.fromRectAndRadius(
      thumbRect,
      const Radius.circular(thumbDiameter * 0.5),
    );

    // Crisp subtle optical drop shadow.
    canvas.drawRRect(
      thumbRRect.shift(const Offset(0.0, 1.5)),
      Paint()
        ..color = const Color(0xFF000000).withValues(alpha: isDark ? 0.34 : 0.14)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0),
    );
    canvas.drawRRect(
      thumbRRect.shift(const Offset(0.0, 0.5)),
      Paint()
        ..color = const Color(0xFF000000).withValues(alpha: isDark ? 0.22 : 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.0),
    );

    // Pure #FFFFFF porcelain thumb fill + whisper hairline definition.
    canvas.drawRRect(thumbRRect, Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawRRect(
      thumbRRect.deflate(0.3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = isDark
            ? const Color(0xFF000000).withValues(alpha: 0.12)
            : const Color(0xFF000000).withValues(alpha: 0.06),
    );
  }

  @override
  bool shouldRepaint(_ShioriSwitchPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.hoverProgress != hoverProgress ||
        oldDelegate.pressProgress != pressProgress ||
        oldDelegate.isFocused != isFocused ||
        oldDelegate.colors != colors ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.isDark != isDark ||
        oldDelegate.textDirection != textDirection;
  }
}
