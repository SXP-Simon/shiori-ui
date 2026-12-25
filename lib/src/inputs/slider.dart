import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

class _AdjustSliderIntent extends Intent {
  const _AdjustSliderIntent({required this.step});

  /// Multiplier applied to one logical step (positive increases, negative
  /// decreases; `double.negativeInfinity` / `double.infinity` jump to ends).
  final double step;
}

/// An interactive Art Nouveau horizontal slider featuring an undulating tapered
/// vine-stem active track ([buildSinusoidalVinePath]), optional dewdrop division
/// buds, and a blooming 6-petal gilded rosette medallion thumb.
class ShioriSlider extends StatefulWidget {
  const ShioriSlider({
    super.key,
    required this.value,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.label,
    this.valueFormatter,
    this.activeColor,
    this.thumbColor,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
  }) : assert(max >= min, 'max must be greater than or equal to min.'),
       assert(
         divisions == null || divisions > 0,
         'divisions must be positive when provided.',
       );

  /// Current numeric value, clamped to `[min, max]`.
  final double value;

  /// Lower bound of the slider range.
  final double min;

  /// Upper bound of the slider range.
  final double max;

  /// Optional count of discrete snapping intervals along the track.
  final int? divisions;

  /// Called when the user selects a new value. Passing `null` disables input.
  final ValueChanged<double>? onChanged;

  /// Called when a drag or tap-to-seek gesture begins.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag or tap-to-seek gesture finishes or is cancelled.
  final ValueChanged<double>? onChangeEnd;

  /// Optional small-caps editorial label displayed above the track.
  final String? label;

  /// Formats the numeric value for the readout beside [label] and screen-reader
  /// announcements.
  final String Function(double)? valueFormatter;

  /// Optional active vine-stem tint override. Defaults to `colors.primary`.
  final Color? activeColor;

  /// Optional rosette medallion thumb color override. Defaults to `colors.gold`.
  final Color? thumbColor;

  /// Whether the slider accepts pointer and keyboard interaction.
  final bool enabled;

  /// Optional external focus node for keyboard navigation.
  final FocusNode? focusNode;

  /// Whether the slider requests focus on mount.
  final bool autofocus;

  @override
  State<ShioriSlider> createState() => _ShioriSliderState();
}

