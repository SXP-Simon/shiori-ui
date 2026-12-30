import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

/// Live progress controller shared between a [NouveauSwipePager] and any linked
/// tab or day indicator (`NouveauTabs`, `PrismSegmentedPill`,
/// `NouveauDayPillStrip`).
///
/// Implements [ValueListenable<double>] where [value] is the continuous page
/// position in `[0, count - 1]`. Passing the same controller to both the tab
/// strip and [NouveauSwipePager] keeps indicators, underlines, and active text
/// colors tracking the user's finger 1:1 during drags and glides.
class NouveauPagerController extends ChangeNotifier
    implements ValueListenable<double> {
  NouveauPagerController({int initialPage = 0})
    : _value = initialPage.toDouble();

  double _value;
  bool _dragging = false;
  int _count = 0;
  bool _disposed = false;
  bool _deferredNotify = false;

  @override
  double get value => _value;

  /// Nearest discrete page index.
  int get index => _value.round();

  /// Whether the user is currently dragging the linked pager.
  bool get isDragging => _dragging;

  /// Current page count reported by the attached [NouveauSwipePager].
  int get count => _count;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _sync(double page, {bool? dragging, int? count, bool notify = true}) {
    if (_disposed) return;
    final nextDragging = dragging ?? _dragging;
    final nextCount = count ?? _count;
    final changed =
        (page - _value).abs() > 0.0005 ||
        nextDragging != _dragging ||
        nextCount != _count;
    if (!changed) return;
    _value = page;
    _dragging = nextDragging;
    _count = nextCount;
    if (!notify) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      if (!_deferredNotify) {
        _deferredNotify = true;
        SchedulerBinding.instance.addPostFrameCallback((_) {
          _deferredNotify = false;
          if (!_disposed) notifyListeners();
        });
      }
      return;
    }
    notifyListeners();
  }
}

class _NouveauPagerHost extends InheritedWidget {
  const _NouveauPagerHost({
    required this.state,
    required this.depth,
    required super.child,
  });

  final _NouveauSwipePagerState state;
  final int depth;

  static _NouveauPagerHost? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NouveauPagerHost>();

  @override
  bool updateShouldNotify(_NouveauPagerHost oldWidget) =>
      oldWidget.state != state || oldWidget.depth != depth;
}

