import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/motion.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Visual feedback style for [ShioriPressSurface].
enum ShioriPressLook { ink, tint, subtle, none }

/// Tactile interactive wrapper featuring squircle-clipped radial ink shimmer
/// waves, subtle pointer-down scale compression, hover luminance shift, and a
/// standoff keyboard focus ring.
class ShioriPressSurface extends StatefulWidget {
  const ShioriPressSurface({
    super.key,
    required this.child,
    this.onPressed,
    this.onLongPress,
    this.fill,
    this.hoverFill,
    this.inkColor,
    this.borderRadius,
    this.borderSide = BorderSide.none,
    this.focusRingColor,
    this.padding = EdgeInsets.zero,
    this.minimumSize,
    this.look = ShioriPressLook.ink,
    this.scaleOnPress = true,
    this.enableHaptics = false,
    this.enabled = true,
    this.selected = false,
    this.cursor = SystemMouseCursors.click,
    this.onHoverChanged,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final Color? fill;
  final Color? hoverFill;
  final Color? inkColor;
  final BorderRadius? borderRadius;
  final BorderSide borderSide;
  final Color? focusRingColor;
  final EdgeInsetsGeometry padding;
  final Size? minimumSize;
  final ShioriPressLook look;
  final bool scaleOnPress;
  final bool enableHaptics;
  final bool enabled;
  final bool selected;
  final MouseCursor cursor;
  final ValueChanged<bool>? onHoverChanged;
  final String? semanticLabel;

  @override
  State<ShioriPressSurface> createState() => _ShioriPressSurfaceState();
}

class _ShioriPressSurfaceState extends State<ShioriPressSurface>
    with TickerProviderStateMixin {
  late final AnimationController _pressController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 110),
    reverseDuration: const Duration(milliseconds: 190),
  );
  late final AnimationController _inkController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;
  Offset _tapPosition = Offset.zero;
  Size _surfaceSize = Size.zero;

