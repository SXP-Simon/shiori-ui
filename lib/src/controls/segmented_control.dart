import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Descriptor for a segment inside [ShioriSegmentedControl].
@immutable
class ShioriSegment<T> {
  const ShioriSegment({
    required this.value,
    this.label,
    this.icon,
    this.semanticLabel,
  }) : assert(
         label != null || icon != null,
         'ShioriSegment requires either a label or an icon.',
       );

  final T value;
  final String? label;
  final ShioriIcons? icon;
  final String? semanticLabel;
}

/// Spring-physics segmented control featuring a velocity-coupled stretching
/// droplet thumb that preserves area under acceleration and lifts with a
/// specular rim on press or horizontal drag scrubbing.
class ShioriSegmentedControl<T> extends StatefulWidget {
  const ShioriSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand = false,
    this.height = 40,
    this.borderRadius,
    this.padding = const EdgeInsets.all(3),
    this.enabled = true,
  });

  final List<ShioriSegment<T>> segments;
  final T value;
  final ValueChanged<T>? onChanged;
  final bool expand;
  final double height;
  final BorderRadius? borderRadius;
  final EdgeInsets padding;
  final bool enabled;

  @override
  State<ShioriSegmentedControl<T>> createState() =>
      _ShioriSegmentedControlState<T>();
}