/// Controlled horizontal swipe pager for switching between sibling tabs or
/// schedule days with fluid transition visuals and multi-level nested handoff.
///
/// Features:
/// - **Finger-tracking indicators**: pass an optional [NouveauPagerController]
///   to sync `NouveauTabs`, `PrismSegmentedPill`, or `NouveauDayPillStrip` 1:1
///   with live drag progress.
/// - **Fluid directional transitions**: programmatic tab taps smoothly animate
///   adjacent pages and perform a clean single-step directional slide for
///   distant jumps without flashing intermediate pages. During drags, pages
///   breathe subtly in opacity and scale (bypassed when settled or when
///   reduced motion is enabled).
/// - **Multi-level nested edge handoff**: when a [NouveauSwipePager] is nested
///   inside an outer [NouveauSwipePager], dragging outward from the inner
///   pager's first or last page transfers the live drag directly to the outer
///   pager without dead-wall resistance, while single swipes landing on an
///   inner edge still stop cleanly before handoff.
/// - **Cross-window boundary callback**: supply [onBoundarySwipe] to step
///   seamlessly across adjacent windows (for example, Past 7 days ↔ Next 7 days).
class NouveauSwipePager extends StatefulWidget {
  const NouveauSwipePager({
    super.key,
    required this.count,
    required this.index,
    required this.onIndexChanged,
    required this.itemBuilder,
    this.controller,
    this.enabled = true,
    this.keepAlive = true,
    this.enableMouseDrag = false,
    this.haptics = true,
    this.animateIndexChanges = true,
    this.onBoundarySwipe,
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

  /// Optional controller publishing continuous page progress to tab bars and
  /// day ribbons.
  final NouveauPagerController? controller;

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
  /// page or hands off across a boundary.
  final bool haptics;

  /// Smoothly animates programmatic [index] changes (such as tapping a tab)
  /// unless reduced motion is active.
  final bool animateIndexChanges;

  /// Called when the user deliberately swipes past the first (`-1`) or last
  /// (`+1`) page and no outer [NouveauSwipePager] can accept the handoff.
  final ValueChanged<int>? onBoundarySwipe;

  /// Optional custom scroll physics when [enabled] is `true`.
  final ScrollPhysics? physics;

  @override
  State<NouveauSwipePager> createState() => _NouveauSwipePagerState();
}

class _NouveauSwipePagerState extends State<NouveauSwipePager> {
  static const _transitionDuration = Duration(milliseconds: 260);
  static const _overscrollHandoffThreshold = 34.0;
  static const _boundarySwipeThreshold = 48.0;

  late PageController _pageController;
  late int _currentIndex;
  int? _animatingTo;
  bool _dragging = false;

  // For distant programmatic jumps (> 1 page), remap the 1-step slide back
  // onto the full indicator span so tab bars glide smoothly across all tabs.
  double? _jumpIndicatorFrom;
  double? _jumpIndicatorTo;
  double? _jumpSlideFrom;
  bool _suppressScrollNotify = false;

  // Nested edge-handoff state.
  _NouveauPagerHost? _parentHost;
  Drag? _delegatedDrag;
  int _delegatedDirection = 0;
  bool _dragStartedAtMin = false;
  bool _dragStartedAtMax = false;
  double _boundaryOverscroll = 0.0;
  bool _boundaryNotified = false;

  int get _clampedIndex =>
      widget.count <= 0 ? 0 : widget.index.clamp(0, widget.count - 1);

  @override
  void initState() {
    super.initState();
    _currentIndex = _clampedIndex;
    _pageController = PageController(initialPage: _currentIndex);
    _pageController.addListener(_handleScroll);
    widget.controller?._sync(
      _currentIndex.toDouble(),
      dragging: false,
      count: widget.count,
      notify: false,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _parentHost = _NouveauPagerHost.maybeOf(context);
  }

  @override
  void didUpdateWidget(covariant NouveauSwipePager oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _clampedIndex;
    if (oldWidget.controller != widget.controller) {
      widget.controller?._sync(
        next.toDouble(),
        dragging: _dragging,
        count: widget.count,
        notify: false,
      );
    }
    if (widget.count <= 0) {
      _currentIndex = 0;
      _animatingTo = null;
      _clearJumpRemap();
      widget.controller?._sync(0, dragging: false, count: 0, notify: false);
      return;
    }
    if (oldWidget.count != widget.count && _pageController.hasClients) {
      _currentIndex = next;
      _animatingTo = null;
      _clearJumpRemap();
      widget.controller?._sync(
        next.toDouble(),
        dragging: false,
        count: widget.count,
        notify: false,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pageController.hasClients) {
          _pageController.jumpToPage(next);
        }
      });
      return;
    }
    if (next == _currentIndex) return;
    final previous = _currentIndex;
    _currentIndex = next;
    if (!_pageController.hasClients) {
      widget.controller?._sync(
        next.toDouble(),
        dragging: false,
        count: widget.count,
        notify: false,
      );
      return;
    }
    final livePage = _pageController.position.hasContentDimensions
        ? (_pageController.page ?? previous.toDouble())
        : previous.toDouble();
    if ((livePage - next).abs() < 0.001) {
      _animatingTo = null;
      _clearJumpRemap();
      widget.controller?._sync(
        next.toDouble(),
        dragging: _dragging,
        count: widget.count,
        notify: false,
      );
      return;
    }

    final disableMotion =
        !widget.animateIndexChanges || MediaQuery.disableAnimationsOf(context);
    if (disableMotion) {
      _animatingTo = next;
      _clearJumpRemap();
      _suppressScrollNotify = true;
      try {
        _pageController.jumpToPage(next);
      } finally {
        _suppressScrollNotify = false;
      }
      _animatingTo = null;
      widget.controller?._sync(
        next.toDouble(),
        dragging: false,
        count: widget.count,
        notify: false,
      );
      return;
    }

    _animatingTo = next;
    final distance = (next - livePage).abs();
    if (distance > 1.35) {
      // Position silently 1 step adjacent to target so we slide cleanly into the
      // destination without flashing unrelated intermediate pages.
      final stepStart = next > livePage ? next - 1 : next + 1;
      _jumpIndicatorFrom = livePage;
      _jumpIndicatorTo = next.toDouble();
      _jumpSlideFrom = stepStart.toDouble();
      _suppressScrollNotify = true;
      try {
        _pageController.jumpToPage(stepStart);
      } finally {
        _suppressScrollNotify = false;
      }
    } else {
      _clearJumpRemap();
    }
    unawaited(
      _pageController
          .animateToPage(
            next,
            duration: _transitionDuration,
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() {
            if (!mounted) return;
            if (_animatingTo == next) {
              _animatingTo = null;
              _clearJumpRemap();
              widget.controller?._sync(
                _currentIndex.toDouble(),
                dragging: _dragging,
                count: widget.count,
              );
              setState(() {});
            }
          }),
    );
  }

  @override
  void dispose() {
    _cancelDelegatedDrag();
    _pageController.removeListener(_handleScroll);
    _pageController.dispose();
    super.dispose();
  }

  void _clearJumpRemap() {
    _jumpIndicatorFrom = null;
    _jumpIndicatorTo = null;
    _jumpSlideFrom = null;
  }

  void _handleScroll() {
    if (_suppressScrollNotify) return;
    final ctrl = widget.controller;
    if (ctrl == null ||
        !_pageController.hasClients ||
        !_pageController.position.hasContentDimensions) {
      return;
    }
    final raw = _pageController.page;
    if (raw == null) return;
    double reported = raw;
    if (_jumpIndicatorFrom != null &&
        _jumpIndicatorTo != null &&
        _jumpSlideFrom != null) {
      final span = _jumpIndicatorTo! - _jumpSlideFrom!;
      final t = span.abs() < 0.001
          ? 1.0
          : ((raw - _jumpSlideFrom!) / span).clamp(0.0, 1.0);
      reported = lerpDouble(_jumpIndicatorFrom, _jumpIndicatorTo, t) ?? raw;
    }
    ctrl._sync(
      reported.clamp(0.0, (widget.count - 1).clamp(0, widget.count).toDouble()),
      dragging: _dragging,
      count: widget.count,
    );
  }

  void _handlePageChanged(int page) {
    final target = _animatingTo;
    if (target != null) {
      if (page == target) {
        _animatingTo = null;
        _clearJumpRemap();
      }
      return;
    }
    if (page == _currentIndex) return;
    setState(() => _currentIndex = page);
    widget.controller?._sync(
      page.toDouble(),
      dragging: _dragging,
      count: widget.count,
    );
    if (widget.haptics) {
      HapticFeedback.selectionClick();
    }
    widget.onIndexChanged(page);
  }

  bool _canAcceptEdgeDirection(int direction) {
    if (!widget.enabled || widget.count <= 1) return false;
    if (direction < 0) return _currentIndex > 0;
    if (direction > 0) return _currentIndex < widget.count - 1;
    return false;
  }

  _NouveauSwipePagerState? _findEligibleAncestor(int direction) {
    var host = _parentHost;
    while (host != null) {
      if (host.state._canAcceptEdgeDirection(direction)) {
        return host.state;
      }
      host = host.state._parentHost;
    }
    return null;
  }

  Drag? _startDelegatedDrag(DragStartDetails details) {
    if (!widget.enabled ||
        !_pageController.hasClients ||
        !_pageController.position.hasContentDimensions) {
      return null;
    }
    return _pageController.position.drag(details, () {});
  }

  void _endDelegatedDrag(DragEndDetails details) {
    final drag = _delegatedDrag;
    _delegatedDrag = null;
    _delegatedDirection = 0;
    drag?.end(details);
  }

  void _cancelDelegatedDrag() {
    final drag = _delegatedDrag;
    _delegatedDrag = null;
    _delegatedDirection = 0;
    drag?.cancel();
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) return false;

    if (notification is ScrollStartNotification) {
      if (!_dragging) {
        setState(() => _dragging = true);
      }
      _boundaryOverscroll = 0.0;
      _boundaryNotified = false;
      final metrics = notification.metrics;
      _dragStartedAtMin = metrics.pixels <= metrics.minScrollExtent + 1.0;
      _dragStartedAtMax = metrics.pixels >= metrics.maxScrollExtent - 1.0;
      if (notification.dragDetails != null) {
        // User touch cancels any in-flight programmatic jump remap.
        _animatingTo = null;
        _clearJumpRemap();
      }
      return false;
    }

    if (notification is OverscrollNotification) {
      final details = notification.dragDetails;
      if (details == null || notification.overscroll == 0) return false;
      final dir = notification.overscroll > 0 ? 1 : -1;
      _boundaryOverscroll += notification.overscroll;

      if (_delegatedDrag != null) {
        if (dir == _delegatedDirection) {
          _delegatedDrag!.update(details);
          return true;
        }
        _endDelegatedDrag(DragEndDetails());
        return false;
      }

      final startedAtEdge =
          (dir < 0 && _dragStartedAtMin) || (dir > 0 && _dragStartedAtMax);
      final deliberateOverscroll =
          _boundaryOverscroll.abs() >= _overscrollHandoffThreshold;

      if (startedAtEdge || deliberateOverscroll) {
        final ancestor = _findEligibleAncestor(dir);
        if (ancestor != null) {
          final drag = ancestor._startDelegatedDrag(
            DragStartDetails(
              globalPosition: details.globalPosition,
              localPosition: details.localPosition,
            ),
          );
          if (drag != null) {
            _delegatedDrag = drag;
            _delegatedDirection = dir;
            if (widget.haptics) HapticFeedback.selectionClick();
            drag.update(details);
            return true;
          }
        } else if (widget.onBoundarySwipe != null &&
            !_boundaryNotified &&
            _boundaryOverscroll.abs() >= _boundarySwipeThreshold) {
          _boundaryNotified = true;
          if (widget.haptics) HapticFeedback.selectionClick();
          widget.onBoundarySwipe!(dir);
          return true;
        }
      }
      return false;
    }

    if (notification is ScrollUpdateNotification) {
      if (_delegatedDrag != null && notification.dragDetails != null) {
        // User reversed from the outer handoff back into the inner pager.
        _endDelegatedDrag(DragEndDetails());
      }
      return false;
    }

    if (notification is ScrollEndNotification) {
      if (_delegatedDrag != null) {
        _endDelegatedDrag(notification.dragDetails ?? DragEndDetails());
      } else if (widget.onBoundarySwipe != null &&
          !_boundaryNotified &&
          _boundaryOverscroll.abs() >= 24.0) {
        final velocity = notification.dragDetails?.primaryVelocity ?? 0.0;
        final dir = _boundaryOverscroll > 0 ? 1 : -1;
        if ((dir > 0 && velocity <= -180) || (dir < 0 && velocity >= 180)) {
          _boundaryNotified = true;
          if (widget.haptics) HapticFeedback.selectionClick();
          widget.onBoundarySwipe!(dir);
        }
      }
      _boundaryOverscroll = 0.0;
      _boundaryNotified = false;
      if (_dragging) {
        setState(() => _dragging = false);
      }
      return false;
    }

    return false;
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

    final hasEdgeDelegate =
        _parentHost != null || widget.onBoundarySwipe != null;
    final physics = widget.enabled
        ? (widget.physics ??
              PageScrollPhysics(
                parent: hasEdgeDelegate
                    ? const ClampingScrollPhysics()
                    : const BouncingScrollPhysics(),
              ))
        : const NeverScrollableScrollPhysics();
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final inTransition = _dragging || _animatingTo != null;

    return _NouveauPagerHost(
      state: this,
      depth: (_parentHost?.depth ?? -1) + 1,
      child: NotificationListener<ScrollNotification>(
        onNotification: _handleScrollNotification,
        child: ScrollConfiguration(
          behavior: behavior.copyWith(dragDevices: devices, scrollbars: false),
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.count,
            physics: physics,
            onPageChanged: _handlePageChanged,
            itemBuilder: (context, index) {
              final active = index == _currentIndex;
              final visible = active || inTransition;
              return _SwipePageSlot(
                keepAlive: widget.keepAlive,
                active: active,
                visible: visible,
                inTransition: inTransition && !disableMotion,
                pageIndex: index,
                currentIndex: _currentIndex,
                pageController: _pageController,
                child: widget.itemBuilder(context, index),
              );
            },
          ),
        ),
      ),
    );
  }
}