  bool get _isInteractive =>
      widget.enabled && (widget.onPressed != null || widget.onLongPress != null);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.animationsDisabled) {
      _pressController.value = _pressed ? 1.0 : 0.0;
      _inkController.value = 0.0;
    }
  }

  @override
  void didUpdateWidget(ShioriPressSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isInteractive && (_hovered || _focused || _pressed)) {
      _hovered = false;
      _focused = false;
      _pressed = false;
      _pressController
        ..stop()
        ..value = 0.0;
      _inkController
        ..stop()
        ..value = 0.0;
    }
  }

  @override
  void dispose() {
    _pressController.dispose();
    _inkController.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
    if (!widget.scaleOnPress || context.animationsDisabled) {
      _pressController.value = value ? 1.0 : 0.0;
      return;
    }
    if (value) {
      _pressController.duration = context.motionDuration(
        const Duration(milliseconds: 110),
      );
      _pressController.forward();
    } else {
      _pressController.reverseDuration = context.motionDuration(
        const Duration(milliseconds: 190),
      );
      _pressController.reverse();
    }
  }

  void _startInkWave(Offset localPosition) {
    if (widget.look != ShioriPressLook.ink &&
        widget.look != ShioriPressLook.tint) {
      return;
    }
    _tapPosition = localPosition;
    if (context.animationsDisabled) {
      _inkController.value = 0.0;
      return;
    }
    _inkController.duration = context.motionDuration(
      const Duration(milliseconds: 420),
    );
    _inkController.forward(from: 0.0);
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (!_isInteractive) return;
    _setPressed(true);
    _startInkWave(event.localPosition);
    if (widget.enableHaptics) {
      unawaited(HapticFeedback.lightImpact());
    }
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (_pressed) _setPressed(false);
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (_pressed) _setPressed(false);
  }

  void _handleHoverChange(bool hovered) {
    final effective = _isInteractive && hovered;
    if (_hovered == effective) return;
    setState(() => _hovered = effective);
    widget.onHoverChanged?.call(effective);
  }

  void _handleFocusHighlight(bool show) {
    final effective = _isInteractive && show;
    if (_focused == effective) return;
    setState(() => _focused = effective);
  }

  Object? _triggerActivate(Intent intent) {
    if (!_isInteractive) return null;
    if (widget.enableHaptics) {
      unawaited(HapticFeedback.lightImpact());
    }
    if (_surfaceSize != Size.zero) {
      _startInkWave(Offset(_surfaceSize.width * 0.5, _surfaceSize.height * 0.5));
    }
    widget.onPressed?.call();
    return null;
  }

  Color _resolveOverlayColor(BuildContext context) {
    final colors = context.colors;
    if (!_isInteractive || widget.look == ShioriPressLook.none) {
      return const Color(0x00000000);
    }

    final dark = colors.isDark;
    if (_pressed) {
      return switch (widget.look) {
        ShioriPressLook.ink =>
          widget.hoverFill ??
              colors.foreground.withValues(alpha: dark ? 0.08 : 0.05),
        ShioriPressLook.tint =>
          widget.hoverFill ??
              colors.foreground.withValues(alpha: dark ? 0.13 : 0.09),
        ShioriPressLook.subtle =>
          widget.hoverFill ??
              colors.foreground.withValues(alpha: dark ? 0.075 : 0.05),
        ShioriPressLook.none => const Color(0x00000000),
      };
    }

    if (_hovered) {
      return switch (widget.look) {
        ShioriPressLook.ink =>
          widget.hoverFill ??
              colors.foreground.withValues(alpha: dark ? 0.065 : 0.04),
        ShioriPressLook.tint =>
          widget.hoverFill ??
              colors.foreground.withValues(alpha: dark ? 0.09 : 0.06),
        ShioriPressLook.subtle =>
          widget.hoverFill ??
              colors.foreground.withValues(alpha: dark ? 0.05 : 0.035),
        ShioriPressLook.none => const Color(0x00000000),
      };
    }

    return const Color(0x00000000);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedRadius = widget.borderRadius ?? ShioriRadius.md;
    final overlayColor = _resolveOverlayColor(context);
    final effectiveInk =
        widget.inkColor ??
        colors.foreground.withValues(alpha: colors.isDark ? 0.15 : 0.10);
    final ringColor = widget.focusRingColor ?? colors.ring;
    final hoverDuration = context.motionDuration(
      const Duration(milliseconds: 140),
    );

    Widget content = Padding(padding: widget.padding, child: widget.child);
    if (widget.minimumSize != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.minimumSize!.width,
          minHeight: widget.minimumSize!.height,
        ),
        child: content,
      );
    }

    final clippedBody = ClipRSuperellipse(
      borderRadius: resolvedRadius,
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          if (widget.fill != null)
            Positioned.fill(child: ColoredBox(color: widget.fill!)),
          if (widget.look != ShioriPressLook.none)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedContainer(
                  duration: hoverDuration,
                  curve: ShioriEasing.standard,
                  color: overlayColor,
                ),
              ),
            ),
          content,
          if (widget.look == ShioriPressLook.ink ||
              widget.look == ShioriPressLook.tint)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _InkShimmerPainter(
                    animation: _inkController,
                    origin: _tapPosition,
                    color: effectiveInk,
                    subtle: widget.look == ShioriPressLook.tint,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    final bordered = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(
        shape: ShioriShape.fromRadius(resolvedRadius, side: widget.borderSide),
      ),
      child: clippedBody,
    );

    final focusFramed = CustomPaint(
      foregroundPainter: _focused
          ? _FocusRingPainter(
              borderRadius: resolvedRadius,
              color: ringColor,
            )
          : null,
      child: bordered,
    );

    final measured = _SizeObserver(
      onSize: (Size size) => _surfaceSize = size,
      child: focusFramed,
    );

    final scaled = AnimatedBuilder(
      animation: _pressController,
      builder: (BuildContext context, Widget? child) {
        final t = ShioriEasing.emphasizedDecelerate.transform(
          _pressController.value.clamp(0.0, 1.0),
        );
        final scale = widget.scaleOnPress ? 1.0 - (0.016 * t) : 1.0;
        return Transform.scale(scale: scale, child: child);
      },
      child: measured,
    );

    return Semantics(
      button: _isInteractive,
      enabled: widget.enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      onTap: _isInteractive ? widget.onPressed : null,
      onLongPress: _isInteractive ? widget.onLongPress : null,
      child: FocusableActionDetector(
        enabled: _isInteractive,
        mouseCursor: _isInteractive ? widget.cursor : SystemMouseCursors.basic,
        onShowHoverHighlight: _handleHoverChange,
        onShowFocusHighlight: _handleFocusHighlight,
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: _triggerActivate,
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: _triggerActivate,
          ),
        },
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _handlePointerDown,
          onPointerUp: _handlePointerUp,
          onPointerCancel: _handlePointerCancel,
          child: GestureDetector(
            excludeFromSemantics: true,
            behavior: _isInteractive
                ? HitTestBehavior.opaque
                : HitTestBehavior.deferToChild,
            onTap: _isInteractive ? widget.onPressed : null,
            onLongPress: _isInteractive ? widget.onLongPress : null,
            child: scaled,
          ),
        ),
      ),
    );
  }
}

