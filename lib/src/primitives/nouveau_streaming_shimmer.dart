import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/nouveau_theme.dart';

/// A loading surface, sized to the available space on each bounded axis.
///
/// The angled highlight moves in reading order. A dark surface can be used
/// beneath white text on a cinematic backdrop, even in the light theme.
class NouveauStreamingShimmer extends LeafRenderObjectWidget {
  const NouveauStreamingShimmer({
    super.key,
    this.width,
    this.height,
    this.radius = 0,
    this.onDark = false,
    this.emphasized = false,
  }) : assert(radius >= 0);

  final double? width;
  final double? height;
  final double radius;
  final bool onDark;
  final bool emphasized;

  @override
  RenderBox createRenderObject(BuildContext context) =>
      _RenderShimmer(_style(context), width, height);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderBox renderObject,
  ) {
    (renderObject as _RenderShimmer)
      ..style = _style(context)
      ..dimensions = (width, height);
  }

  _Style _style(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final dark = onDark || palette.brightness == Brightness.dark;
    final contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final animate =
        !(MediaQuery.maybeDisableAnimationsOf(context) ?? false) &&
        TickerMode.of(context);
    final tint = dark
        ? Color.lerp(scheme.primary, Colors.white, .38)!
        : scheme.primary;
    final backdrop = onDark ? const Color(0xFF101617) : scheme.surfaceContainer;
    // Keep a visible silhouette even with reduced motion. A neutral night
    // surface and a hint of the palette accent match the loaded cards.
    // Keep lines and badges distinct from a moving background.
    final weight = switch ((dark, emphasized)) {
      (true, true) => .20,
      (true, false) => .115,
      (false, true) => .30,
      (false, false) => .16,
    };
    final base = Color.alphaBlend(
      tint.withValues(alpha: weight + (contrast ? .09 : 0)),
      backdrop,
    );
    final sheen = Color.alphaBlend(
      (dark ? tint : Colors.white).withValues(
        alpha: dark ? (contrast ? .39 : .29) : (emphasized ? .57 : .84),
      ),
      base,
    );
    return (
      base: base,
      sheen: sheen,
      radius: radius,
      animate: animate,
      rtl: Directionality.maybeOf(context) == TextDirection.rtl,
    );
  }
}

typedef _Style = ({
  Color base,
  Color sheen,
  double radius,
  bool animate,
  bool rtl,
});

/// One frame request covers the entire visible collection. Tiles opt in only
/// from paint, so an unpainted sliver or inactive tab cannot keep a clock alive.
class _Sweep {
  static final _pending = <_RenderShimmer>{};
  static int? _callback;
  static double phase = .25;
  static Duration? _start;

  static void request(_RenderShimmer tile) {
    _pending.add(tile);
    if (_start == null &&
        SchedulerBinding.instance.schedulerPhase ==
            SchedulerPhase.persistentCallbacks) {
      _start = SchedulerBinding.instance.currentFrameTimeStamp;
      phase = .25;
    }
    _callback ??= SchedulerBinding.instance.scheduleFrameCallback(_advance);
  }

  static void forget(_RenderShimmer tile) {
    if (_pending.remove(tile) && _pending.isEmpty && _callback != null) {
      SchedulerBinding.instance.cancelFrameCallbackWithId(_callback!);
      _callback = null;
      _start = null;
    }
  }

  static void _advance(Duration time) {
    _callback = null;
    const period = 1500000;
    _start ??= time;
    phase = (((time - _start!).inMicroseconds + period ~/ 4) % period) / period;
    for (final tile in _pending) {
      tile.markNeedsPaint();
    }
    _pending.clear();
  }
}

class _RenderShimmer extends RenderBox {
  _RenderShimmer(this._style, this._width, this._height);

  _Style _style;
  double? _width;
  double? _height;

  set style(_Style value) {
    if (_style == value) return;
    _style = value;
    if (!value.animate) _Sweep.forget(this);
    markNeedsPaint();
  }

  set dimensions((double?, double?) value) {
    if ((_width, _height) == value) return;
    _width = value.$1;
    _height = value.$2;
    markNeedsLayout();
  }

  @override
  void detach() {
    _Sweep.forget(this);
    super.detach();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _width ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) => _width ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) => _height ?? 0;

  @override
  double computeMaxIntrinsicHeight(double width) => _height ?? 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(
      _width ??
          (constraints.hasBoundedWidth
              ? constraints.maxWidth
              : constraints.minWidth),
      _height ??
          (constraints.hasBoundedHeight
              ? constraints.maxHeight
              : constraints.minHeight),
    ),
  );

  @override
  void performLayout() => size = computeDryLayout(constraints);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return;
    final rect = offset & size;
    final paint = Paint()..color = _style.base;
    if (_style.animate) {
      _Sweep.request(this);
      final span = (size.width * .55).clamp(42.0, 260.0);
      final tilt = math.min(size.height * .22, span * .65);
      final travel = size.width + span * 2 + tilt;
      final phase = _style.rtl ? 1 - _Sweep.phase : _Sweep.phase;
      final center = rect.left - span - tilt / 2 + travel * phase;
      final dy = tilt * span / size.height;
      paint.shader = ui.Gradient.linear(
        Offset(center - span, rect.center.dy - dy),
        Offset(center + span, rect.center.dy + dy),
        [_style.base, _style.sheen, _style.base],
        const [0, .5, 1],
      );
    }
    if (_style.radius == 0) {
      context.canvas.drawRect(rect, paint);
    } else {
      context.canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(_style.radius)),
        paint,
      );
    }
  }
}

/// A line with a fractional length and the same baseline spacing as the text
/// it replaces. Use inside a bounded column or an Expanded in a row.
class NouveauSkeletonLine extends StatelessWidget {
  const NouveauSkeletonLine({
    super.key,
    this.fraction = 1,
    this.height = 12,
    this.lineHeight,
    this.onDark = false,
    this.emphasized = false,
  }) : assert(fraction > 0 && fraction <= 1);

  final double fraction;
  final double height;
  final double? lineHeight;
  final bool onDark;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: lineHeight ?? height,
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: fraction,
        child: NouveauStreamingShimmer(
          height: height,
          radius: height * .4,
          onDark: onDark,
          emphasized: emphasized,
        ),
      ),
    ),
  );
}
