import 'dart:math' as math;
import 'dart:ui' show PathMetric, lerpDouble;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme_barrel.dart';

/// Builds a continuous-curvature superellipse squircle inside [rect].
Path _buildSquirclePath(Rect rect, {double cornerRadius = 6.5}) {
  final double w = rect.width;
  final double h = rect.height;
  final double r = math.min(cornerRadius, math.min(w, h) * 0.5);
  final double k = r * 0.72;

  final double l = rect.left;
  final double t = rect.top;
  final double right = rect.right;
  final double b = rect.bottom;

  return Path()
    ..moveTo(l + r, t)
    ..lineTo(right - r, t)
    ..cubicTo(right - r + k, t, right, t + r - k, right, t + r)
    ..lineTo(right, b - r)
    ..cubicTo(right, b - r + k, right - r + k, b, right - r, b)
    ..lineTo(l + r, b)
    ..cubicTo(l + r - k, b, l, b - r + k, l, b - r)
    ..lineTo(l, t + r)
    ..cubicTo(l, t + r - k, l + r - k, t, l + r, t)
    ..close();
}

/// A clean `20x20` `6.5px`-radius squircle checkbox with a single calligraphic
/// checkmark stroke drawn smoothly via [PathMetrics.extractPath].
///
/// Supports tristate indeterminate display with a crisp horizontal bar when
/// [value] is `null`.
class ShioriCheckbox extends StatefulWidget {
  const ShioriCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.activeColor,
    this.enabled = true,
    this.tristate = false,
    this.focusNode,
    this.autofocus = false,
  });

  /// Current checkbox state: `true` (checked), `false` (unchecked), or `null`
  /// (indeterminate tendril dash).
  final bool? value;

  /// Called with the next state on toggle. Passing `null` disables interaction.
  final ValueChanged<bool?>? onChanged;

  /// Optional label displayed beside the seed box.
  final String? label;

  /// Optional fill color override for checked/indeterminate states. Defaults to
  /// `colors.primary`.
  final Color? activeColor;

  /// Whether the checkbox accepts user interaction.
  final bool enabled;

  /// When `true`, tapping cycles `false → true → null → false`.
  final bool tristate;

  /// Optional external focus node for keyboard navigation.
  final FocusNode? focusNode;

  /// Whether the checkbox requests focus on mount.
  final bool autofocus;

  @override
  State<ShioriCheckbox> createState() => _ShioriCheckboxState();
}