class _ShioriSliderState extends State<ShioriSlider>
    with SingleTickerProviderStateMixin {
  static const double _interactionHeight = 40.0;
  static const double _thumbBaseRadius = 11.5;
  static const double _horizontalPadding = 16.0;

  late final AnimationController _bloomController;
  late final CurvedAnimation _bloomAnimation;

  bool _isHovered = false;
  bool _isFocused = false;
  bool _isDragging = false;
  double? _lastEmittedValue;

  bool get _isInteractive => widget.enabled && widget.onChanged != null;

  double get _range => widget.max - widget.min;

  double _clampAndSnap(double raw) {
    final double clamped = raw.clamp(widget.min, widget.max);
    final int? divisions = widget.divisions;
    if (divisions == null || divisions <= 0 || _range <= 0.0) {
      return clamped;
    }
    final double normalized = (clamped - widget.min) / _range;
    final double snapped = (normalized * divisions).round() / divisions;
    return (widget.min + snapped * _range).clamp(widget.min, widget.max);
  }

  double get _normalizedValue {
    if (_range <= 0.0) {
      return 0.0;
    }
    return ((widget.value.clamp(widget.min, widget.max)) - widget.min) / _range;
  }

  double get _keyboardStep {
    if (_range <= 0.0) {
      return 0.0;
    }
    final int? divisions = widget.divisions;
    if (divisions != null && divisions > 0) {
      return _range / divisions;
    }
    return _range * 0.05;
  }

  @override
  void initState() {
    super.initState();
    _bloomController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _bloomAnimation = CurvedAnimation(
      parent: _bloomController,
      curve: ShioriMotion.petalSpringCurve,
      reverseCurve: ShioriMotion.gentleCurve,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Duration duration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 300),
    );
    _bloomController.duration = duration;
    if (duration == Duration.zero) {
      _bloomController.value =
          (_isInteractive && (_isHovered || _isFocused || _isDragging))
              ? 1.0
              : 0.0;
    }
  }

  @override
  void didUpdateWidget(ShioriSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isInteractive && (_isHovered || _isDragging)) {
      _isHovered = false;
      _isDragging = false;
      _animateBloom();
    }
  }

  @override
  void dispose() {
    _bloomAnimation.dispose();
    _bloomController.dispose();
    super.dispose();
  }

  void _animateBloom() {
    final bool target =
        _isInteractive && (_isHovered || _isFocused || _isDragging);
    final Duration duration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 300),
    );
    if (duration == Duration.zero) {
      _bloomController.value = target ? 1.0 : 0.0;
    } else if (target) {
      _bloomController.forward();
    } else {
      _bloomController.reverse();
    }
  }

  double _valueFromLocalDx(
    double dx,
    double totalWidth,
    TextDirection textDirection,
  ) {
    final double usableWidth =
        math.max(1.0, totalWidth - _horizontalPadding * 2.0);
    double t = ((dx - _horizontalPadding) / usableWidth).clamp(0.0, 1.0);
    if (textDirection == TextDirection.rtl) {
      t = 1.0 - t;
    }
    return _clampAndSnap(widget.min + t * _range);
  }

  void _emitValue(double nextValue) {
    if (!_isInteractive) {
      return;
    }
    if (_lastEmittedValue != nextValue || widget.value != nextValue) {
      _lastEmittedValue = nextValue;
      widget.onChanged!(nextValue);
    }
  }

  void _adjustByStep(double stepMultiplier) {
    if (!_isInteractive || _range <= 0.0) {
      return;
    }
    final double current = widget.value.clamp(widget.min, widget.max);
    final double target;
    if (stepMultiplier.isInfinite) {
      target = stepMultiplier.isNegative ? widget.min : widget.max;
    } else {
      target = _clampAndSnap(current + _keyboardStep * stepMultiplier);
    }
    if (target != current) {
      widget.onChangeStart?.call(current);
      widget.onChanged!(target);
      widget.onChangeEnd?.call(target);
    }
  }

  String _formatValue(double v) {
    if (widget.valueFormatter != null) {
      return widget.valueFormatter!(v);
    }
    if (widget.divisions != null && _range > 0) {
      return '${(((v - widget.min) / _range) * 100).round()}%';
    }
    return '${(widget.min == 0.0 && widget.max == 1.0 ? v * 100 : v).round()}'
        '${widget.min == 0.0 && widget.max == 1.0 ? '%' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography text = theme.typography;
    final bool isDark = colors.brightness == Brightness.dark;
    final TextDirection textDirection =
        Directionality.maybeOf(context) ?? TextDirection.ltr;

    final Color effectiveActive = widget.activeColor ?? colors.primary;
    final Color effectiveThumb = widget.thumbColor ?? colors.primary;
    final double clampedValue = widget.value.clamp(widget.min, widget.max);
    final String formattedValue = _formatValue(clampedValue);
    final String increasedValue =
        _formatValue(_clampAndSnap(clampedValue + _keyboardStep));
    final String decreasedValue =
        _formatValue(_clampAndSnap(clampedValue - _keyboardStep));

    final bool hasHeader = widget.label != null || widget.valueFormatter != null;

    final double rtlDir = textDirection == TextDirection.rtl ? -1.0 : 1.0;

    final Widget trackArea = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 220.0;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _isInteractive
              ? (TapDownDetails details) {
                  final double startValue = clampedValue;
                  final double next = _valueFromLocalDx(
                    details.localPosition.dx,
                    width,
                    textDirection,
                  );
                  widget.onChangeStart?.call(startValue);
                  _emitValue(next);
                  widget.onChangeEnd?.call(next);
                  _lastEmittedValue = null;
                }
              : null,
          onHorizontalDragStart: _isInteractive
              ? (DragStartDetails details) {
                  setState(() => _isDragging = true);
                  _animateBloom();
                  final double next = _valueFromLocalDx(
                    details.localPosition.dx,
                    width,
                    textDirection,
                  );
                  _lastEmittedValue = next;
                  widget.onChangeStart?.call(clampedValue);
                  widget.onChanged!(next);
                }
              : null,
          onHorizontalDragUpdate: _isInteractive
              ? (DragUpdateDetails details) {
                  final double next = _valueFromLocalDx(
                    details.localPosition.dx,
                    width,
                    textDirection,
                  );
                  _emitValue(next);
                }
              : null,
          onHorizontalDragEnd: _isInteractive
              ? (_) {
                  final double endValue = _lastEmittedValue ?? clampedValue;
                  setState(() => _isDragging = false);
                  _animateBloom();
                  widget.onChangeEnd?.call(endValue);
                  _lastEmittedValue = null;
                }
              : null,
          onHorizontalDragCancel: _isInteractive
              ? () {
                  final double endValue = _lastEmittedValue ?? clampedValue;
                  setState(() => _isDragging = false);
                  _animateBloom();
                  widget.onChangeEnd?.call(endValue);
                  _lastEmittedValue = null;
                }
              : null,
          child: SizedBox(
            width: width,
            height: _interactionHeight,
            child: AnimatedBuilder(
              animation: _bloomAnimation,
              builder: (BuildContext context, Widget? _) {
                final double rawBloom = _bloomAnimation.value;
                return CustomPaint(
                  painter: _ShioriSliderPainter(
                    normalizedValue: _normalizedValue,
                    bloomProgress: rawBloom.clamp(0.0, 1.25),
                    haloProgress: rawBloom.clamp(0.0, 1.0),
                    isFocused: _isFocused && _isInteractive,
                    divisions: widget.divisions,
                    horizontalPadding: _horizontalPadding,
                    thumbBaseRadius: _thumbBaseRadius,
                    colors: colors,
                    activeColor: effectiveActive,
                    thumbColor: effectiveThumb,
                    isDark: isDark,
                    textDirection: textDirection,
                  ),
                );
              },
            ),
          ),
        );
      },
    );

    final Widget header = Row(
      children: <Widget>[
        if (widget.label != null && widget.label!.isNotEmpty) ...<Widget>[
          Container(
            width: 3.5,
            height: 3.5,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: _isInteractive ? 0.72 : 0.35),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6.0),
          Expanded(
            child: Text(
              widget.label!.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.rubric.copyWith(
                color: _isInteractive ? colors.inkMuted : colors.inkSubtle,
                letterSpacing: 1.8,
              ),
            ),
          ),
        ] else
          const Spacer(),
        if (widget.valueFormatter != null)
          Text(
            formattedValue,
            style: text.bodySm.copyWith(
              color: _isInteractive
                  ? shioriEnsureContrast(
                      colors.primary,
                      colors.background,
                      minContrast: 4.5,
                    )
                  : colors.inkSubtle,
              fontWeight: FontWeight.w600,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
      ],
    );

    return Semantics(
      slider: true,
      enabled: _isInteractive,
      label: widget.label,
      value: formattedValue,
      increasedValue: increasedValue,
      decreasedValue: decreasedValue,
      onIncrease: _isInteractive ? () => _adjustByStep(1.0) : null,
      onDecrease: _isInteractive ? () => _adjustByStep(-1.0) : null,
      child: FocusableActionDetector(
        enabled: _isInteractive,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus && _isInteractive,
        mouseCursor: _isInteractive
            ? (_isDragging
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.grab)
            : SystemMouseCursors.basic,
        shortcuts: <ShortcutActivator, Intent>{
          const SingleActivator(LogicalKeyboardKey.arrowRight):
              _AdjustSliderIntent(step: 1.0 * rtlDir),
          const SingleActivator(LogicalKeyboardKey.arrowLeft):
              _AdjustSliderIntent(step: -1.0 * rtlDir),
          const SingleActivator(LogicalKeyboardKey.arrowUp):
              const _AdjustSliderIntent(step: 1.0),
          const SingleActivator(LogicalKeyboardKey.arrowDown):
              const _AdjustSliderIntent(step: -1.0),
          const SingleActivator(LogicalKeyboardKey.home):
              const _AdjustSliderIntent(step: double.negativeInfinity),
          const SingleActivator(LogicalKeyboardKey.end):
              const _AdjustSliderIntent(step: double.infinity),
        },
        actions: <Type, Action<Intent>>{
          _AdjustSliderIntent: CallbackAction<_AdjustSliderIntent>(
            onInvoke: (_AdjustSliderIntent intent) {
              _adjustByStep(intent.step);
              return null;
            },
          ),
        },
        onShowHoverHighlight: (bool hovered) {
          if (_isHovered != hovered) {
            setState(() => _isHovered = hovered);
            _animateBloom();
          }
        },
        onShowFocusHighlight: (bool focused) {
          if (_isFocused != focused) {
            setState(() => _isFocused = focused);
            _animateBloom();
          }
        },
        child: AnimatedOpacity(
          opacity: _isInteractive ? 1.0 : 0.52,
          duration: ShioriMotion.resolveDuration(
            context,
            const Duration(milliseconds: 220),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (hasHeader) ...<Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _horizontalPadding - 4.0,
                  ),
                  child: header,
                ),
                const SizedBox(height: 2.0),
              ],
              trackArea,
            ],
          ),
        ),
      ),
    );
  }
}