final Listenable _idleListenable = ValueNotifier<int>(0);

class _SwipePageSlot extends StatefulWidget {
  const _SwipePageSlot({
    required this.keepAlive,
    required this.active,
    required this.visible,
    required this.inTransition,
    required this.pageIndex,
    required this.currentIndex,
    required this.pageController,
    required this.child,
  });

  final bool keepAlive;
  final bool active;
  final bool visible;
  final bool inTransition;
  final int pageIndex;
  final int currentIndex;
  final PageController pageController;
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
    final content = TickerMode(
      enabled: widget.visible,
      child: ExcludeFocus(excluding: !widget.active, child: widget.child),
    );

    // Keep identical tree depth across idle and transitioning frames so child
    // subtrees (including nested pagers and scroll positions) never unmount.
    // Flutter's RenderOpacity skips saveLayer when opacity == 1.0, and
    // Transform.scale(scale: 1.0) is an identity fast path.
    return AnimatedBuilder(
      animation: widget.inTransition ? widget.pageController : _idleListenable,
      child: content,
      builder: (context, child) {
        var opacity = 1.0;
        var scale = 1.0;
        if (widget.inTransition) {
          final ctrl = widget.pageController;
          final page = ctrl.hasClients && ctrl.position.hasContentDimensions
              ? (ctrl.page ?? widget.currentIndex.toDouble())
              : widget.currentIndex.toDouble();
          final distance = (widget.pageIndex - page).abs().clamp(0.0, 1.0);
          if (distance >= 0.002) {
            final eased = Curves.easeOut.transform(distance);
            opacity = (1.0 - 0.16 * eased).clamp(0.0, 1.0);
            scale = 1.0 - 0.018 * eased;
          }
        }
        return Opacity(
          opacity: opacity,
          child: Transform.scale(scale: scale, child: child),
        );
      },
    );
  }
}
