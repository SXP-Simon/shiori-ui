import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/motion.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Tactile droplet switch (`52×30` track) whose resting circular thumb lifts
/// and stretches into a translucent `32×21` specular lens during press or
/// horizontal drag, settling cleanly across the midpoint with
/// `Curves.easeOutBack`.
class ShioriSwitch extends StatefulWidget {
  const ShioriSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.enabled = true,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color? activeColor;
  final bool enabled;
  final String? semanticLabel;

  @override
  State<ShioriSwitch> createState() => _ShioriSwitchState();
}

class _ShioriSwitchState extends State<ShioriSwitch>
    with TickerProviderStateMixin {
  static const double _trackWidth = 52;
  static const double _trackHeight = 30;
  static const double _padding = 4;
  static const double _restSize = 22;
  static const double _dragWidth = 32;
  static const double _dragHeight = 21;

  late final AnimationController _posController;
  late final Animation<double> _posCurve;
  late final AnimationController _pressController;
  late final Animation<double> _pressCurve;

  bool _dragging = false;
  bool _dragMoved = false;
  bool _focused = false;
  bool _hovered = false;
  double _dragStartVal = 0;

  bool get _interactive => widget.enabled && widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    _posController = AnimationController(
      vsync: this,
      value: widget.value ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 280),
    );
    _posCurve = CurvedAnimation(
      parent: _posController,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeOutBack.flipped,
    );

    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _pressCurve = CurvedAnimation(
      parent: _pressController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeOutBack,
    );
  }

  @override
  void didUpdateWidget(ShioriSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_dragging) {
      _animateTo(widget.value);
    }
  }

  @override
  void dispose() {
    _posController.dispose();
    _pressController.dispose();
    super.dispose();
  }

  void _animateTo(bool on) {
    final target = on ? 1.0 : 0.0;
    final dur = context.motionDuration(const Duration(milliseconds: 280));
    if (dur == Duration.zero) {
      _posController.value = target;
    } else {
      _posController.duration = dur;
      _posController.animateTo(target);
    }
  }

  void _setPressed(bool pressed) {
    final dur = context.motionDuration(
      pressed
          ? const Duration(milliseconds: 140)
          : const Duration(milliseconds: 220),
    );
    if (dur == Duration.zero) {
      _pressController.value = pressed ? 1.0 : 0.0;
    } else if (pressed) {
      _pressController.duration = dur;
      _pressController.forward();
    } else {
      _pressController.reverseDuration = dur;
      _pressController.reverse();
    }
  }

  void _toggle() {
    if (!_interactive) return;
    HapticFeedback.lightImpact();
    widget.onChanged!(!widget.value);
  }

  void _handleDragStart(DragStartDetails details) {
    if (!_interactive) return;
    _dragging = true;
    _dragMoved = false;
    _dragStartVal = _posController.value;
    _setPressed(true);
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!_interactive || !_dragging) return;
    _dragMoved = true;
    const travel = _trackWidth - _padding * 2 - _restSize;
    final delta = details.delta.dx / travel;
    _posController.value = (_posController.value + delta).clamp(0.0, 1.0);
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!_dragging) return;
    _dragging = false;
    _setPressed(false);
    final bool nextValue;
    if (!_dragMoved) {
      nextValue = !widget.value;
    } else {
      final vx = details.velocity.pixelsPerSecond.dx;
      if (vx.abs() > 260) {
        nextValue = vx > 0;
      } else {
        nextValue = _posController.value >= 0.5;
      }
    }
    _animateTo(nextValue);
    if (nextValue != widget.value && _interactive) {
      HapticFeedback.lightImpact();
      widget.onChanged!(nextValue);
    } else if ((_posController.value - _dragStartVal).abs() > 0.01) {
      _animateTo(widget.value);
    }
  }

  void _handleDragCancel() {
    if (!_dragging) return;
    _dragging = false;
    _setPressed(false);
    _animateTo(widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedActive = widget.activeColor ?? colors.primary;
    final inactiveTrack = colors.isDark ? colors.inset : colors.border;

    final control = Semantics(
      toggled: widget.value,
      enabled: _interactive,
      label: widget.semanticLabel,
      onTap: _interactive ? _toggle : null,
      child: FocusableActionDetector(
        enabled: _interactive,
        onShowFocusHighlight: (focused) => setState(() => _focused = focused),
        onShowHoverHighlight: (hovered) => setState(() => _hovered = hovered),
        mouseCursor: _interactive
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _toggle();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) {
            if (_interactive) _setPressed(true);
          },
          onTapUp: (_) {
            if (_interactive) _setPressed(false);
          },
          onTapCancel: () {
            if (_interactive && !_dragging) _setPressed(false);
          },
          onTap: _interactive ? _toggle : null,
          onHorizontalDragStart: _handleDragStart,
          onHorizontalDragUpdate: _handleDragUpdate,
          onHorizontalDragEnd: _handleDragEnd,
          onHorizontalDragCancel: _handleDragCancel,
          child: AnimatedBuilder(
            animation: Listenable.merge(<Listenable>[
              _posController,
              _pressController,
            ]),
            builder: (context, _) {
              final t = _dragging ? _posController.value : _posCurve.value;
              final clampedT = t.clamp(0.0, 1.0);
              final p = _pressCurve.value.clamp(0.0, 1.15);
              final clampedP = p.clamp(0.0, 1.0);

              final trackColor = Color.lerp(
                inactiveTrack,
                resolvedActive,
                clampedT,
              )!;
              final thumbW = lerpDouble(_restSize, _dragWidth, p)!;
              final thumbH = lerpDouble(_restSize, _dragHeight, p)!;
              final left = lerpDouble(
                _padding,
                _trackWidth - _padding - thumbW,
                t,
              )!;
              final top = (_trackHeight - thumbH) / 2;

              // Resting solid pearl vs translucent specular droplet lens.
              final thumbBase = colors.isDark
                  ? (clampedT > 0.5 ? colors.onPrimary : colors.foreground)
                  : const Color(0xFFFFFFFF);
              final thumbColor = thumbBase.withValues(
                alpha: lerpDouble(1.0, colors.isDark ? 0.52 : 0.62, clampedP)!,
              );
              final rimColor = Color.lerp(
                colors.isDark
                    ? colors.foreground.withValues(alpha: 0.16)
                    : const Color(0x22000000),
                const Color(0xFFFFFFFF).withValues(
                  alpha: colors.isDark ? 0.72 : 0.96,
                ),
                clampedP,
              )!;

              final thumbRadius = BorderRadius.circular(thumbH / 2);
              Widget thumb = DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: thumbRadius,
                  color: thumbColor,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      const Color(0xFFFFFFFF).withValues(
                        alpha: lerpDouble(0.18, 0.54, clampedP)!,
                      ),
                      thumbColor.withValues(alpha: 0.0),
                    ],
                  ),
                  border: Border.all(
                    color: rimColor,
                    width: lerpDouble(0.6, 1.35, clampedP)!,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: colors.surfaceShadow.withValues(
                        alpha: lerpDouble(
                          colors.isDark ? 0.34 : 0.14,
                          colors.isDark ? 0.56 : 0.24,
                          clampedP,
                        )!,
                      ),
                      blurRadius: lerpDouble(4, 12, clampedP)!,
                      offset: Offset(0, lerpDouble(1.5, 4.0, clampedP)!),
                    ),
                  ],
                ),
                child: SizedBox(width: thumbW, height: thumbH),
              );

              if (clampedP > 0.04) {
                thumb = ClipRRect(
                  borderRadius: thumbRadius,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: 4.5 * clampedP,
                      sigmaY: 4.5 * clampedP,
                    ),
                    child: thumb,
                  ),
                );
              }

              return Container(
                width: _trackWidth,
                height: _trackHeight,
                decoration: ShapeDecoration(
                  shape: ShioriShape.pill(
                    side: BorderSide(
                      color: _hovered && _interactive
                          ? Color.lerp(trackColor, colors.foreground, 0.18)!
                          : colors.border.withValues(
                              alpha: clampedT > 0.5 ? 0.0 : 0.65,
                            ),
                      width: 1,
                    ),
                  ),
                  color: trackColor,
                  shadows: _focused
                      ? <BoxShadow>[
                          BoxShadow(
                            color: resolvedActive.withValues(
                              alpha: colors.isDark ? 0.32 : 0.20,
                            ),
                            spreadRadius: 3,
                          ),
                        ]
                      : null,
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Positioned(left: left, top: top, child: thumb),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );

    return widget.enabled ? control : Opacity(opacity: 0.45, child: control);
  }
}
