import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/widgets.dart';

import '../theme/theme_barrel.dart';

/// Platform-adaptive Art Nouveau scroll behavior supporting drag scrolling
/// across touch, mouse, trackpad, and stylus devices while framing scrollables
/// with [ShioriVineScrollbar].
class ShioriScrollBehavior extends ScrollBehavior {
  /// Creates a Shiori scroll behavior.
  const ShioriScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.unknown,
  };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return switch (getPlatform(context)) {
      TargetPlatform.iOS || TargetPlatform.macOS => const BouncingScrollPhysics(
        parent: RangeMaintainingScrollPhysics(),
      ),
      TargetPlatform.android ||
      TargetPlatform.fuchsia ||
      TargetPlatform.linux ||
      TargetPlatform.windows => const ClampingScrollPhysics(
        parent: RangeMaintainingScrollPhysics(),
      ),
    };
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return switch (getPlatform(context)) {
      TargetPlatform.iOS || TargetPlatform.macOS => child,
      TargetPlatform.android ||
      TargetPlatform.fuchsia ||
      TargetPlatform.linux ||
      TargetPlatform.windows => StretchingOverscrollIndicator(
        axisDirection: details.direction,
        child: child,
      ),
    };
  }

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return ShioriVineScrollbar(controller: details.controller, child: child);
  }
}

/// Delicate gilded capsule scrollbar thumb that fades softly into view on
/// scroll activity and dissolves quietly once resting.
class ShioriVineScrollbar extends StatefulWidget {
  /// Creates a gilded vine scrollbar wrapping [child].
  const ShioriVineScrollbar({
    super.key,
    required this.child,
    this.controller,
    this.thickness = 6.0,
    this.padding,
    this.thumbVisibility = false,
    this.radius = ShioriRadius.pill,
    this.interactive = true,
    this.fadeDuration = const Duration(milliseconds: 380),
  });

  /// Scrollable subtree observed for scroll notifications.
  final Widget child;

  /// Optional controller enabling direct pointer dragging of the thumb.
  final ScrollController? controller;

  /// Cross-axis thickness of the resting capsule thumb.
  final double thickness;

  /// Optional edge inset around the scrollbar track.
  final EdgeInsets? padding;

  /// Keeps the gilded thumb persistently visible when content is scrollable.
  final bool thumbVisibility;

  /// Corner radius of the capsule thumb.
  final double radius;

  /// Enables hover warmth and thumb drag interaction when [controller] is set.
  final bool interactive;

  /// Duration for the quiet fade-out after scroll activity completes.
  final Duration fadeDuration;

  @override
  State<ShioriVineScrollbar> createState() => _ShioriVineScrollbarState();
}

