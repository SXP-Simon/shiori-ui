import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../theme/theme_barrel.dart';

/// Immutable interaction snapshot passed to [ShioriPressable.builder].
@immutable
class ShioriPressableState {
  const ShioriPressableState({
    required this.hovered,
    required this.pressed,
    required this.focused,
    required this.enabled,
    required this.hoverProgress,
    required this.pressProgress,
  });

  /// Whether a pointer is currently hovering over the control.
  final bool hovered;

  /// Whether a pointer or activation gesture is currently pressing the control.
  final bool pressed;

  /// Whether the control currently holds keyboard or programmatic focus.
  final bool focused;

  /// Whether the control accepts interaction.
  final bool enabled;

  /// Smoothly animated hover progression in `0.0..1.0`.
  final double hoverProgress;

  /// Smoothly animated press progression in `0.0..1.0`.
  final double pressProgress;

  /// Whether the control is enabled and exhibiting any active interaction state.
  bool get isActive => enabled && (hovered || pressed || focused);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShioriPressableState &&
        other.hovered == hovered &&
        other.pressed == pressed &&
        other.focused == focused &&
        other.enabled == enabled &&
        other.hoverProgress == hoverProgress &&
        other.pressProgress == pressProgress;
  }

  @override
  int get hashCode => Object.hash(
    hovered,
    pressed,
    focused,
    enabled,
    hoverProgress,
    pressProgress,
  );
}

/// Builds a widget tree reacting to a [ShioriPressableState].
typedef ShioriPressableBuilder =
    Widget Function(BuildContext context, ShioriPressableState state);

/// Shared Art Nouveau interaction primitive handling pointer hover, press
/// scaling, focus traversal, keyboard activation, semantics, and an optional
/// gilded double-vine focus ring.
class ShioriPressable extends StatefulWidget {
  const ShioriPressable({
    super.key,
    required this.builder,
    this.onPressed,
    this.enabled = true,
    this.selected,
    this.semanticLabel,
    this.semanticHint,
    this.focusNode,
    this.autofocus = false,
    this.showFocusRing = true,
    this.focusRingBorderRadius = ShioriRadius.pillBorder,
    this.focusRingPadding = 3.5,
    this.pressScale = ShioriMotion.pressScale,
    this.enablePressScale = true,
    this.hoverDuration = ShioriMotion.unfurlDuration,
    this.hoverCurve = ShioriMotion.unfurlCurve,
    this.pressDuration = const Duration(milliseconds: 140),
    this.pressCurve = Curves.easeOutCubic,
    this.mouseCursor,
    this.onHoverChanged,
    this.onFocusChanged,
  });

  /// Builds the visual representation for each interaction state.
  final ShioriPressableBuilder builder;

  /// Invoked when activated by tap, click, Space, or Enter.
  final VoidCallback? onPressed;

  /// Whether interaction is enabled. Also requires [onPressed] to be non-null.
  final bool enabled;

  /// Optional semantic selected state announced to assistive technologies.
  final bool? selected;

  /// Optional accessible label overriding child text semantics.
  final String? semanticLabel;

  /// Optional accessible hint announced to assistive technologies.
  final String? semanticHint;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether to request focus automatically on mount.
  final bool autofocus;

  /// Whether to draw the gilded double-vine focus ring when focused.
  final bool showFocusRing;

  /// Corner radius of the gilded double-vine focus ring.
  final BorderRadiusGeometry focusRingBorderRadius;

  /// Distance between the widget bounds and the outer gilded focus hairline.
  ///
  /// Positive values float the ring outside the bounds; negative values draw
  /// it cleanly inset inside clipped containers.
  final double focusRingPadding;

  /// Target scale factor applied while pressed (`0.98` by default).
  final double pressScale;

  /// Whether to apply the gentle press scale transform.
  final bool enablePressScale;

  /// Duration for [ShioriPressableState.hoverProgress] to unfurl.
  final Duration hoverDuration;

  /// Curve easing [ShioriPressableState.hoverProgress].
  final Curve hoverCurve;

