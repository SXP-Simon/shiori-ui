import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/motion.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Continuous-curvature squircle checkbox with spring pop and
/// `PathMetric`-animated checkmark stroke (or minus dash for tristate `null`).
class ShioriCheckbox extends StatefulWidget {
  const ShioriCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
    this.enabled = true,
    this.tristate = false,
    this.activeColor,
    this.semanticLabel,
  }) : assert(
         tristate || value != null,
         'ShioriCheckbox.value cannot be null unless tristate is true.',
       );

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final String? label;
  final String? description;
  final bool enabled;
  final bool tristate;
  final Color? activeColor;
  final String? semanticLabel;

  @override
  State<ShioriCheckbox> createState() => _ShioriCheckboxState();
}

class _ShioriCheckboxState extends State<ShioriCheckbox>
    with TickerProviderStateMixin {
  late final AnimationController _strokeController;
  late final Animation<double> _strokeCurve;
  late final AnimationController _popController;
  late final Animation<double> _popScale;

  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;
  bool _wasChecked = false;
  bool? _lastMark;

  bool get _interactive => widget.enabled && widget.onChanged != null;
  bool get _isMarked => widget.value == true || widget.value == null;

  @override
  void initState() {
    super.initState();
    _wasChecked = _isMarked;
    _lastMark = widget.value;
    _strokeController = AnimationController(
      vsync: this,
      value: _isMarked ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 240),
    );
    _strokeCurve = CurvedAnimation(
      parent: _strokeController,
      curve: ShioriEasing.emphasizedDecelerate,
      reverseCurve: ShioriEasing.standardAccelerate,
    );
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _popScale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 1.12)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 42,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.12, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 58,
      ),
    ]).animate(_popController);
  }

  @override
  void didUpdateWidget(ShioriCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    final marked = _isMarked;
    if (marked) {
      _lastMark = widget.value;
    }
    if (oldWidget.value != widget.value) {
      final dur = context.motionDuration(const Duration(milliseconds: 220));
      if (marked && !_wasChecked) {
        if (dur == Duration.zero) {
          _strokeController.value = 1.0;
        } else {
          _strokeController.duration = dur;
          _strokeController.forward(from: 0);
          _popController.duration = context.motionDuration(
            const Duration(milliseconds: 260),
          );
          _popController.forward(from: 0);
        }
      } else if (!marked && _wasChecked) {
        if (dur == Duration.zero) {
          _strokeController.value = 0.0;
        } else {
          _strokeController.duration = dur * 0.7;
          _strokeController.reverse();
        }
      } else if (marked && _wasChecked) {
        // Switching between true and null in tristate mode.
        if (dur == Duration.zero) {
          _strokeController.value = 1.0;
        } else {
          _strokeController.duration = dur;
          _strokeController.forward(from: 0);
        }
      }
      _wasChecked = marked;
    }
  }

  @override
  void dispose() {
    _strokeController.dispose();
    _popController.dispose();
    super.dispose();
  }

  void _handleToggle() {
    if (!_interactive) return;
    HapticFeedback.selectionClick();
    final bool? next;
    if (widget.tristate) {
      next = switch (widget.value) {
        false => true,
        true => null,
        null => false,
      };
    } else {
      next = !(widget.value ?? false);
    }
    widget.onChanged!(next);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.shioriText;
    final resolvedActive = widget.activeColor ?? colors.primary;
    final idleFill = colors.isDark ? colors.inset : colors.card;
    final fill = _isMarked ? resolvedActive : idleFill;
    final borderColor = _isMarked
        ? resolvedActive
        : _hovered && _interactive
        ? colors.foreground.withValues(alpha: 0.62)
        : colors.input;

    final box = AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        _strokeController,
        _popController,
      ]),
      builder: (context, _) {
        final pressScale = _pressed ? 0.92 : 1.0;
        return Transform.scale(
          scale: _popScale.value * pressScale,
          child: AnimatedContainer(
            duration: context.motionDuration(const Duration(milliseconds: 160)),
            curve: ShioriEasing.standard,
            width: 20,
            height: 20,
            decoration: ShapeDecoration(
              color: fill,
              shape: ShioriShape.xs(
                side: BorderSide(color: borderColor, width: 1.5),
              ),
              shadows: _focused
                  ? <BoxShadow>[
                      BoxShadow(
                        color: resolvedActive.withValues(
                          alpha: colors.isDark ? 0.32 : 0.18,
                        ),
                        spreadRadius: 3,
                      ),
                    ]
                  : _hovered && _interactive && !_isMarked
                  ? <BoxShadow>[
                      BoxShadow(
                        color: colors.foreground.withValues(alpha: 0.06),
                        spreadRadius: 3,
                      ),
                    ]
                  : null,
            ),
            child: CustomPaint(
              painter: _CheckGlyphPainter(
                progress: _strokeCurve.value,
                indeterminate: _lastMark == null,
                color: colors.onPrimary,
              ),
            ),
          ),
        );
      },
    );

    final hasCopy = widget.label != null || widget.description != null;
    final content = hasCopy
        ? Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 1.5),
                child: box,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (widget.label != null)
                      Text(
                        widget.label!,
                        style: typography.bodyMedium.copyWith(
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                          color: colors.foreground,
                        ),
                      ),
                    if (widget.description != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        widget.description!,
                        style: typography.bodySmall.copyWith(
                          height: 1.45,
                          color: colors.mutedForeground,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          )
        : box;

    final control = Semantics(
      checked: widget.value == true,
      mixed: widget.value == null,
      enabled: _interactive,
      label: widget.semanticLabel ?? widget.label,
      onTap: _interactive ? _handleToggle : null,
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
              _handleToggle();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) {
            if (_interactive) setState(() => _pressed = true);
          },
          onTapUp: (_) {
            if (_pressed) setState(() => _pressed = false);
          },
          onTapCancel: () {
            if (_pressed) setState(() => _pressed = false);
          },
          onTap: _interactive ? _handleToggle : null,
          child: Padding(
            padding: hasCopy
                ? const EdgeInsets.symmetric(vertical: 4)
                : const EdgeInsets.all(4),
            child: content,
          ),
        ),
      ),
    );

    return widget.enabled ? control : Opacity(opacity: 0.45, child: control);
  }
}