class _ShioriCheckboxState extends State<ShioriCheckbox>
    with TickerProviderStateMixin {
  static const Duration _bloomDuration = Duration(milliseconds: 360);
  static const double _boxSize = 20.0;

  late final AnimationController _checkController;
  late final AnimationController _hoverController;
  late final CurvedAnimation _checkAnimation;
  late final CurvedAnimation _hoverAnimation;

  bool _wasIndeterminate = false;
  bool _isHovered = false;
  bool _isFocused = false;
  bool _isPressed = false;

  bool get _isInteractive => widget.enabled && widget.onChanged != null;

  bool get _isActive => widget.value != false;

  @override
  void initState() {
    super.initState();
    _wasIndeterminate = widget.value == null;
    _checkController = AnimationController(
      vsync: this,
      duration: _bloomDuration,
      value: _isActive ? 1.0 : 0.0,
    );
    _checkAnimation = CurvedAnimation(
      parent: _checkController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeOutCubic,
    );

    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _hoverAnimation = CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Duration checkDur =
        ShioriMotion.resolveDuration(context, _bloomDuration);
    final Duration hoverDur = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 220),
    );
    _checkController.duration = checkDur;
    _hoverController.duration = hoverDur;

    if (checkDur == Duration.zero) {
      _checkController.value = _isActive ? 1.0 : 0.0;
    }
    if (hoverDur == Duration.zero) {
      _hoverController.value =
          (_isInteractive && (_isHovered || _isFocused)) ? 1.0 : 0.0;
    }
  }

  @override
  void didUpdateWidget(ShioriCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      if (widget.value != false) {
        _wasIndeterminate = widget.value == null;
      }
      final Duration dur = ShioriMotion.resolveDuration(context, _bloomDuration);
      if (dur == Duration.zero) {
        _checkController.value = _isActive ? 1.0 : 0.0;
      } else if (_isActive) {
        if (oldWidget.value != false && oldWidget.value != widget.value) {
          _checkController.forward(from: 0.0);
        } else {
          _checkController.forward();
        }
      } else {
        _checkController.reverse();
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
    _checkAnimation.dispose();
    _hoverAnimation.dispose();
    _checkController.dispose();
    _hoverController.dispose();
    super.dispose();
  }

  void _animateHover() {
    final bool target = _isInteractive && (_isHovered || _isFocused);
    final Duration dur = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 220),
    );
    if (dur == Duration.zero) {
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
    final bool? nextValue;
    if (widget.tristate) {
      nextValue = switch (widget.value) {
        false => true,
        true => null,
        null => false,
      };
    } else {
      nextValue = switch (widget.value) {
        false => true,
        true => false,
        null => true,
      };
    }
    widget.onChanged!(nextValue);
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography text = theme.typography;
    final Color effectiveActive = widget.activeColor ?? colors.primary;
    final Color markColor = widget.activeColor == null
        ? colors.onPrimary
        : shioriOnSolidColor(effectiveActive);
    final bool drawIndeterminate = widget.value == null ||
        (widget.value == false && _wasIndeterminate);

    final Widget box = AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        _checkAnimation,
        _hoverAnimation,
      ]),
      builder: (BuildContext context, Widget? _) {
        final double t = _checkAnimation.value.clamp(0.0, 1.0);
        final double hoverT = _hoverAnimation.value.clamp(0.0, 1.0);
        final double scale = _isPressed ? 0.93 : 1.0;

        return Transform.scale(
          scale: scale,
          child: SizedBox.square(
            dimension: _boxSize,
            child: CustomPaint(
              painter: _ShioriCheckboxPainter(
                progress: t,
                hoverProgress: hoverT,
                isFocused: _isFocused && _isInteractive,
                indeterminate: drawIndeterminate,
                colors: colors,
                activeColor: effectiveActive,
                markColor: markColor,
              ),
            ),
          ),
        );
      },
    );

    final Widget content = widget.label != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              box,
              const SizedBox(width: ShioriSpacing.sm + 2.0),
              Flexible(
                child: Text(
                  widget.label!,
                  style: text.body.copyWith(
                    color: _isInteractive ? colors.ink : colors.inkSubtle,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          )
        : box;

    return Semantics(
      checked: widget.value == true,
      mixed: widget.value == null,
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
            setState(() => _isHovered = hovered);
            _animateHover();
          }
        },
        onShowFocusHighlight: (bool focused) {
          if (_isFocused != focused) {
            setState(() => _isFocused = focused);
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
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShioriCheckboxPainter extends CustomPainter {
  const _ShioriCheckboxPainter({
    required this.progress,
    required this.hoverProgress,
    required this.isFocused,
    required this.indeterminate,
    required this.colors,
    required this.activeColor,
    required this.markColor,
  });

  final double progress;
  final double hoverProgress;
  final bool isFocused;
  final bool indeterminate;
  final ShioriColorScheme colors;
  final Color activeColor;
  final Color markColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    const double cornerRadius = 6.5;
    final Path squirclePath = _buildSquirclePath(
      rect,
      cornerRadius: cornerRadius,
    );

    // Subtle soft hover halo.
    if (hoverProgress > 0.01) {
      canvas.drawPath(
        squirclePath,
        Paint()
          ..color = activeColor.withValues(alpha: 0.14 * hoverProgress)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0),
      );
    }

    // Squircle fill crossfading from clean recessed surface to primary.
    final Color fillColor = Color.lerp(
      colors.surfaceAlcove,
      activeColor,
      progress,
    )!;
    canvas.drawPath(squirclePath, Paint()..color = fillColor);

    // Crisp rim derived from borderGold, reinforced subtly for non-text visibility.
    final Color idleRim = colors.borderGold.withValues(
      alpha: math.max(colors.borderGold.a, colors.isDark ? 0.24 : 0.22),
    );
    final Color rimColor = Color.lerp(
      Color.lerp(
        idleRim,
        activeColor.withValues(alpha: 0.55),
        hoverProgress,
      )!,
      activeColor,
      progress,
    )!;
    final double rimWidth = lerpDouble(
      lerpDouble(1.2, 1.35, hoverProgress)!,
      1.2,
      progress,
    )!;
    final Path rimPath = _buildSquirclePath(
      rect.deflate(rimWidth * 0.5),
      cornerRadius: cornerRadius - rimWidth * 0.5,
    );
    canvas.drawPath(
      rimPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimWidth
        ..color = rimColor,
    );

    // Single crisp keyboard focus ring.
    if (isFocused) {
      final Path focusPath = _buildSquirclePath(
        rect.inflate(2.5),
        cornerRadius: cornerRadius + 2.5,
      );
      canvas.drawPath(
        focusPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = activeColor.withValues(alpha: 0.55),
      );
    }

    if (progress <= 0.01) {
      return;
    }

    if (indeterminate) {
      _paintIndeterminateBar(canvas, size, progress);
    } else {
      _paintCheckmark(canvas, size, progress);
    }
  }

  void _paintIndeterminateBar(Canvas canvas, Size size, double t) {
    final double cy = size.height * 0.5;
    final double cx = size.width * 0.5;
    final double halfSpan = 4.6 * t;
    canvas.drawLine(
      Offset(cx - halfSpan, cy),
      Offset(cx + halfSpan, cy),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..color = markColor.withValues(alpha: t),
    );
  }

  void _paintCheckmark(Canvas canvas, Size size, double t) {
    final double sx = size.width / 20.0;
    final double sy = size.height / 20.0;

    final Path fullCheck = Path()
      ..moveTo(5.2 * sx, 10.3 * sy)
      ..quadraticBezierTo(6.9 * sx, 12.1 * sy, 8.6 * sx, 13.7 * sy)
      ..quadraticBezierTo(11.7 * sx, 10.1 * sy, 14.9 * sx, 6.4 * sy);

    final Path drawn = Path();
    for (final PathMetric metric in fullCheck.computeMetrics()) {
      drawn.addPath(
        metric.extractPath(0.0, metric.length * t),
        Offset.zero,
      );
    }

    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = markColor.withValues(alpha: t.clamp(0.0, 1.0)),
    );
  }

  @override
  bool shouldRepaint(_ShioriCheckboxPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.hoverProgress != hoverProgress ||
        oldDelegate.isFocused != isFocused ||
        oldDelegate.indeterminate != indeterminate ||
        oldDelegate.colors != colors ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.markColor != markColor;
  }
}