class _ShioriVineScrollbarState extends State<ShioriVineScrollbar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final _ShioriScrollTrackMetrics _metrics = _ShioriScrollTrackMetrics();

  bool _isHovered = false;
  bool _isDragging = false;
  bool _isScrolling = false;
  bool _canScroll = false;
  bool _isVertical = true;
  bool _syncScheduled = false;
  double _dragStartOffset = 0.0;
  double _dragStartPixels = 0.0;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
      reverseDuration: widget.fadeDuration,
      value: widget.thumbVisibility ? 1.0 : 0.0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncDurations();
  }

  @override
  void didUpdateWidget(covariant ShioriVineScrollbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fadeDuration != widget.fadeDuration) {
      _syncDurations();
    }
    if (oldWidget.thumbVisibility != widget.thumbVisibility) {
      if (widget.thumbVisibility) {
        _fadeIn();
      } else if (!_isHovered && !_isDragging && !_isScrolling) {
        _fadeOut();
      }
    }
  }

  void _syncDurations() {
    _fadeController.duration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 160),
    );
    _fadeController.reverseDuration = ShioriMotion.resolveDuration(
      context,
      widget.fadeDuration,
    );
  }

  void _scheduleHitAreaSync() {
    if (_syncScheduled ||
        (_canScroll == _metrics.canScroll &&
            _isVertical == _metrics.isVertical)) {
      return;
    }
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (!mounted) return;
      if (_canScroll != _metrics.canScroll ||
          _isVertical != _metrics.isVertical) {
        setState(() {
          _canScroll = _metrics.canScroll;
          _isVertical = _metrics.isVertical;
        });
      }
    });
  }

  void _fadeIn() {
    if (!mounted) return;
    if (_fadeController.duration == Duration.zero) {
      _fadeController.value = 1.0;
    } else if (_fadeController.status != AnimationStatus.completed &&
        _fadeController.status != AnimationStatus.forward) {
      _fadeController.forward();
    }
  }

  void _fadeOut() {
    if (!mounted || widget.thumbVisibility || _isHovered || _isDragging) {
      return;
    }
    if (_fadeController.reverseDuration == Duration.zero) {
      _fadeController.value = 0.0;
    } else if (_fadeController.status != AnimationStatus.dismissed &&
        _fadeController.status != AnimationStatus.reverse) {
      _fadeController.reverse();
    }
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) {
      return false;
    }
    _metrics.update(notification.metrics);
    _scheduleHitAreaSync();

    final bool canScroll = _metrics.canScroll;
    if (!canScroll) {
      _isScrolling = false;
      _metrics.setScrolling(false);
      if (_fadeController.value != 0.0) {
        _fadeController.value = 0.0;
      }
      return false;
    }

    if (notification is ScrollStartNotification ||
        notification is ScrollUpdateNotification ||
        notification is OverscrollNotification) {
      _isScrolling = true;
      _metrics.setScrolling(true);
      _fadeIn();
    } else if (notification is ScrollEndNotification) {
      _isScrolling = false;
      _metrics.setScrolling(false);
      _fadeOut();
    }
    return false;
  }

  void _handleDragStart(DragStartDetails details) {
    final ScrollController? controller = widget.controller;
    if (!widget.interactive ||
        controller == null ||
        !controller.hasClients ||
        !_metrics.canScroll) {
      return;
    }
    _isDragging = true;
    _dragStartOffset = _metrics.isVertical
        ? details.localPosition.dy
        : details.localPosition.dx;
    _dragStartPixels = controller.offset;
    _fadeIn();
    setState(() {});
  }

  void _handleDragUpdate(DragUpdateDetails details, Size trackSize) {
    final ScrollController? controller = widget.controller;
    if (!_isDragging || controller == null || !controller.hasClients) {
      return;
    }
    final EdgeInsets resolvedPadding =
        widget.padding ?? const EdgeInsets.all(4.0);
    final double trackLength = _metrics.isVertical
        ? math.max(0.0, trackSize.height - resolvedPadding.vertical)
        : math.max(0.0, trackSize.width - resolvedPadding.horizontal);
    final double thumbLength = _metrics.computeThumbLength(trackLength);
    final double scrollableTrack = math.max(1.0, trackLength - thumbLength);

    final double currentOffset = _metrics.isVertical
        ? details.localPosition.dy
        : details.localPosition.dx;
    final double deltaTrack = currentOffset - _dragStartOffset;
    final double extent = _metrics.maxScrollExtent - _metrics.minScrollExtent;
    final double target =
        (_dragStartPixels + (deltaTrack / scrollableTrack) * extent).clamp(
          _metrics.minScrollExtent,
          _metrics.maxScrollExtent,
        );
    controller.jumpTo(target);
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!_isDragging) return;
    _isDragging = false;
    setState(() {});
    if (!_isScrolling) {
      _fadeOut();
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _metrics.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = ShioriTheme.of(context).colorScheme;
    final TextDirection textDirection =
        Directionality.maybeOf(context) ?? TextDirection.ltr;
    final EdgeInsets resolvedPadding =
        widget.padding ?? const EdgeInsets.all(4.0);
    final bool hasInteractiveController =
        widget.interactive && widget.controller != null;

    final Widget paintedChild = CustomPaint(
      foregroundPainter: _ShioriVineScrollbarPainter(
        metrics: _metrics,
        fadeAnimation: _fadeController,
        idleColor: colors.inkMuted,
        activeColor: colors.primary,
        rimColor: colors.primary.withValues(alpha: 0.25),
        auraColor: colors.primary.withValues(alpha: 0.22),
        thickness: widget.thickness + (_isHovered || _isDragging ? 2.0 : 0.0),
        padding: resolvedPadding,
        radius: widget.radius,
        textDirection: textDirection,
        emphasized: _isHovered || _isDragging,
      ),
      child: widget.child,
    );

    final Widget content = hasInteractiveController && _canScroll
        ? Stack(
            fit: StackFit.passthrough,
            children: <Widget>[paintedChild, _buildHitArea(resolvedPadding)],
          )
        : paintedChild;

    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (ScrollMetricsNotification notification) {
        if (notification.depth == 0) {
          _metrics.update(notification.metrics);
          _scheduleHitAreaSync();
        }
        return false;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: _handleScrollNotification,
        child: content,
      ),
    );
  }

  Widget _buildHitArea(EdgeInsets resolvedPadding) {
    final bool isVertical = _isVertical;
    final double trackThickness =
        widget.thickness +
        (isVertical ? resolvedPadding.horizontal : resolvedPadding.vertical) +
        10.0;
    final Widget hitArea = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size trackSize = constraints.biggest;
        return MouseRegion(
          onEnter: (_) {
            _isHovered = true;
            _fadeIn();
            setState(() {});
          },
          onExit: (_) {
            _isHovered = false;
            setState(() {});
            if (!_isScrolling && !_isDragging) {
              _fadeOut();
            }
          },
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onVerticalDragStart: isVertical ? _handleDragStart : null,
            onVerticalDragUpdate: isVertical
                ? (DragUpdateDetails details) {
                    _handleDragUpdate(details, trackSize);
                  }
                : null,
            onVerticalDragEnd: isVertical ? _handleDragEnd : null,
            onVerticalDragCancel: isVertical
                ? () {
                    _isDragging = false;
                    if (mounted) setState(() {});
                    if (!_isScrolling) _fadeOut();
                  }
                : null,
            onHorizontalDragStart: isVertical ? null : _handleDragStart,
            onHorizontalDragUpdate: isVertical
                ? null
                : (DragUpdateDetails details) {
                    _handleDragUpdate(details, trackSize);
                  },
            onHorizontalDragEnd: isVertical ? null : _handleDragEnd,
            onHorizontalDragCancel: isVertical
                ? null
                : () {
                    _isDragging = false;
                    if (mounted) setState(() {});
                    if (!_isScrolling) _fadeOut();
                  },
          ),
        );
      },
    );
    return isVertical
        ? PositionedDirectional(
            top: 0.0,
            bottom: 0.0,
            end: 0.0,
            width: trackThickness,
            child: hitArea,
          )
        : Positioned(
            left: 0.0,
            right: 0.0,
            bottom: 0.0,
            height: trackThickness,
            child: hitArea,
          );
  }
}

