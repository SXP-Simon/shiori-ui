import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/motion.dart';
import '../theme/theme.dart';

/// Captures a frozen snapshot of the outgoing theme frame via
/// [RenderRepaintBoundary] and transitions to the incoming theme either with a
/// calm cross-dissolve or a circular iris expanding from [revealOrigin].
class ShioriThemeCrossFade extends StatefulWidget {
  const ShioriThemeCrossFade({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 380),
    this.revealOrigin,
  });

  final Widget child;
  final Duration duration;
  final Offset? revealOrigin;

  @override
  State<ShioriThemeCrossFade> createState() => _ShioriThemeCrossFadeState();
}

class _ShioriThemeCrossFadeState extends State<ShioriThemeCrossFade>
    with SingleTickerProviderStateMixin {
  final GlobalKey _boundaryKey = GlobalKey();
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..addStatusListener(_handleStatus);

  ShioriThemeData? _lastTheme;
  ui.Image? _snapshot;
  double _snapshotPixelRatio = 1.0;
  Offset? _activeOrigin;
  Color _edgeTint = const Color(0xFFFFFFFF);

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed) {
      _clearSnapshot(rebuild: true);
    }
  }

  void _clearSnapshot({required bool rebuild}) {
    final old = _snapshot;
    _snapshot = null;
    old?.dispose();
    if (rebuild && mounted) {
      setState(() {});
    }
  }

  ui.Image? _captureFrame(double pixelRatio) {
    try {
      final renderObject = _boundaryKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) return null;
      if (!renderObject.hasSize || renderObject.size.isEmpty) return null;
      return renderObject.toImageSync(pixelRatio: pixelRatio);
    } catch (_) {
      return null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ShioriTheme.of(context);
    final previous = _lastTheme;
    _lastTheme = current;

    if (previous == null || previous == current) return;

    final effectiveDuration = context.motionDuration(widget.duration);
    if (context.animationsDisabled || effectiveDuration <= Duration.zero) {
      _clearSnapshot(rebuild: false);
      _controller.stop();
      return;
    }

    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    final captured = _captureFrame(dpr);
    if (captured == null) return;

    final old = _snapshot;
    _snapshot = captured;
    _snapshotPixelRatio = dpr;
    _activeOrigin = widget.revealOrigin;
    _edgeTint = current.colorScheme.surfaceHighlight;
    old?.dispose();

    _controller
      ..duration = effectiveDuration
      ..forward(from: 0.0);
  }

  @override
  void didUpdateWidget(ShioriThemeCrossFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = context.motionDuration(widget.duration);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleStatus)
      ..dispose();
    _snapshot?.dispose();
    _snapshot = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final liveChild = RepaintBoundary(
      key: _boundaryKey,
      child: widget.child,
    );

    final snapshot = _snapshot;
    if (snapshot == null) return liveChild;

    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        liveChild,
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _ThemeSnapshotTransitionPainter(
                image: snapshot,
                pixelRatio: _snapshotPixelRatio,
                animation: _controller,
                revealOrigin: _activeOrigin,
                edgeTint: _edgeTint,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ThemeSnapshotTransitionPainter extends CustomPainter {
  _ThemeSnapshotTransitionPainter({
    required this.image,
    required this.pixelRatio,
    required this.animation,
    required this.revealOrigin,
    required this.edgeTint,
  }) : super(repaint: animation);

  final ui.Image image;
  final double pixelRatio;
  final Animation<double> animation;
  final Offset? revealOrigin;
  final Color edgeTint;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = ShioriEasing.emphasizedDecelerate.transform(
      animation.value.clamp(0.0, 1.0),
    );
    if (t >= 1.0) return;

    final src = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    final dst = Rect.fromLTWH(
      0,
      0,
      image.width / pixelRatio,
      image.height / pixelRatio,
    );

    final origin = revealOrigin;
    if (origin == null) {
      final opacity = (1.0 - t).clamp(0.0, 1.0);
      canvas.drawImageRect(
        image,
        src,
        dst,
        Paint()
          ..color = const Color(0xFFFFFFFF).withValues(alpha: opacity)
          ..filterQuality = FilterQuality.low,
      );
      return;
    }

    final maxRadius = <double>[
      (origin - Offset.zero).distance,
      (origin - Offset(size.width, 0)).distance,
      (origin - Offset(0, size.height)).distance,
      (origin - Offset(size.width, size.height)).distance,
    ].reduce(math.max);
    final radius = maxRadius * t;

    // Punch an expanding circular iris out of the outgoing snapshot so the
    // live incoming widget tree stays mounted without state loss or flicker.
    final mask = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addOval(Rect.fromCircle(center: origin, radius: radius));

    canvas
      ..save()
      ..clipPath(mask);
    canvas.drawImageRect(
      image,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.low,
    );
    canvas.restore();

    if (radius > 2.0) {
      canvas.drawCircle(
        origin,
        radius,
        Paint()
          ..color = edgeTint.withValues(alpha: (1.0 - t) * 0.42)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
  }

  @override
  bool shouldRepaint(_ThemeSnapshotTransitionPainter oldDelegate) =>
      image != oldDelegate.image ||
      pixelRatio != oldDelegate.pixelRatio ||
      animation != oldDelegate.animation ||
      revealOrigin != oldDelegate.revealOrigin ||
      edgeTint != oldDelegate.edgeTint;
}