class _ShioriSegmentedControlState<T> extends State<ShioriSegmentedControl<T>>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _ThumbPaintNotifier _paintNotifier = _ThumbPaintNotifier();

  double _pos = 0;
  double _vel = 0;
  double _target = 0;
  double _stretch = 1.0;
  double _lift = 0.0;
  Duration? _lastElapsed;
  bool _isDragging = false;
  bool _isPressed = false;
  int? _dragHoveredIndex;
  int? _focusedIndex;
  bool _hasInit = false;

  bool get _interactive => widget.enabled && widget.onChanged != null;

  int get _selectedIndex {
    final idx = widget.segments.indexWhere((s) => s.value == widget.value);
    return idx < 0 ? 0 : idx;
  }

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    final initial = _selectedIndex.toDouble();
    _pos = initial;
    _target = initial;
    _syncNotifier();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInit) {
      _hasInit = true;
      final idx = _selectedIndex.toDouble();
      _pos = idx;
      _target = idx;
      _syncNotifier();
    }
  }

  @override
  void didUpdateWidget(ShioriSegmentedControl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.segments.isEmpty) {
      _stopTicker();
      return;
    }
    final nextTarget = _selectedIndex.toDouble();
    if (!_isDragging && nextTarget != _target) {
      _target = nextTarget;
      _kickTicker();
    } else if (oldWidget.segments.length != widget.segments.length) {
      final maxIdx = (widget.segments.length - 1).toDouble();
      _pos = _pos.clamp(0.0, maxIdx);
      _target = nextTarget.clamp(0.0, maxIdx);
      _syncNotifier();
      _kickTicker();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _paintNotifier.dispose();
    super.dispose();
  }

  void _kickTicker() {
    if (context.animationsDisabled) {
      _pos = _target;
      _vel = 0;
      _stretch = 1.0;
      _lift = (_isDragging || _isPressed) ? 1.0 : 0.0;
      _syncNotifier();
      _stopTicker();
      return;
    }
    if (!_ticker.isActive) {
      _lastElapsed = null;
      _ticker.start();
    }
  }

  void _stopTicker() {
    if (_ticker.isActive) {
      _ticker.stop();
    }
    _lastElapsed = null;
  }

  void _onTick(Duration elapsed) {
    final prev = _lastElapsed;
    _lastElapsed = elapsed;
    final rawDt = prev == null
        ? 1.0 / 60.0
        : (elapsed - prev).inMicroseconds / 1000000.0;
    final totalDt = rawDt.clamp(0.001, 0.1);

    final stiffness = _isDragging ? 640.0 : 285.0;
    final dampingRatio = _isDragging ? 0.90 : 0.76;
    final damping = 2.0 * dampingRatio * math.sqrt(stiffness);
    final targetLift = (_isDragging || _isPressed) ? 1.0 : 0.0;

    // Sub-step integration so physics remain stable under coarse frame steps.
    const maxStep = 1.0 / 120.0;
    var remaining = totalDt;
    while (remaining > 0) {
      final dt = math.min(remaining, maxStep);
      remaining -= dt;

      final disp = _pos - _target;
      final accel = -stiffness * disp - damping * _vel;
      _vel += accel * dt;
      _pos += _vel * dt;

      final targetStretch = (1.0 + (_vel.abs() * 0.052)).clamp(1.0, 1.24);
      final stretchBlend = 1.0 - math.exp(-18.0 * dt);
      _stretch += (targetStretch - _stretch) * stretchBlend;

      final liftBlend = 1.0 - math.exp(-20.0 * dt);
      _lift += (targetLift - _lift) * liftBlend;
    }

    final settledPos = (_pos - _target).abs() < 0.001 && _vel.abs() < 0.006;
    final settledStretch = (_stretch - 1.0).abs() < 0.0015;
    final settledLift = (_lift - targetLift).abs() < 0.002;

    if (!_isDragging && settledPos && settledStretch && settledLift) {
      _pos = _target;
      _vel = 0.0;
      _stretch = 1.0;
      _lift = targetLift;
      _syncNotifier();
      _stopTicker();
      return;
    }

    _syncNotifier();
  }

  void _syncNotifier() {
    _paintNotifier.update(pos: _pos, stretch: _stretch, lift: _lift);
  }

  double _rubberBand(double raw, double minVal, double maxVal) {
    if (raw < minVal) {
      final over = minVal - raw;
      return minVal - over / (1.0 + over * 2.8) * 0.28;
    }
    if (raw > maxVal) {
      final over = raw - maxVal;
      return maxVal + over / (1.0 + over * 2.8) * 0.28;
    }
    return raw;
  }

  double _localXToIndex(double localX, double totalWidth) {
    final innerW = math.max(1.0, totalWidth - widget.padding.horizontal);
    final count = widget.segments.length;
    final segW = innerW / count;
    final raw = (localX - widget.padding.left - segW / 2) / segW;
    return _rubberBand(raw, 0, (count - 1).toDouble());
  }

  int _localXToNearestSegment(double localX, double totalWidth) {
    final innerW = math.max(1.0, totalWidth - widget.padding.horizontal);
    final count = widget.segments.length;
    final raw = ((localX - widget.padding.left) / (innerW / count)).floor();
    return raw.clamp(0, count - 1);
  }

  void _selectIndex(int index) {
    if (!_interactive || widget.segments.isEmpty) return;
    final clamped = index.clamp(0, widget.segments.length - 1);
    final nextVal = widget.segments[clamped].value;
    _target = clamped.toDouble();
    if (nextVal != widget.value) {
      HapticFeedback.selectionClick();
      widget.onChanged!(nextVal);
    }
    _kickTicker();
  }

  void _handleTapDown(TapDownDetails details) {
    if (!_interactive) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final tapped = _localXToNearestSegment(
      details.localPosition.dx,
      box.size.width,
    );
    _isPressed = true;
    if (tapped != _selectedIndex) {
      _selectIndex(tapped);
    } else {
      _kickTicker();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (!_isPressed) return;
    _isPressed = false;
    _kickTicker();
  }

  void _handleTapCancel() {
    if (!_isPressed) return;
    _isPressed = false;
    _kickTicker();
  }

  void _handleDragStart(DragStartDetails details) {
    if (!_interactive) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    _isDragging = true;
    _isPressed = true;
    final idx = _localXToIndex(details.localPosition.dx, box.size.width);
    _target = idx;
    _dragHoveredIndex = _localXToNearestSegment(
      details.localPosition.dx,
      box.size.width,
    );
    _kickTicker();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!_interactive || !_isDragging) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final idx = _localXToIndex(details.localPosition.dx, box.size.width);
    _target = idx;
    final nearest = _localXToNearestSegment(
      details.localPosition.dx,
      box.size.width,
    );
    if (nearest != _dragHoveredIndex) {
      _dragHoveredIndex = nearest;
      HapticFeedback.selectionClick();
      setState(() {});
    }
    _kickTicker();
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!_isDragging) return;
    _isDragging = false;
    _isPressed = false;
    final velocity = details.velocity.pixelsPerSecond.dx;
    final box = context.findRenderObject() as RenderBox?;
    final segW = box == null
        ? 80.0
        : math.max(
            1.0,
            (box.size.width - widget.padding.horizontal) /
                widget.segments.length,
          );
    final projected = _target + (velocity / segW) * 0.08;
    final snapped = projected.round().clamp(0, widget.segments.length - 1);
    _dragHoveredIndex = null;
    _selectIndex(snapped);
    setState(() {});
  }

  void _handleDragCancel() {
    if (!_isDragging && !_isPressed) return;
    _isDragging = false;
    _isPressed = false;
    _dragHoveredIndex = null;
    _target = _selectedIndex.toDouble();
    _kickTicker();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (widget.segments.isEmpty) return const SizedBox.shrink();

    final colors = context.colors;
    final typography = context.shioriText;
    final count = widget.segments.length;
    final outerRadius =
        widget.borderRadius ?? ShioriRadius.all(ShioriCorner.md);
    final inset = widget.padding.left.clamp(0.0, 8.0);
    final resolvedThumbRadius = BorderRadius.only(
      topLeft: Radius.circular(
        math.max(ShioriCorner.xs, outerRadius.topLeft.x - inset),
      ),
      topRight: Radius.circular(
        math.max(ShioriCorner.xs, outerRadius.topRight.x - inset),
      ),
      bottomLeft: Radius.circular(
        math.max(ShioriCorner.xs, outerRadius.bottomLeft.x - inset),
      ),
      bottomRight: Radius.circular(
        math.max(ShioriCorner.xs, outerRadius.bottomRight.x - inset),
      ),
    );

    final trackColor = context.surfaceLevel == ShioriSurfaceLevel.page
        ? colors.muted
        : colors.inset;
    final activeIdx = _dragHoveredIndex ?? _selectedIndex;
    final innerHeight = widget.height - widget.padding.vertical;
    final textDirection = Directionality.of(context);
    final measureStyle = typography.labelMedium.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      height: 1.1,
    );

    double? naturalSegWidth;
    if (!widget.expand) {
      var maxSegmentContent = 0.0;
      for (final seg in widget.segments) {
        var measured = 0.0;
        if (seg.label != null && seg.label!.isNotEmpty) {
          final painter = TextPainter(
            text: TextSpan(text: seg.label!, style: measureStyle),
            maxLines: 1,
            textDirection: textDirection,
          )..layout();
          final cjkFloor = 14.0 * seg.label!.runes.length;
          measured = math.max(cjkFloor, painter.width);
          painter.dispose();
        }
        final iconWidth = seg.icon != null
            ? (seg.label != null ? 21.0 : 15.0)
            : 0.0;
        final total = measured + iconWidth + 28.0;
        if (total > maxSegmentContent) {
          maxSegmentContent = total;
        }
      }
      naturalSegWidth = math.max(68.0, maxSegmentContent + 8.0);
    }

    Widget buildSegment(int i, {double? width}) {
      final seg = widget.segments[i];
      final isActive = i == activeIdx;
      final isFocused = i == _focusedIndex;
      final fg = isActive ? colors.foreground : colors.mutedForeground;

      final inner = SizedBox(
        height: innerHeight,
        child: DecoratedBox(
          decoration: isFocused
              ? ShapeDecoration(
                  shape: ShioriShape.fromRadius(
                    resolvedThumbRadius,
                    side: BorderSide(color: colors.ring, width: 1.5),
                  ),
                )
              : const BoxDecoration(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              widthFactor: 1.0,
              heightFactor: 1.0,
              child: AnimatedDefaultTextStyle(
                duration: context.motionDuration(
                  const Duration(milliseconds: 160),
                ),
                curve: ShioriEasing.standard,
                style: typography.labelMedium.copyWith(
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: fg,
                  height: 1.1,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (seg.icon != null) ...<Widget>[
                      ShioriIcon(
                        seg.icon!,
                        size: 15,
                        color: fg,
                        strokeWidth: isActive ? 1.9 : 1.65,
                      ),
                      if (seg.label != null) const SizedBox(width: 6),
                    ],
                    if (seg.label != null)
                      Flexible(
                        child: Text(
                          seg.label!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final content = Semantics(
        button: true,
        selected: i == _selectedIndex,
        enabled: _interactive,
        label: seg.semanticLabel ?? seg.label,
        onTap: _interactive ? () => _selectIndex(i) : null,
        child: FocusableActionDetector(
          enabled: _interactive,
          onFocusChange: (focused) {
            if (focused) {
              setState(() => _focusedIndex = i);
            } else if (_focusedIndex == i) {
              setState(() => _focusedIndex = null);
            }
          },
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          },
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                _selectIndex(i);
                return null;
              },
            ),
          },
          child: width == null
              ? inner
              : SizedBox(width: width, height: innerHeight, child: inner),
        ),
      );

      return widget.expand ? Expanded(child: content) : content;
    }

    Widget buildTrack(Widget segmentRow) {
      return DecoratedBox(
        decoration: ShapeDecoration(
          color: trackColor,
          shape: ShioriShape.fromRadius(
            outerRadius,
            side: BorderSide(
              color: colors.border.withValues(alpha: colors.isDark ? 0.85 : 0.72),
              width: 1,
            ),
          ),
        ),
        child: Padding(
          padding: widget.padding,
          child: Stack(
            alignment: Alignment.centerLeft,
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _SlidingThumbPainter(
                      notifier: _paintNotifier,
                      count: count,
                      colors: colors,
                      thumbRadius: resolvedThumbRadius,
                    ),
                  ),
                ),
              ),
              segmentRow,
            ],
          ),
        ),
      );
    }

    final Widget track = widget.expand
        ? buildTrack(
            Row(
              mainAxisSize: MainAxisSize.max,
              children: <Widget>[
                for (var i = 0; i < count; i++) buildSegment(i),
              ],
            ),
          )
        : LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              var uniformSegWidth = naturalSegWidth!;
              if (constraints.hasBoundedWidth &&
                  uniformSegWidth * count + widget.padding.horizontal >
                      constraints.maxWidth) {
                uniformSegWidth = math.max(
                  36.0,
                  (constraints.maxWidth - widget.padding.horizontal) / count,
                );
              }
              return buildTrack(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (var i = 0; i < count; i++)
                      buildSegment(i, width: uniformSegWidth),
                  ],
                ),
              );
            },
          );

    final interactive = MouseRegion(
      cursor: _interactive
          ? (_isDragging
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.click)
          : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onHorizontalDragStart: _handleDragStart,
        onHorizontalDragUpdate: _handleDragUpdate,
        onHorizontalDragEnd: _handleDragEnd,
        onHorizontalDragCancel: _handleDragCancel,
        child: track,
      ),
    );

    return widget.enabled ? interactive : Opacity(opacity: 0.48, child: interactive);
  }
}

