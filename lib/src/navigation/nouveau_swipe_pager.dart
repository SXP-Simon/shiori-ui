import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nouveau_theme.dart';

/// Controlled horizontal swipe pager for switching between sibling tabs or
/// schedule days while preserving each visited page's scroll state.
///
/// Follows Animeko/Kazumi granularity: touch and trackpad horizontal swipes
/// switch between top-level panes without stealing drags from nested horizontal
/// strips (such as `NouveauScrollStrip` or `NouveauDayPillStrip`). Mouse
/// dragging stays disabled by default unless [enableMouseDrag] is `true`.
class NouveauSwipePager extends StatefulWidget {
  const NouveauSwipePager({
    super.key,
    required this.count,
    required this.index,
    required this.onIndexChanged,
    required this.itemBuilder,
    this.enabled = true,
    this.keepAlive = true,
    this.enableMouseDrag = false,
    this.haptics = true,
    this.physics,
  }) : assert(count >= 0);

  /// Total number of pages.
  final int count;

  /// Currently selected page index (clamped to `[0, count - 1]`).
  final int index;

  /// Called when the user swipes to a different page.
  final ValueChanged<int> onIndexChanged;

  /// Builds the content for the page at `index`.
  final IndexedWidgetBuilder itemBuilder;

  /// When `false`, horizontal swiping is disabled while programmatic [index]
  /// transitions still work.
  final bool enabled;

  /// Keeps visited pages alive in memory so their scroll offsets and filters
  /// remain intact when swiping back.
  final bool keepAlive;

  /// Enables click-and-drag paging with a desktop mouse. Defaults to `false` so
  /// desktop text selection and pointer clicks retain platform behavior.
  final bool enableMouseDrag;

  /// Triggers a subtle selection haptic tick when a user swipe lands on a new
  /// page.
  final bool haptics;

  /// Optional custom scroll physics when [enabled] is `true`.
  final ScrollPhysics? physics;

  @override
  State<NouveauSwipePager> createState() => _NouveauSwipePagerState();
}

class _NouveauSwipePagerState extends State<NouveauSwipePager> {
  late PageController _controller;
  late int _currentIndex;
  int? _animatingTo;
  bool _dragging = false;

  int get _clampedIndex =>
      widget.count <= 0 ? 0 : widget.index.clamp(0, widget.count - 1);

  @override
  void initState() {
    super.initState();
    _currentIndex = _clampedIndex;
    _controller = PageController(initialPage: _currentIndex);
  }

  @override
  void didUpdateWidget(covariant NouveauSwipePager oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _clampedIndex;
    if (widget.count <= 0) {
      _currentIndex = 0;
      _animatingTo = null;
      return;
    }
    if (oldWidget.count != widget.count && _controller.hasClients) {
      _currentIndex = next;
      _animatingTo = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.hasClients) {
          _controller.jumpToPage(next);
        }
      });
      return;
    }
    if (next == _currentIndex) return;
    _currentIndex = next;
    if (!_controller.hasClients) return;
    final page = _controller.page?.round();
    if (page == next) {
      _animatingTo = null;
      return;
    }
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final distance = page == null ? 1 : (page - next).abs();
    if (reduceMotion || distance > 2) {
      _animatingTo = null;
      _controller.jumpToPage(next);
    } else {
      _animatingTo = next;
      _controller
          .animateToPage(
            next,
            duration: NouveauMotion.quick,
            curve: NouveauMotion.curve,
          )
          .whenComplete(() {
            if (mounted && _animatingTo == next) {
              setState(() => _animatingTo = null);
            }
          });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handlePageChanged(int page) {
    final target = _animatingTo;
    if (target != null) {
      if (page == target) {
        _animatingTo = null;
      }
      return;
    }
    if (page == _currentIndex) return;
    setState(() => _currentIndex = page);
    if (widget.haptics) {
      HapticFeedback.selectionClick();
    }
    widget.onIndexChanged(page);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.count <= 0) return const SizedBox.shrink();
    final behavior = ScrollConfiguration.of(context);
    final devices = <PointerDeviceKind>{
      ...behavior.dragDevices,
      PointerDeviceKind.touch,
      PointerDeviceKind.trackpad,
      PointerDeviceKind.stylus,
    };
    if (widget.enableMouseDrag) {
      devices.add(PointerDeviceKind.mouse);
    } else {
      devices.remove(PointerDeviceKind.mouse);
    }

    final physics = widget.enabled
        ? (widget.physics ?? const PageScrollPhysics())
        : const NeverScrollableScrollPhysics();

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.depth != 0) return false;
        if (notification is ScrollStartNotification && !_dragging) {
          setState(() => _dragging = true);
        } else if (notification is ScrollEndNotification && _dragging) {
          setState(() => _dragging = false);
        }
        return false;
      },
      child: ScrollConfiguration(
        behavior: behavior.copyWith(dragDevices: devices, scrollbars: false),
        child: PageView.builder(
          controller: _controller,
          itemCount: widget.count,
          physics: physics,
          onPageChanged: _handlePageChanged,
          itemBuilder: (context, index) {
            final active = index == _currentIndex;
            final visible = active || _dragging || _animatingTo != null;
            return _SwipePageSlot(
              keepAlive: widget.keepAlive,
              active: active,
              visible: visible,
              child: widget.itemBuilder(context, index),
            );
          },
        ),
      ),
    );
  }
}

class _SwipePageSlot extends StatefulWidget {
  const _SwipePageSlot({
    required this.keepAlive,
    required this.active,
    required this.visible,
    required this.child,
  });

  final bool keepAlive;
  final bool active;
  final bool visible;
  final Widget child;

  @override
  State<_SwipePageSlot> createState() => _SwipePageSlotState();
}

class _SwipePageSlotState extends State<_SwipePageSlot>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => widget.keepAlive;

  @override
  void didUpdateWidget(covariant _SwipePageSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.keepAlive != widget.keepAlive) {
      updateKeepAlive();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return TickerMode(
      enabled: widget.visible,
      child: ExcludeFocus(excluding: !widget.active, child: widget.child),
    );
  }
}