  /// Duration for [ShioriPressableState.pressProgress].
  final Duration pressDuration;

  /// Curve easing [ShioriPressableState.pressProgress].
  final Curve pressCurve;

  /// Optional cursor override when hovering.
  final MouseCursor? mouseCursor;

  /// Called whenever pointer hover changes.
  final ValueChanged<bool>? onHoverChanged;

  /// Called whenever focus changes.
  final ValueChanged<bool>? onFocusChanged;

  bool get _isInteractive => enabled && onPressed != null;

  @override
  State<ShioriPressable> createState() => _ShioriPressableState();
}

class _ShioriPressableState extends State<ShioriPressable>
    with TickerProviderStateMixin {
  late final AnimationController _hoverController;
  late CurvedAnimation _hoverAnimation;

  late final AnimationController _pressController;
  late CurvedAnimation _pressAnimation;

  late final AnimationController _focusController;
  late CurvedAnimation _focusAnimation;

  late final Listenable _combinedAnimation;

  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;
  bool _showFocusHighlight = false;
  bool _pulseActive = false;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: widget.hoverDuration,
    );
    _hoverAnimation = CurvedAnimation(
      parent: _hoverController,
      curve: widget.hoverCurve,
      reverseCurve: widget.hoverCurve.flipped,
    );

    _pressController = AnimationController(
      vsync: this,
      duration: widget.pressDuration,
    );
    _pressAnimation = CurvedAnimation(
      parent: _pressController,
      curve: widget.pressCurve,
      reverseCurve: Curves.easeOutCubic,
    );

    _focusController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _focusAnimation = CurvedAnimation(
      parent: _focusController,
      curve: Curves.easeOutCubic,
    );

    _combinedAnimation = Listenable.merge(<Listenable>[
      _hoverController,
      _pressController,
      _focusController,
    ]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncDurations();
  }

  @override
  void didUpdateWidget(covariant ShioriPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hoverCurve != widget.hoverCurve) {
      _hoverAnimation.dispose();
      _hoverAnimation = CurvedAnimation(
        parent: _hoverController,
        curve: widget.hoverCurve,
        reverseCurve: widget.hoverCurve.flipped,
      );
    }
    if (oldWidget.pressCurve != widget.pressCurve) {
      _pressAnimation.dispose();
      _pressAnimation = CurvedAnimation(
        parent: _pressController,
        curve: widget.pressCurve,
        reverseCurve: Curves.easeOutCubic,
      );
    }
    _syncDurations();

    if (oldWidget._isInteractive && !widget._isInteractive) {
      final bool wasHovered = _hovered;
      final bool wasFocused = _focused;
      _hovered = false;
      _pressed = false;
      _focused = false;
      _showFocusHighlight = false;
      _hoverController.stop();
      _hoverController.value = 0.0;
      _pressController.stop();
      _pressController.value = 0.0;
      _focusController.stop();
      _focusController.value = 0.0;
      if (wasHovered) widget.onHoverChanged?.call(false);
      if (wasFocused) widget.onFocusChanged?.call(false);
    }
  }

  void _syncDurations() {
    final Duration resolvedHover = ShioriMotion.resolveDuration(
      context,
      widget.hoverDuration,
    );
    final Duration resolvedPress = ShioriMotion.resolveDuration(
      context,
      widget.pressDuration,
    );
    final Duration resolvedFocus = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 240),
    );
    _hoverController.duration = resolvedHover;
    _pressController.duration = resolvedPress;
    _focusController.duration = resolvedFocus;
  }

  @override
  void dispose() {
    _hoverAnimation.dispose();
    _hoverController.dispose();
    _pressAnimation.dispose();
    _pressController.dispose();
    _focusAnimation.dispose();
    _focusController.dispose();
    super.dispose();
  }

  void _animateController(AnimationController controller, bool forward) {
    final Duration duration = controller.duration ?? Duration.zero;
    if (duration == Duration.zero) {
      controller.value = forward ? 1.0 : 0.0;
      return;
    }
    if (forward) {
      controller.forward();
    } else {
      controller.reverse();
    }
  }

  void _setHovered(bool value) {
    if (!widget._isInteractive && value) return;
    if (_hovered == value) return;
    setState(() => _hovered = value);
    _animateController(_hoverController, value);
    widget.onHoverChanged?.call(value);
  }

  void _setPressed(bool value) {
    if (!widget._isInteractive && value) return;
    if (_pressed == value) return;
    setState(() => _pressed = value);
    _animateController(_pressController, value);
  }

  void _handleFocusChange(bool focused) {
    if (_focused == focused) return;
    setState(() {
      _focused = focused;
      if (!focused) {
        _showFocusHighlight = false;
      }
    });
    _animateController(_focusController, focused && _shouldDisplayFocusRing);
    widget.onFocusChanged?.call(focused);
  }

  void _handleShowFocusHighlight(bool show) {
    if (_showFocusHighlight == show) return;
    setState(() => _showFocusHighlight = show);
    _animateController(_focusController, _shouldDisplayFocusRing);
  }

  bool get _shouldDisplayFocusRing =>
      widget._isInteractive &&
      widget.showFocusRing &&
      (_showFocusHighlight || _focused);

  void _handleActivate() {
    if (!widget._isInteractive) return;
    final VoidCallback callback = widget.onPressed!;
    if (ShioriMotion.shouldAnimate(context, true) && !_pulseActive) {
      _pulseActive = true;
      _pressController.forward(from: 0.0).whenComplete(() {
        if (!mounted) return;
        _pulseActive = false;
        if (!_pressed) {
          _pressController.reverse();
        }
      });
    }
    callback();
  }

  @override
  Widget build(BuildContext context) {
    final bool isInteractive = widget._isInteractive;
    final ShioriColorScheme colors = context.shioriColors;
    final TextDirection textDirection =
        Directionality.maybeOf(context) ?? TextDirection.ltr;
    final MouseCursor effectiveCursor =
        widget.mouseCursor ??
        (isInteractive ? SystemMouseCursors.click : SystemMouseCursors.basic);

    final Map<Type, Action<Intent>> actions = <Type, Action<Intent>>{
      ActivateIntent: CallbackAction<ActivateIntent>(
        onInvoke: (ActivateIntent intent) {
          _handleActivate();
          return null;
        },
      ),
      ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
        onInvoke: (ButtonActivateIntent intent) {
          _handleActivate();
          return null;
        },
      ),
    };

    return Semantics(
      button: true,
      enabled: isInteractive,
      selected: widget.selected,
      label: widget.semanticLabel,
      hint: widget.semanticHint,
      focusable: isInteractive,
      focused: isInteractive && _focused,
      child: FocusableActionDetector(
        enabled: isInteractive,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: effectiveCursor,
        actions: actions,
        onFocusChange: _handleFocusChange,
        onShowFocusHighlight: _handleShowFocusHighlight,
        child: MouseRegion(
          cursor: effectiveCursor,
          onEnter: (_) => _setHovered(true),
          onExit: (_) {
            _setHovered(false);
            if (_pressed) _setPressed(false);
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: isInteractive ? (_) => _setPressed(true) : null,
            onTapUp: isInteractive ? (_) => _setPressed(false) : null,
            onTapCancel: isInteractive ? () => _setPressed(false) : null,
            onTap: isInteractive ? widget.onPressed : null,
            child: AnimatedBuilder(
              animation: _combinedAnimation,
              builder: (BuildContext context, Widget? _) {
                final double hoverProgress = isInteractive
                    ? _hoverAnimation.value.clamp(0.0, 1.0)
                    : 0.0;
                final double pressProgress = isInteractive
                    ? _pressAnimation.value.clamp(0.0, 1.0)
                    : 0.0;
                final double focusProgress = widget.showFocusRing && isInteractive
                    ? _focusAnimation.value.clamp(0.0, 1.0)
                    : 0.0;

                final ShioriPressableState state = ShioriPressableState(
                  hovered: isInteractive && _hovered,
                  pressed: isInteractive && _pressed,
                  focused: isInteractive && _focused,
                  enabled: isInteractive,
                  hoverProgress: hoverProgress,
                  pressProgress: pressProgress,
                );

                Widget content = widget.builder(context, state);

                if (widget.enablePressScale) {
                  final double scale =
                      lerpDouble(1.0, widget.pressScale, pressProgress) ?? 1.0;
                  content = Transform.scale(
                    scale: scale,
                    alignment: Alignment.center,
                    child: content,
                  );
                }

                if (focusProgress > 0.001) {
                  final double pad = widget.focusRingPadding;
                  content = Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: <Widget>[
                      content,
                      Positioned(
                        left: -pad,
                        right: -pad,
                        top: -pad,
                        bottom: -pad,
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _GildedFocusRingPainter(
                              color: colors.primary,
                              glowColor: colors.primary.withValues(alpha: 0.28),
                              borderRadius: widget.focusRingBorderRadius,
                              progress: focusProgress,
                              textDirection: textDirection,
                              isInset: pad < 0.0,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return content;
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _GildedFocusRingPainter extends CustomPainter {
  const _GildedFocusRingPainter({
    required this.color,
    required this.glowColor,
    required this.borderRadius,
    required this.progress,
    required this.textDirection,
    required this.isInset,
  });

  final Color color;
  final Color glowColor;
  final BorderRadiusGeometry borderRadius;
  final double progress;
  final TextDirection textDirection;
  final bool isInset;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || progress <= 0.0) return;
    final Rect rect = Offset.zero & size;
    final BorderRadius resolved = borderRadius.resolve(textDirection);

    // Adjust outer radius slightly so concentric gilded vines stay parallel.
    final BorderRadius adjustedRadius = isInset
        ? resolved
        : BorderRadius.only(
            topLeft: _growRadius(resolved.topLeft, 3.0),
            topRight: _growRadius(resolved.topRight, 3.0),
            bottomLeft: _growRadius(resolved.bottomLeft, 3.0),
            bottomRight: _growRadius(resolved.bottomRight, 3.0),
          );

    final RRect outerRRect = adjustedRadius.toRRect(rect).deflate(0.75);
    final RRect innerRRect = outerRRect.deflate(2.5);

    // Soft gilded halo behind the double hairline vine.
    final Paint haloPaint = Paint()
      ..color = glowColor.withValues(alpha: (glowColor.a * 0.72 * progress).clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
    canvas.drawRRect(outerRRect, haloPaint);

    // Primary outer gilded hairline.
    final Paint outerPaint = Paint()
      ..color = color.withValues(alpha: (0.92 * progress).clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;
    canvas.drawRRect(outerRRect, outerPaint);

    // Delicate inner concentric vine hairline.
    if (innerRRect.width > 4.0 && innerRRect.height > 4.0) {
      final Paint innerPaint = Paint()
        ..color = color.withValues(alpha: (0.48 * progress).clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75;
      canvas.drawRRect(innerRRect, innerPaint);
    }

    // Subtle botanical pearl buds marking the left and right axes on wider pills.
    if (outerRRect.width >= 36.0 && outerRRect.height >= 20.0 && !isInset) {
      final double dotRadius = math.min(1.6, outerRRect.height * 0.055);
      final Paint dotPaint = Paint()
        ..color = color.withValues(alpha: (0.85 * progress).clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(outerRRect.left, outerRRect.center.dy),
        dotRadius,
        dotPaint,
      );
      canvas.drawCircle(
        Offset(outerRRect.right, outerRRect.center.dy),
        dotRadius,
        dotPaint,
      );
    }
  }

  static Radius _growRadius(Radius base, double delta) {
    if (base.x >= 900.0 || base.y >= 900.0) return base;
    return Radius.elliptical(
      math.max(0.0, base.x + delta),
      math.max(0.0, base.y + delta),
    );
  }

  @override
  bool shouldRepaint(covariant _GildedFocusRingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.glowColor != glowColor ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.progress != progress ||
        oldDelegate.textDirection != textDirection ||
        oldDelegate.isInset != isInset;
  }
}