class _InkShimmerPainter extends CustomPainter {
  _InkShimmerPainter({
    required this.animation,
    required this.origin,
    required this.color,
    required this.subtle,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Offset origin;
  final Color color;
  final bool subtle;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    if (t <= 0.0 || t >= 1.0 || size.isEmpty) return;

    final maxDist = <double>[
      (origin - Offset.zero).distance,
      (origin - Offset(size.width, 0)).distance,
      (origin - Offset(0, size.height)).distance,
      (origin - Offset(size.width, size.height)).distance,
    ].reduce(math.max);

    final eased = ShioriEasing.emphasizedDecelerate.transform(t);
    final radius = math.max(12.0, maxDist * 1.12 * eased);
    final fade = (1.0 - t) * (1.0 - t * 0.25);
    final peakAlpha = (color.a * (subtle ? 0.55 : 1.0) * fade).clamp(0.0, 1.0);

    final rect = Rect.fromCircle(center: origin, radius: radius);
    canvas.drawCircle(
      origin,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            color.withValues(alpha: peakAlpha * 0.45),
            color.withValues(alpha: peakAlpha),
            color.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.72, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_InkShimmerPainter oldDelegate) =>
      animation != oldDelegate.animation ||
      origin != oldDelegate.origin ||
      color != oldDelegate.color ||
      subtle != oldDelegate.subtle;
}

class _FocusRingPainter extends CustomPainter {
  const _FocusRingPainter({
    required this.borderRadius,
    required this.color,
  });

  final BorderRadius borderRadius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const gap = 2.6;
    final rect = (Offset.zero & size).inflate(gap);
    final expanded = BorderRadius.only(
      topLeft: Radius.circular(borderRadius.topLeft.x + gap),
      topRight: Radius.circular(borderRadius.topRight.x + gap),
      bottomLeft: Radius.circular(borderRadius.bottomLeft.x + gap),
      bottomRight: Radius.circular(borderRadius.bottomRight.x + gap),
    );
    final path = ShioriShape.fromRadius(expanded).getOuterPath(rect);
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) =>
      borderRadius != oldDelegate.borderRadius || color != oldDelegate.color;
}

class _SizeObserver extends SingleChildRenderObjectWidget {
  const _SizeObserver({required this.onSize, super.child});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizeObserver(onSize);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSizeObserver renderObject,
  ) {
    renderObject.onSize = onSize;
  }
}

class _RenderSizeObserver extends RenderProxyBox {
  _RenderSizeObserver(this.onSize);

  ValueChanged<Size> onSize;

  @override
  void performLayout() {
    super.performLayout();
    onSize(size);
  }
}
