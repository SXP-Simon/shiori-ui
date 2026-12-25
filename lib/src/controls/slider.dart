import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../surfaces/glass.dart';
import '../theme/motion.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Tactile continuous or discrete slider with rounded track, active accent bar,
/// optional division ticks, hover/drag thumb swell, and a floating glass
/// readout pill while dragging.
class ShioriSlider extends StatefulWidget {
  const ShioriSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.labelBuilder,
    this.showValuePill = true,
    this.enabled = true,
    this.activeColor,
    this.semanticLabel,
  }) : assert(max > min, 'ShioriSlider requires max > min.'),
       assert(
         divisions == null || divisions > 0,
         'ShioriSlider divisions must be positive when provided.',
       );

  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;
  final int? divisions;
  final String Function(double value)? labelBuilder;
  final bool showValuePill;
  final bool enabled;
  final Color? activeColor;
  final String? semanticLabel;

  @override
  State<ShioriSlider> createState() => _ShioriSliderState();
}

class _ShioriSliderState extends State<ShioriSlider>
    with TickerProviderStateMixin {
  static const double _trackHeight = 6;
  static const double _thumbRestSize = 18;
  static const double _thumbHoverSize = 22;
  static const double _thumbDragSize = 26;
  static const double _controlHeight = 36;
  static const double _horizontalInset = 14;

  final LayerLink _thumbLink = LayerLink();
  OverlayEntry? _pillEntry;
  bool _overlayActive = false;

  late final AnimationController _hoverController;
  late final AnimationController _dragController;
  late final Animation<double> _pillScale;

  bool _hovered = false;
  bool _focused = false;
  bool _dragging = false;

  bool get _interactive => widget.enabled && widget.onChanged != null;

  double get _normalized =>
      ((widget.value - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
    );
    _dragController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      reverseDuration: const Duration(milliseconds: 150),
    );
    _pillScale = CurvedAnimation(
      parent: _dragController,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );
    _dragController.addStatusListener(_handleDragAnimStatus);
  }

  @override
  void didUpdateWidget(ShioriSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _dragging) {
      _endDrag(notify: false);
    } else if (_pillEntry != null && oldWidget.value != widget.value) {
      _pillEntry!.markNeedsBuild();
    }
  }

  @override
  void dispose() {
    _removePillEntry();
    _dragController.removeStatusListener(_handleDragAnimStatus);
    _hoverController.dispose();
    _dragController.dispose();
    super.dispose();
  }

  void _handleDragAnimStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && !_dragging) {
      _removePillEntry();
    }
  }

  String _formatValue(double v) {
    if (widget.labelBuilder != null) return widget.labelBuilder!(v);
    final range = widget.max - widget.min;
    if (widget.divisions != null) {
      final step = range / widget.divisions!;
      if (step >= 1 && (step - step.roundToDouble()).abs() < 1e-6) {
        return v.round().toString();
      }
      if (step >= 0.1) return v.toStringAsFixed(1);
      return v.toStringAsFixed(2);
    }
    if (range >= 50) return v.round().toString();
    if (range >= 5) return v.toStringAsFixed(1);
    return v.toStringAsFixed(2);
  }

  void _insertPillEntry() {
    if (!widget.showValuePill || _pillEntry != null) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) {
      _overlayActive = false;
      return;
    }
    _overlayActive = true;
    _pillEntry = OverlayEntry(
      builder: (context) => UnconstrainedBox(
        child: CompositedTransformFollower(
          link: _thumbLink,
          showWhenUnlinked: false,
          targetAnchor: Alignment.topCenter,
          followerAnchor: Alignment.bottomCenter,
          offset: const Offset(0, -10),
          child: IgnorePointer(
            child: _FloatingValuePill(
              animation: _dragController,
              scaleAnimation: _pillScale,
              text: _formatValue(widget.value),
            ),
          ),
        ),
      ),
    );
    overlay.insert(_pillEntry!);
  }

  void _removePillEntry() {
    _pillEntry?.remove();
    _pillEntry = null;
    _overlayActive = false;
  }

  double _quantize(double raw) {
    final clamped = raw.clamp(widget.min, widget.max);
    final divs = widget.divisions;
    if (divs == null) return clamped;
    final ratio = (clamped - widget.min) / (widget.max - widget.min);
    final snapped = (ratio * divs).round() / divs;
    return widget.min + snapped * (widget.max - widget.min);
  }

  double _dxToValue(double dx, double width) {
    final trackW = math.max(1.0, width - _horizontalInset * 2);
    final norm = ((dx - _horizontalInset) / trackW).clamp(0.0, 1.0);
    return _quantize(widget.min + norm * (widget.max - widget.min));
  }

  void _applyValue(double next) {
    if (!_interactive) return;
    if ((next - widget.value).abs() > 1e-9) {
      if (widget.divisions != null) {
        HapticFeedback.selectionClick();
      }
      widget.onChanged!(next);
    }
  }

  void _startDrag(double localDx) {
    if (!_interactive) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    _dragging = true;
    final next = _dxToValue(localDx, box.size.width);
    widget.onChangeStart?.call(next);
    _applyValue(next);
    _insertPillEntry();
    final dur = context.motionDuration(const Duration(milliseconds: 180));
    if (dur == Duration.zero) {
      _dragController.value = 1.0;
    } else {
      _dragController.duration = dur;
      _dragController.forward();
    }
    setState(() {});
  }

  void _updateDrag(double localDx) {
    if (!_interactive || !_dragging) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    _applyValue(_dxToValue(localDx, box.size.width));
    _pillEntry?.markNeedsBuild();
  }

  void _endDrag({bool notify = true}) {
    if (!_dragging) return;
    _dragging = false;
    if (notify) {
      widget.onChangeEnd?.call(widget.value);
    }
    final dur = context.motionDuration(const Duration(milliseconds: 150));
    if (dur == Duration.zero) {
      _dragController.value = 0.0;
      _removePillEntry();
    } else {
      _dragController.reverseDuration = dur;
      _dragController.reverse();
    }
    if (mounted) setState(() {});
  }

  void _stepBy(int direction) {
    if (!_interactive) return;
    final range = widget.max - widget.min;
    final step = widget.divisions != null
        ? range / widget.divisions!
        : range / 20.0;
    final next = _quantize(widget.value + step * direction);
    widget.onChangeStart?.call(widget.value);
    _applyValue(next);
    widget.onChangeEnd?.call(next);
  }

  void _setHovered(bool hovered) {
    if (_hovered == hovered) return;
    _hovered = hovered;
    final dur = context.motionDuration(const Duration(milliseconds: 160));
    if (dur == Duration.zero) {
      _hoverController.value = hovered ? 1.0 : 0.0;
    } else if (hovered) {
      _hoverController.duration = dur;
      _hoverController.forward();
    } else {
      _hoverController.duration = dur;
      _hoverController.reverse();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = widget.activeColor ?? colors.primary;
    final inactiveTrack = colors.inset;
    final norm = _normalized;
    final formatted = _formatValue(widget.value);

    final control = Semantics(
      slider: true,
      enabled: _interactive,
      label: widget.semanticLabel,
      value: formatted,
      increasedValue: _formatValue(
        _quantize(
          widget.value +
              (widget.divisions != null
                  ? (widget.max - widget.min) / widget.divisions!
                  : (widget.max - widget.min) / 20.0),
        ),
      ),
      decreasedValue: _formatValue(
        _quantize(
          widget.value -
              (widget.divisions != null
                  ? (widget.max - widget.min) / widget.divisions!
                  : (widget.max - widget.min) / 20.0),
        ),
      ),
      onIncrease: _interactive ? () => _stepBy(1) : null,
      onDecrease: _interactive ? () => _stepBy(-1) : null,
      child: Focus(
        canRequestFocus: _interactive,
        onFocusChange: (focused) => setState(() => _focused = focused),
        onKeyEvent: (node, event) {
          if (!_interactive || event is! KeyDownEvent && event is! KeyRepeatEvent) {
            return KeyEventResult.ignored;
          }
          if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
              event.logicalKey == LogicalKeyboardKey.arrowUp) {
            _stepBy(1);
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
              event.logicalKey == LogicalKeyboardKey.arrowDown) {
            _stepBy(-1);
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: MouseRegion(
          cursor: _interactive
              ? (_dragging
                    ? SystemMouseCursors.grabbing
                    : SystemMouseCursors.click)
              : SystemMouseCursors.basic,
          onEnter: (_) => _setHovered(true),
          onExit: (_) => _setHovered(false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) => _startDrag(details.localPosition.dx),
            onTapUp: (_) => _endDrag(),
            onTapCancel: () => _endDrag(),
            onHorizontalDragStart: (details) =>
                _startDrag(details.localPosition.dx),
            onHorizontalDragUpdate: (details) =>
                _updateDrag(details.localPosition.dx),
            onHorizontalDragEnd: (_) => _endDrag(),
            onHorizontalDragCancel: () => _endDrag(),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final totalW = constraints.hasBoundedWidth
                    ? constraints.maxWidth
                    : 200.0;
                final trackW = math.max(1.0, totalW - _horizontalInset * 2);
                final thumbCenterX = _horizontalInset + norm * trackW;

                return SizedBox(
                  height: _controlHeight,
                  width: totalW,
                  child: AnimatedBuilder(
                    animation: Listenable.merge(<Listenable>[
                      _hoverController,
                      _dragController,
                    ]),
                    builder: (context, _) {
                      final hoverT = Curves.easeOutCubic.transform(
                        _hoverController.value,
                      );
                      final dragT = Curves.easeOutCubic.transform(
                        _dragController.value,
                      );
                      final restToHover = lerpDouble(
                        _thumbRestSize,
                        _thumbHoverSize,
                        hoverT,
                      )!;
                      final thumbSize = lerpDouble(
                        restToHover,
                        _thumbDragSize,
                        dragT,
                      )!;
                      final haloAlpha = math.max(
                        _focused ? 0.22 : 0.0,
                        math.max(0.10 * hoverT, 0.18 * dragT),
                      );
                      final haloSize = thumbSize + 12 * math.max(dragT, _focused ? 0.9 : hoverT * 0.6);

                      return Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.centerLeft,
                        children: <Widget>[
                          // Inactive rounded track.
                          Positioned(
                            left: _horizontalInset,
                            right: _horizontalInset,
                            height: _trackHeight,
                            child: DecoratedBox(
                              decoration: ShapeDecoration(
                                color: inactiveTrack,
                                shape: ShioriShape.pill(
                                  side: colors.isDark
                                      ? BorderSide.none
                                      : BorderSide(
                                          color: colors.border.withValues(
                                            alpha: 0.6,
                                          ),
                                          width: 0.6,
                                        ),
                                ),
                              ),
                            ),
                          ),
                          // Active accent track fill.
                          Positioned(
                            left: _horizontalInset,
                            width: math.max(0, norm * trackW),
                            height: _trackHeight,
                            child: DecoratedBox(
                              decoration: ShapeDecoration(
                                color: accent,
                                shape: ShioriShape.pill(),
                              ),
                            ),
                          ),
                          // Discrete tick marks when divisions are specified.
                          if (widget.divisions != null)
                            ..._buildTicks(
                              divisions: widget.divisions!,
                              trackW: trackW,
                              norm: norm,
                              activeTick: colors.onPrimary.withValues(
                                alpha: 0.65,
                              ),
                              inactiveTick: colors.mutedForeground.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          // Ambient focus / hover / drag halo ring.
                          if (haloAlpha > 0.01)
                            Positioned(
                              left: thumbCenterX - haloSize / 2,
                              top: (_controlHeight - haloSize) / 2,
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: accent.withValues(alpha: haloAlpha),
                                  ),
                                  child: SizedBox.square(dimension: haloSize),
                                ),
                              ),
                            ),
                          // Fallback inline pill when no Overlay ancestor exists.
                          if (widget.showValuePill &&
                              !_overlayActive &&
                              dragT > 0.01)
                            Positioned(
                              left: thumbCenterX - 36,
                              width: 72,
                              bottom: _controlHeight - 2,
                              child: IgnorePointer(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: _FloatingValuePill(
                                    animation: _dragController,
                                    scaleAnimation: _pillScale,
                                    text: formatted,
                                  ),
                                ),
                              ),
                            ),
                          // Interactive circular thumb with target anchor.
                          Positioned(
                            left: thumbCenterX - thumbSize / 2,
                            top: (_controlHeight - thumbSize) / 2,
                            child: CompositedTransformTarget(
                              link: _thumbLink,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colors.isDark
                                      ? colors.foreground
                                      : const Color(0xFFFFFFFF),
                                  border: Border.all(
                                    color: accent,
                                    width: lerpDouble(2.2, 2.6, dragT)!,
                                  ),
                                  boxShadow: <BoxShadow>[
                                    BoxShadow(
                                      color: colors.surfaceShadow.withValues(
                                        alpha: lerpDouble(
                                          colors.isDark ? 0.35 : 0.12,
                                          colors.isDark ? 0.55 : 0.22,
                                          dragT,
                                        )!,
                                      ),
                                      blurRadius: lerpDouble(6, 14, dragT)!,
                                      offset: Offset(
                                        0,
                                        lerpDouble(2, 4, dragT)!,
                                      ),
                                    ),
                                  ],
                                ),
                                child: SizedBox.square(dimension: thumbSize),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    return widget.enabled ? control : Opacity(opacity: 0.45, child: control);
  }

  List<Widget> _buildTicks({
    required int divisions,
    required double trackW,
    required double norm,
    required Color activeTick,
    required Color inactiveTick,
  }) {
    final ticks = <Widget>[];
    for (var i = 0; i <= divisions; i++) {
      final frac = i / divisions;
      final x = _horizontalInset + frac * trackW;
      final isActive = frac <= norm + 1e-6;
      ticks.add(
        Positioned(
          left: x - 1.5,
          top: (_controlHeight - 3) / 2,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? activeTick : inactiveTick,
              ),
              child: const SizedBox.square(dimension: 3),
            ),
          ),
        ),
      );
    }
    return ticks;
  }
}

class _FloatingValuePill extends StatelessWidget {
  const _FloatingValuePill({
    required this.animation,
    required this.scaleAnimation,
    required this.text,
  });

  final Animation<double> animation;
  final Animation<double> scaleAnimation;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.shioriText;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final opacity = animation.value.clamp(0.0, 1.0);
        final scale = lerpDouble(0.84, 1.0, scaleAnimation.value)!;
        final dy = lerpDouble(6.0, 0.0, animation.value)!;
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: ShioriGlassSurface(
        borderRadius: ShioriRadius.full,
        blur: 14,
        showRim: true,
        showShadow: true,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
        child: Text(
          text,
          maxLines: 1,
          style: typography.monoSmall.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: colors.foreground,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}