class _ShioriSliderPainter extends CustomPainter {
  const _ShioriSliderPainter({
    required this.normalizedValue,
    required this.bloomProgress,
    required this.haloProgress,
    required this.isFocused,
    required this.divisions,
    required this.horizontalPadding,
    required this.thumbBaseRadius,
    required this.colors,
    required this.activeColor,
    required this.thumbColor,
    required this.isDark,
    required this.textDirection,
  });

  final double normalizedValue;
  final double bloomProgress;
  final double haloProgress;
  final bool isFocused;
  final int? divisions;
  final double horizontalPadding;
  final double thumbBaseRadius;
  final ShioriColorScheme colors;
  final Color activeColor;
  final Color thumbColor;
  final bool isDark;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }

    final double centerY = size.height * 0.5;
    final double startX = horizontalPadding;
    final double endX = math.max(startX + 1.0, size.width - horizontalPadding);
    final double trackLength = endX - startX;
    final bool isRtl = textDirection == TextDirection.rtl;

    final double thumbX = isRtl
        ? endX - trackLength * normalizedValue
        : startX + trackLength * normalizedValue;

    const double troughHeight = 8.0;
    final Rect troughRect = Rect.fromLTRB(
      startX,
      centerY - troughHeight * 0.5,
      endX,
      centerY + troughHeight * 0.5,
    );
    final RRect troughRRect = RRect.fromRectAndRadius(
      troughRect,
      const Radius.circular(troughHeight * 0.5),
    );

    // Recessed parchment/alcove trough.
    canvas.drawRRect(troughRRect, Paint()..color = colors.surfaceAlcove);
    canvas.drawRRect(
      troughRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = colors.borderGold,
    );

    // Active botanical wash inside the trough behind the vine stem.
    final double activeSpan = (isRtl ? endX - thumbX : thumbX - startX)
        .clamp(0.0, trackLength);
    if (activeSpan > 0.5) {
      final Rect activeWashRect = isRtl
          ? Rect.fromLTRB(
              thumbX,
              troughRect.top,
              endX,
              troughRect.bottom,
            )
          : Rect.fromLTRB(
              startX,
              troughRect.top,
              thumbX,
              troughRect.bottom,
            );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          activeWashRect,
          const Radius.circular(troughHeight * 0.5),
        ),
        Paint()..color = activeColor.withValues(alpha: isDark ? 0.24 : 0.16),
      );
    }

    // Dewdrop division buds along the track.
    final int? count = divisions;
    if (count != null && count > 0) {
      for (int i = 0; i <= count; i++) {
        final double frac = i / count;
        final double dx = isRtl
            ? endX - trackLength * frac
            : startX + trackLength * frac;
        final bool passed = frac <= normalizedValue + 1e-6;
        final double dropRadius = passed ? 2.5 : 2.0;

        canvas.drawCircle(
          Offset(dx, centerY),
          dropRadius,
          Paint()
            ..color = passed
                ? activeColor.withValues(alpha: 0.90)
                : colors.inkSubtle.withValues(alpha: 0.35),
        );
        if (passed) {
          canvas.drawCircle(
            Offset(dx - 0.65, centerY - 0.65),
            0.85,
            Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.80),
          );
        }
      }
    }

    // Undulating tapered vine-stem active track.
    if (activeSpan > 2.0) {
      final double waveStart = isRtl ? thumbX : startX;
      final Path vinePath = buildSinusoidalVinePath(
        width: activeSpan,
        centerY: centerY,
        amplitude: 2.6,
        wavelength: 52.0,
        phase: isRtl ? math.pi : 0.0,
        startX: waveStart,
      );

      // Taper the stem gracefully from delicate tail to fuller leading stem.
      const int segments = 12;
      final metrics = vinePath.computeMetrics().toList(growable: false);
      if (metrics.isNotEmpty) {
        final metric = metrics.first;
        final double totalLen = metric.length;

        if (totalLen > 0.0) {
          for (int i = 0; i < segments; i++) {
            final double f0 = i / segments;
            final double f1 = (i + 1) / segments;
            final double tFromTail =
                isRtl ? (1.0 - (f0 + f1) * 0.5) : (f0 + f1) * 0.5;
            final double thickness = lerpDouble(1.8, 3.8, tFromTail)!;
            final Path sub = metric.extractPath(
              totalLen * f0,
              totalLen * f1,
            );

            // Soft luminous upper highlight kissing the stem contour.
            canvas.save();
            canvas.translate(0.0, -0.75);
            canvas.drawPath(
              sub,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = thickness * 0.62
                ..strokeCap = StrokeCap.round
                ..color = Color.lerp(
                  activeColor,
                  const Color(0xFFFFFFFF),
                  0.36,
                )!.withValues(
                  alpha: lerpDouble(0.28, 0.62, tFromTail)!,
                ),
            );
            canvas.restore();

            // Primary botanical vine stem.
            canvas.drawPath(
              sub,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = thickness
                ..strokeCap = StrokeCap.round
                ..color = activeColor,
            );
          }

          // Tiny sprouting leaf buds peeking along longer stems.
          if (activeSpan >= 44.0) {
            final int budCount = math.min(5, (activeSpan / 46.0).floor());
            for (int i = 1; i <= budCount; i++) {
              final double distFrac = (i / (budCount + 1)).clamp(0.15, 0.85);
              final double posFrac = isRtl ? 1.0 - distFrac : distFrac;
              final tangent = metric.getTangentForOffset(totalLen * posFrac);
              if (tangent == null) {
                continue;
              }
              final bool above = i.isOdd;
              final Offset tip = tangent.position +
                  Offset(
                    isRtl ? -4.8 : 4.8,
                    above ? -6.2 : 6.2,
                  );
              final Path leaf = buildNouveauLeafPath(
                base: tangent.position,
                tip: tip,
                widthFactor: 0.48,
                curveOffset: above ? -0.15 : 0.15,
              );
              canvas.drawPath(leaf, Paint()..color = activeColor);
              canvas.drawPath(
                leaf,
                Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 0.65
                  ..color = Color.lerp(
                    activeColor,
                    const Color(0xFFFFFFFF),
                    0.26,
                  )!.withValues(alpha: 0.62),
              );
            }
          }
        }
      }
    }

    // Blooming 6-petal rosette medallion thumb framed in primary.
    final Offset thumbCenter = Offset(thumbX, centerY);
    final double scale = lerpDouble(1.0, 1.15, bloomProgress)!;
    final double outerRadius = thumbBaseRadius * scale;

    // Fresh primary halo radiating while hovered, focused, or dragged.
    final double haloAlpha =
        lerpDouble(0.18, 0.90, haloProgress)!.clamp(0.0, 1.0);
    final double haloRadius = lerpDouble(16.0, 24.0, haloProgress)!;
    final Paint haloPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          thumbColor.withValues(
            alpha: ((isDark ? 0.34 : 0.26) * haloAlpha).clamp(0.0, 1.0),
          ),
          thumbColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: thumbCenter, radius: haloRadius));
    canvas.drawCircle(thumbCenter, haloRadius, haloPaint);

    // Subtle grounded contact shadow beneath the medallion.
    canvas.drawCircle(
      thumbCenter.translate(0.0, 1.4),
      outerRadius * 0.84,
      Paint()
        ..color = colors.auraForest.withValues(alpha: isDark ? 0.45 : 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
    );

    // Keyboard focus ring.
    if (isFocused) {
      canvas.drawCircle(
        thumbCenter,
        outerRadius + 3.4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = thumbColor.withValues(alpha: 0.85),
      );
    }

    final Path rosettePath = buildBlossomPath(
      center: thumbCenter,
      outerRadius: outerRadius,
      petals: 6,
      innerRadiusRatio: 0.56,
      petalWidthRatio: 0.72,
      rotation: -math.pi * 0.5 + normalizedValue * (math.pi / 3.0),
    );

    final Color rosetteFill = isDark
        ? colors.surfaceElevated
        : const Color(0xFFFFFFFF);
    canvas.drawPath(rosettePath, Paint()..color = rosetteFill);
    canvas.drawPath(
      rosettePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round
        ..color = thumbColor,
    );

    // Crisp inner bezel and tiny sunlit gold pinpoint stamen center.
    canvas.drawCircle(
      thumbCenter,
      outerRadius * 0.48,
      Paint()..color = isDark ? colors.surface : const Color(0xFFFFFFFF),
    );
    canvas.drawCircle(
      thumbCenter,
      outerRadius * 0.48,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85
        ..color = thumbColor.withValues(alpha: 0.28),
    );
    canvas.drawCircle(
      thumbCenter,
      outerRadius * 0.22,
      Paint()..color = colors.gold,
    );
    canvas.drawCircle(
      thumbCenter.translate(-outerRadius * 0.07, -outerRadius * 0.07),
      outerRadius * 0.08,
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.82),
    );
  }

  @override
  bool shouldRepaint(_ShioriSliderPainter oldDelegate) {
    return oldDelegate.normalizedValue != normalizedValue ||
        oldDelegate.bloomProgress != bloomProgress ||
        oldDelegate.haloProgress != haloProgress ||
        oldDelegate.isFocused != isFocused ||
        oldDelegate.divisions != divisions ||
        oldDelegate.horizontalPadding != horizontalPadding ||
        oldDelegate.thumbBaseRadius != thumbBaseRadius ||
        oldDelegate.colors != colors ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.thumbColor != thumbColor ||
        oldDelegate.isDark != isDark ||
        oldDelegate.textDirection != textDirection;
  }
}