/// A clean `20x20` circular radio button with a `1.6px` primary ring when
/// selected and a pure concentric `9px` inner dot.
class ShioriRadio<T> extends StatefulWidget {
  const ShioriRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.label,
    this.activeColor,
    this.enabled = true,
    this.toggleable = false,
    this.focusNode,
    this.autofocus = false,
  });

  /// Value represented by this radio option.
  final T value;

  /// Currently selected value of the radio group.
  final T? groupValue;

  /// Called with [value] (or `null` when [toggleable] deselects) on selection.
  final ValueChanged<T?>? onChanged;

  /// Optional label displayed beside the radio ring.
  final String? label;

  /// Optional tint override for the selected dot and ring. Defaults to
  /// `colors.primary`.
  final Color? activeColor;

  /// Whether this radio button accepts interaction.
  final bool enabled;

  /// Whether tapping an already-selected radio clears the selection to `null`.
  final bool toggleable;

  /// Optional external focus node for keyboard navigation.
  final FocusNode? focusNode;

  /// Whether this radio requests focus on mount.
  final bool autofocus;

  @override
  State<ShioriRadio<T>> createState() => _ShioriRadioState<T>();
}

class _ShioriRadioState<T> extends State<ShioriRadio<T>>
    with TickerProviderStateMixin {
  static const Duration _selectDuration = Duration(milliseconds: 280);
  static const double _ringSize = 20.0;

  late final AnimationController _selectController;
  late final AnimationController _hoverController;
  late final CurvedAnimation _selectAnimation;
  late final CurvedAnimation _hoverAnimation;

  bool _isHovered = false;
  bool _isFocused = false;
  bool _isPressed = false;

  bool get _isInteractive => widget.enabled && widget.onChanged != null;

  bool get _isSelected => widget.value == widget.groupValue;

  @override
  void initState() {
    super.initState();
    _selectController = AnimationController(
      vsync: this,
      duration: _selectDuration,
      value: _isSelected ? 1.0 : 0.0,
    );
    _selectAnimation = CurvedAnimation(
      parent: _selectController,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeOutCubic,
    );

    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _hoverAnimation = CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Duration selectDur =
        ShioriMotion.resolveDuration(context, _selectDuration);
    final Duration hoverDur = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 220),
    );
    _selectController.duration = selectDur;
    _hoverController.duration = hoverDur;

    if (selectDur == Duration.zero) {
      _selectController.value = _isSelected ? 1.0 : 0.0;
    }
    if (hoverDur == Duration.zero) {
      _hoverController.value =
          (_isInteractive && (_isHovered || _isFocused)) ? 1.0 : 0.0;
    }
  }

  @override
  void didUpdateWidget(ShioriRadio<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool wasSelected = oldWidget.value == oldWidget.groupValue;
    if (_isSelected != wasSelected) {
      final Duration dur =
          ShioriMotion.resolveDuration(context, _selectDuration);
      if (dur == Duration.zero) {
        _selectController.value = _isSelected ? 1.0 : 0.0;
      } else if (_isSelected) {
        _selectController.forward();
      } else {
        _selectController.reverse();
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
    _selectAnimation.dispose();
    _hoverAnimation.dispose();
    _selectController.dispose();
    _hoverController.dispose();
    super.dispose();
  }

  void _animateHover() {
    final bool target = _isInteractive && (_isHovered || _isFocused);
    final Duration dur = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 220),
    );
    if (dur == Duration.zero) {
      _hoverController.value = target ? 1.0 : 0.0;
    } else if (target) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  void _handleSelect() {
    if (!_isInteractive) {
      return;
    }
    if (_isSelected) {
      if (widget.toggleable) {
        widget.onChanged!(null);
      }
      return;
    }
    widget.onChanged!(widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography text = theme.typography;
    final Color effectiveActive = widget.activeColor ?? colors.primary;

    final Widget ring = AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        _selectAnimation,
        _hoverAnimation,
      ]),
      builder: (BuildContext context, Widget? _) {
        final double rawT = _selectAnimation.value;
        final double clampedT = rawT.clamp(0.0, 1.0);
        final double hoverT = _hoverAnimation.value.clamp(0.0, 1.0);
        final double scale = _isPressed ? 0.93 : 1.0;

        return Transform.scale(
          scale: scale,
          child: SizedBox.square(
            dimension: _ringSize,
            child: CustomPaint(
              painter: _ShioriRadioPainter(
                dotScale: rawT.clamp(0.0, 1.15),
                clampedProgress: clampedT,
                hoverProgress: hoverT,
                isFocused: _isFocused && _isInteractive,
                colors: colors,
                activeColor: effectiveActive,
              ),
            ),
          ),
        );
      },
    );

    final Widget content = widget.label != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              ring,
              const SizedBox(width: ShioriSpacing.sm + 2.0),
              Flexible(
                child: Text(
                  widget.label!,
                  style: text.body.copyWith(
                    color: _isInteractive ? colors.ink : colors.inkSubtle,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          )
        : ring;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: _isSelected,
      enabled: _isInteractive,
      label: widget.label,
      onTap: _isInteractive ? _handleSelect : null,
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
              _handleSelect();
              return null;
            },
          ),
        },
        onShowHoverHighlight: (bool hovered) {
          if (_isHovered != hovered) {
            setState(() => _isHovered = hovered);
            _animateHover();
          }
        },
        onShowFocusHighlight: (bool focused) {
          if (_isFocused != focused) {
            setState(() => _isFocused = focused);
            _animateHover();
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _isInteractive ? _handleSelect : null,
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
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShioriRadioPainter extends CustomPainter {
  const _ShioriRadioPainter({
    required this.dotScale,
    required this.clampedProgress,
    required this.hoverProgress,
    required this.isFocused,
    required this.colors,
    required this.activeColor,
  });

  final double dotScale;
  final double clampedProgress;
  final double hoverProgress;
  final bool isFocused;
  final ShioriColorScheme colors;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    final double outerRadius = math.min(size.width, size.height) * 0.5;

    // Subtle soft hover halo.
    if (hoverProgress > 0.01) {
      canvas.drawCircle(
        center,
        outerRadius,
        Paint()
          ..color = activeColor.withValues(alpha: 0.14 * hoverProgress)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0),
      );
    }

    // Recessed circular surface fill.
    canvas.drawCircle(
      center,
      outerRadius - 0.5,
      Paint()..color = colors.surfaceAlcove,
    );

    // Outer crisp rim (borderGold idle -> 1.6px primary selected).
    final Color idleRim = colors.borderGold.withValues(
      alpha: math.max(colors.borderGold.a, colors.isDark ? 0.24 : 0.22),
    );
    final Color outerStrokeColor = Color.lerp(
      Color.lerp(
        idleRim,
        activeColor.withValues(alpha: 0.55),
        hoverProgress,
      )!,
      activeColor,
      clampedProgress,
    )!;
    final double outerStrokeWidth = lerpDouble(
      lerpDouble(1.2, 1.35, hoverProgress)!,
      1.6,
      clampedProgress,
    )!;
    canvas.drawCircle(
      center,
      outerRadius - outerStrokeWidth * 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = outerStrokeWidth
        ..color = outerStrokeColor,
    );

    // Single crisp keyboard focus ring.
    if (isFocused) {
      canvas.drawCircle(
        center,
        outerRadius + 2.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = activeColor.withValues(alpha: 0.55),
      );
    }

    // Pure concentric 9px inner circle (radius 4.5px) scaling in smoothly.
    if (dotScale > 0.01) {
      canvas.drawCircle(
        center,
        4.5 * dotScale,
        Paint()..color = activeColor.withValues(alpha: clampedProgress),
      );
    }
  }

  @override
  bool shouldRepaint(_ShioriRadioPainter oldDelegate) {
    return oldDelegate.dotScale != dotScale ||
        oldDelegate.clampedProgress != clampedProgress ||
        oldDelegate.hoverProgress != hoverProgress ||
        oldDelegate.isFocused != isFocused ||
        oldDelegate.colors != colors ||
        oldDelegate.activeColor != activeColor;
  }
}