class _ShioriScrollTrackMetrics extends ChangeNotifier {
  double pixels = 0.0;
  double minScrollExtent = 0.0;
  double maxScrollExtent = 0.0;
  double viewportDimension = 0.0;
  Axis axis = Axis.vertical;
  bool reverse = false;
  bool isScrolling = false;

  bool get isVertical => axis == Axis.vertical;

  bool get canScroll =>
      maxScrollExtent - minScrollExtent > 0.5 && viewportDimension > 0.0;

  void setScrolling(bool value) {
    if (isScrolling == value) return;
    isScrolling = value;
    notifyListeners();
  }

  void update(ScrollMetrics metrics) {
    final bool nextReverse =
        metrics.axisDirection == AxisDirection.up ||
        metrics.axisDirection == AxisDirection.left;
    if (pixels == metrics.pixels &&
        minScrollExtent == metrics.minScrollExtent &&
        maxScrollExtent == metrics.maxScrollExtent &&
        viewportDimension == metrics.viewportDimension &&
        axis == metrics.axis &&
        reverse == nextReverse) {
      return;
    }
    pixels = metrics.pixels;
    minScrollExtent = metrics.minScrollExtent;
    maxScrollExtent = metrics.maxScrollExtent;
    viewportDimension = metrics.viewportDimension;
    axis = metrics.axis;
    reverse = nextReverse;
    notifyListeners();
  }