class _CheckGlyphPainter extends CustomPainter {
  const _CheckGlyphPainter({
    required this.progress,
    required this.indeterminate,
    required this.color,
  });

  final double progress;
  final bool indeterminate;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.01) return;

    final sx = size.width / 20.0;
    final sy = size.height / 20.0;
    final path = Path();
    if (indeterminate) {
      path
        ..moveTo(5.2 * sx, 10.0 * sy)
        ..lineTo(14.8 * sx, 10.0 * sy);
    } else {
      path
        ..moveTo(4.7 * sx, 10.1 * sy)
        ..lineTo(8.5 * sx, 13.9 * sy)
        ..lineTo(15.3 * sx, 6.2 * sy);
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final metric in path.computeMetrics()) {
      final extracted = metric.extractPath(0, metric.length * progress);
      canvas.drawPath(extracted, paint);
    }
  }

  @override
  bool shouldRepaint(_CheckGlyphPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      indeterminate != oldDelegate.indeterminate ||
      color != oldDelegate.color;
}

/// Tactile concentric ink dot radio button.
class ShioriRadio<T> extends StatefulWidget {
  const ShioriRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.label,
    this.description,
    this.enabled = true,
    this.activeColor,
    this.semanticLabel,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final String? description;
  final bool enabled;
  final Color? activeColor;
  final String? semanticLabel;

  @override
  State<ShioriRadio<T>> createState() => _ShioriRadioState<T>();
}

class _ShioriRadioState<T> extends State<ShioriRadio<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dotController;
  late final Animation<double> _dotScale;
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _selected => widget.value == widget.groupValue;
  bool get _interactive => widget.enabled && widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      value: _selected ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 220),
    );
    _dotScale = CurvedAnimation(
      parent: _dotController,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void didUpdateWidget(ShioriRadio<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final selected = _selected;
    if ((oldWidget.value == oldWidget.groupValue) != selected) {
      final dur = context.motionDuration(const Duration(milliseconds: 220));
      if (dur == Duration.zero) {
        _dotController.value = selected ? 1.0 : 0.0;
      } else if (selected) {
        _dotController.duration = dur;
        _dotController.forward();
      } else {
        _dotController.duration = dur * 0.72;
        _dotController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _dotController.dispose();
    super.dispose();
  }

  void _select() {
    if (!_interactive || _selected) return;
    HapticFeedback.selectionClick();
    widget.onChanged!(widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.shioriText;
    final resolvedActive = widget.activeColor ?? colors.primary;
    final idleFill = colors.isDark ? colors.inset : colors.card;
    final ringColor = _selected
        ? resolvedActive
        : _hovered && _interactive
        ? colors.foreground.withValues(alpha: 0.62)
        : colors.input;

    final circle = AnimatedBuilder(
      animation: _dotController,
      builder: (context, _) => Transform.scale(
        scale: _pressed ? 0.91 : 1.0,
        child: AnimatedContainer(
          duration: context.motionDuration(const Duration(milliseconds: 160)),
          curve: ShioriEasing.standard,
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: idleFill,
            border: Border.all(
              color: ringColor,
              width: _selected ? 2.0 : 1.5,
            ),
            boxShadow: _focused
                ? <BoxShadow>[
                    BoxShadow(
                      color: resolvedActive.withValues(
                        alpha: colors.isDark ? 0.32 : 0.18,
                      ),
                      spreadRadius: 3,
                    ),
                  ]
                : _hovered && _interactive && !_selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: colors.foreground.withValues(alpha: 0.06),
                      spreadRadius: 3,
                    ),
                  ]
                : null,
          ),
          child: Transform.scale(
            scale: _dotScale.value.clamp(0.0, 1.3),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: resolvedActive,
              ),
              child: const SizedBox.square(dimension: 9.5),
            ),
          ),
        ),
      ),
    );

    final hasCopy = widget.label != null || widget.description != null;
    final content = hasCopy
        ? Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 1.5),
                child: circle,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (widget.label != null)
                      Text(
                        widget.label!,
                        style: typography.bodyMedium.copyWith(
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                          color: colors.foreground,
                        ),
                      ),
                    if (widget.description != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        widget.description!,
                        style: typography.bodySmall.copyWith(
                          height: 1.45,
                          color: colors.mutedForeground,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          )
        : circle;

    final control = Semantics(
      inMutuallyExclusiveGroup: true,
      checked: _selected,
      enabled: _interactive,
      label: widget.semanticLabel ?? widget.label,
      onTap: _interactive ? _select : null,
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
              _select();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) {
            if (_interactive) setState(() => _pressed = true);
          },
          onTapUp: (_) {
            if (_pressed) setState(() => _pressed = false);
          },
          onTapCancel: () {
            if (_pressed) setState(() => _pressed = false);
          },
          onTap: _interactive ? _select : null,
          child: Padding(
            padding: hasCopy
                ? const EdgeInsets.symmetric(vertical: 4)
                : const EdgeInsets.all(4),
            child: content,
          ),
        ),
      ),
    );

    return widget.enabled ? control : Opacity(opacity: 0.45, child: control);
  }
}