class _ThumbPaintNotifier extends ChangeNotifier {
  double pos = 0;
  double stretch = 1.0;
  double lift = 0.0;

  void update({
    required double pos,
    required double stretch,
    required double lift,
  }) {
    if (this.pos == pos && this.stretch == stretch && this.lift == lift) return;
    this.pos = pos;
    this.stretch = stretch;
    this.lift = lift;
    notifyListeners();
  }
}

class _SlidingThumbPainter extends CustomPainter {
  _SlidingThumbPainter({
    required this.notifier,
    required this.count,
    required this.colors,
    required this.thumbRadius,
  }) : super(repaint: notifier);

  final _ThumbPaintNotifier notifier;
  final int count;
  final ShioriColorScheme colors;
  final BorderRadius thumbRadius;

  @override
  void paint(Canvas canvas, Size size) {
    if (count <= 0 || size.isEmpty) return;
    final segW = size.width / count;

    // Draw subtle vertical hairlines between unselected segments.
    final dividerPaint = Paint()
      ..color = colors.border.withValues(alpha: colors.isDark ? 0.55 : 0.7)
      ..strokeWidth = 1;
    for (var i = 1; i < count; i++) {
      final dist = (notifier.pos + 0.5 - i).abs();
      final opacity = ((dist - 0.55) / 0.35).clamp(0.0, 1.0);
      if (opacity <= 0.02) continue;
      final x = segW * i;
      dividerPaint.color = colors.border.withValues(
        alpha: (colors.isDark ? 0.55 : 0.65) * opacity,
      );
      canvas.drawLine(
        Offset(x, size.height * 0.24),
        Offset(x, size.height * 0.76),
        dividerPaint,
      );
    }

    // Area-preserving velocity stretch combined with gentle press/drag lift.
    final lift = notifier.lift;
    final stretchX = notifier.stretch * (1.0 + 0.03 * lift);
    final squashY = (1.0 / math.sqrt(notifier.stretch)) * (1.0 + 0.06 * lift);

    final thumbW = segW * stretchX;
    final thumbH = size.height * squashY;
    final centerX = (notifier.pos + 0.5) * segW;
    final centerY = size.height / 2;

    final thumbRect = Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: thumbW,
      height: thumbH,
    );
    final thumbShape = ShioriShape.fromRadius(thumbRadius);
    final thumbPath = thumbShape.getOuterPath(thumbRect);