  double computeThumbLength(double trackLength) {
    final double contentExtent =
        viewportDimension + math.max(0.0, maxScrollExtent - minScrollExtent);
    if (contentExtent <= 0.0 || trackLength <= 0.0) {
      return 0.0;
    }
    final double fraction = (viewportDimension / contentExtent).clamp(0.0, 1.0);
    return math.min(trackLength, math.max(32.0, trackLength * fraction));
  }
}

class _ShioriVineScrollbarPainter extends CustomPainter {
  _ShioriVineScrollbarPainter({
    required this.metrics,
    required this.fadeAnimation,
    required this.idleColor,
    required this.activeColor,
    required this.rimColor,
    required this.auraColor,
    required this.thickness,
    required this.padding,
    required this.radius,
    required this.textDirection,
    required this.emphasized,
  }) : super(repaint: Listenable.merge(<Listenable>[metrics, fadeAnimation]));

  final _ShioriScrollTrackMetrics metrics;
  final Animation<double> fadeAnimation;
  final Color idleColor;
  final Color activeColor;
  final Color rimColor;
  final Color auraColor;
  final double thickness;
  final EdgeInsets padding;
  final double radius;
  final TextDirection textDirection;
  final bool emphasized;

  @override
  void paint(Canvas canvas, Size size) {
    final double opacity = fadeAnimation.value.clamp(0.0, 1.0);
    if (opacity <= 0.005 || !metrics.canScroll || size.isEmpty) {
      return;
    }

    final double extent = metrics.maxScrollExtent - metrics.minScrollExtent;
    final double rawProgress = extent > 0.0
        ? (metrics.pixels - metrics.minScrollExtent) / extent
        : 0.0;
    final double progress = (metrics.reverse ? 1.0 - rawProgress : rawProgress)
        .clamp(0.0, 1.0);

    final RRect thumbRect;
    if (metrics.isVertical) {
      final double trackLength = math.max(0.0, size.height - padding.vertical);
      final double thumbLength = metrics.computeThumbLength(trackLength);
      if (thumbLength <= 0.0) return;

      final double thumbTop =
          padding.top + (trackLength - thumbLength) * progress;
      final double left = textDirection == TextDirection.rtl
          ? padding.left
          : size.width - padding.right - thickness;
      thumbRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, thumbTop, thickness, thumbLength),
        Radius.circular(radius),
      );
    } else {
      final double trackLength = math.max(0.0, size.width - padding.horizontal);
      final double thumbLength = metrics.computeThumbLength(trackLength);
      if (thumbLength <= 0.0) return;

      final double thumbLeft =
          padding.left + (trackLength - thumbLength) * progress;
      final double top = size.height - padding.bottom - thickness;
      thumbRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(thumbLeft, top, thumbLength, thickness),
        Radius.circular(radius),
      );
    }

    final bool active = emphasized || metrics.isScrolling;

    // Soft primary halo when hovered or dragged.
    if (emphasized) {
      final Paint auraPaint = Paint()
        ..color = auraColor.withValues(alpha: auraColor.a * opacity * 0.85)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);
      canvas.drawRRect(thumbRect.inflate(1.5), auraPaint);
    }

    // Clean capsule thumb: inkMuted (0.35) resting, primary (0.65) on scroll/drag.
    final Color baseColor = active ? activeColor : idleColor;
    final double fillAlpha = (active ? 0.65 : 0.35) * opacity;
    final Paint fillPaint = Paint()
      ..color = baseColor.withValues(alpha: fillAlpha);
    canvas.drawRRect(thumbRect, fillPaint);

    // Subtle primary rim hairline only while active.
    if (active) {
      final Paint rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = rimColor.withValues(alpha: rimColor.a * opacity);
      canvas.drawRRect(thumbRect, rimPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ShioriVineScrollbarPainter oldDelegate) {
    return oldDelegate.idleColor != idleColor ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.rimColor != rimColor ||
        oldDelegate.auraColor != auraColor ||
        oldDelegate.thickness != thickness ||
        oldDelegate.padding != padding ||
        oldDelegate.radius != radius ||
        oldDelegate.textDirection != textDirection ||
        oldDelegate.emphasized != emphasized ||
        oldDelegate.metrics != metrics ||
        oldDelegate.fadeAnimation != fadeAnimation;
  }
}