    // Layered ambient and lifted contact shadows.
    final shadowAlpha1 = lerpDouble(
      colors.isDark ? 0.32 : 0.06,
      colors.isDark ? 0.52 : 0.12,
      lift,
    )!;
    final shadowAlpha2 = lerpDouble(
      colors.isDark ? 0.42 : 0.08,
      colors.isDark ? 0.65 : 0.16,
      lift,
    )!;
    final dy1 = lerpDouble(1.0, 2.5, lift)!;
    final dy2 = lerpDouble(3.0, 9.0, lift)!;
    final blur1 = lerpDouble(2.0, 5.0, lift)!;
    final blur2 = lerpDouble(8.0, 18.0, lift)!;

    canvas.drawPath(
      thumbPath.shift(Offset(0, dy2)),
      Paint()
        ..color = colors.surfaceShadow.withValues(alpha: shadowAlpha2)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur2 / 2),
    );
    canvas.drawPath(
      thumbPath.shift(Offset(0, dy1)),
      Paint()
        ..color = colors.surfaceShadow.withValues(alpha: shadowAlpha1)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur1 / 2),
    );

    // Resting solid paper card vs translucent specular droplet while lifted.
    final restingFill = colors.isDark
        ? Color.lerp(colors.card, colors.foreground, 0.11)!
        : colors.card;
    final fillAlpha = lerpDouble(1.0, colors.isDark ? 0.72 : 0.78, lift)!;
    canvas.drawPath(
      thumbPath,
      Paint()..color = restingFill.withValues(alpha: fillAlpha),
    );

    // Subtle specular top sheen that gleams stronger when lifted.
    final sheenPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          colors.surfaceHighlight.withValues(
            alpha: lerpDouble(
              colors.isDark ? 0.12 : 0.55,
              colors.isDark ? 0.28 : 0.85,
              lift,
            )!,
          ),
          colors.surfaceHighlight.withValues(alpha: 0.0),
        ],
      ).createShader(thumbRect);
    canvas.drawPath(thumbPath, sheenPaint);

    // Crisp rim border highlighting the lifted lens contour.
    final rimAlpha = lerpDouble(
      colors.isDark ? 0.14 : 0.55,
      colors.isDark ? 0.34 : 0.92,
      lift,
    )!;
    final rimColor = Color.lerp(
      colors.border,
      colors.surfaceHighlight,
      lerpDouble(0.35, 0.88, lift)!,
    )!;
    canvas.drawPath(
      thumbPath,
      Paint()
        ..color = rimColor.withValues(alpha: rimAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = lerpDouble(0.9, 1.3, lift)!,
    );
  }

  @override
  bool shouldRepaint(_SlidingThumbPainter oldDelegate) =>
      count != oldDelegate.count ||
      colors != oldDelegate.colors ||
      thumbRadius != oldDelegate.thumbRadius;
}
