import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../primitives/nouveau_drag_scroll.dart';
import '../primitives/nouveau_pills.dart';
import '../primitives/prism_segmented_pill.dart';
import '../theme/nouveau_theme.dart';
import 'heading_metrics.dart';

/// Horizontal controls with mouse dragging and fades at scrollable edges.
class NouveauScrollStrip extends StatefulWidget {
  const NouveauScrollStrip({
    super.key,
    required this.children,
    this.padding = EdgeInsets.zero,
    this.spacing = 8,
  });
  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final double spacing;

  @override
  State<NouveauScrollStrip> createState() => _NouveauScrollStripState();
}

class _NouveauScrollStripState extends State<NouveauScrollStrip> {
  // Adding a mask must not reset the scroll offset or the state of its children.
  final _scrollKey = GlobalKey();
  bool _canScrollLeft = false;
  bool _canScrollRight = false;

  void _syncEdges(ScrollMetrics position) {
    final reversed = position.axisDirection == AxisDirection.left;
    final before = position.extentBefore > 2;
    final after = position.extentAfter > 2;
    final left = reversed ? after : before;
    final right = reversed ? before : after;
    if (left != _canScrollLeft || right != _canScrollRight) {
      setState(() {
        _canScrollLeft = left;
        _canScrollRight = right;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scroll = KeyedSubtree(
      key: _scrollKey,
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (event) {
          if (event.depth == 0) _syncEdges(event.metrics);
          return false;
        },
        child: NotificationListener<ScrollNotification>(
          onNotification: (event) {
            if (event.depth == 0) _syncEdges(event.metrics);
            return false;
          },
          child: NouveauDragScroll(
            child: SingleChildScrollView(
              primary: false,
              scrollDirection: Axis.horizontal,
              // Clamping physics never steals horizontal swipes when content
              // already fits without overflowing.
              physics: const ClampingScrollPhysics(),
              padding: widget.padding,
              child: Row(
                children: [
                  for (final (i, v) in widget.children.indexed) ...[
                    if (i > 0) SizedBox(width: widget.spacing),
                    v,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (!_canScrollLeft && !_canScrollRight) return scroll;
    return RepaintBoundary(
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) {
          final fade = bounds.width > 0
              ? (26.0 / bounds.width).clamp(0.0, 0.25)
              : 0.0;
          final stops = <double>[
            0,
            if (_canScrollLeft) fade,
            if (_canScrollRight) 1 - fade,
            1,
          ];
          final colors = <Color>[
            _canScrollLeft ? Colors.transparent : Colors.black,
            if (_canScrollLeft) Colors.black,
            if (_canScrollRight) Colors.black,
            _canScrollRight ? Colors.transparent : Colors.black,
          ];
          return LinearGradient(
            colors: colors,
            stops: stops,
          ).createShader(bounds);
        },
        child: scroll,
      ),
    );
  }
}

/// Pick the treatment independently of how tab selection is stored.
enum NouveauTabStyle { pills, segmented, underlined }

/// Scrollable tabs that reveal the selected item without moving a parent list.
///
/// [options] is displayed in iteration order. Its keys are stable identifiers,
/// so changing locale doesn't move the user's selection. Manual scrolling
/// doesn't change the selection or snap back to it.
///
/// Supply [progress] (for example from a `NouveauPagerController`) so underlined
/// indicators glide elastically between tabs and segmented/pill highlights
/// track horizontal swipes 1:1 with the user's finger.
class NouveauTabs<T> extends StatefulWidget {
  const NouveauTabs({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.progress,
    this.style = NouveauTabStyle.pills,
    this.padding = EdgeInsets.zero,
    this.compact = true,
  }) : _heading = false,
       adaptToWidth = false,
       shortLabels = null,
       trailing = const [];

  const NouveauTabs.segmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.progress,
    this.padding = EdgeInsets.zero,
    this.compact = true,
  }) : style = NouveauTabStyle.segmented,
       _heading = false,
       adaptToWidth = false,
       shortLabels = null,
       trailing = const [];

  const NouveauTabs.underlined({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.progress,
    this.padding = EdgeInsets.zero,
  }) : style = NouveauTabStyle.underlined,
       compact = true,
       _heading = false,
       adaptToWidth = false,
       shortLabels = null,
       trailing = const [];

  /// Headings with a short underline and optional shortcuts after the tabs.
  ///
  /// Pass [shortLabels] to use denser typography and shorter visible captions
  /// on small screens. The full [options] labels remain available to readers.
  const NouveauTabs.headings({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.progress,
    this.padding = EdgeInsets.zero,
    this.shortLabels,
    this.adaptToWidth = false,
    this.trailing = const [],
  }) : style = NouveauTabStyle.underlined,
       compact = shortLabels != null,
       _heading = true;

  final bool _heading;
  final Map<T, String>? shortLabels;

  /// On heading tabs, use [shortLabels] only when full captions would not
  /// fit this strip's actual allocation. Presence of trailing shortcuts
  /// reserves space for those actions by preferring the compact treatment.
  final bool adaptToWidth;
  final List<Widget> trailing;
  final NouveauTabStyle style;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelect;

  /// Optional continuous page progress in `[0, options.length - 1]`.
  final ValueListenable<double>? progress;
  final EdgeInsetsGeometry padding;
  final bool compact;
  @override
  State<NouveauTabs<T>> createState() => _NouveauTabsState<T>();
}

class _NouveauTabsState<T> extends State<NouveauTabs<T>>
    with SingleTickerProviderStateMixin {
  final _key = GlobalKey();
  final _underlineRowKey = GlobalKey();
  List<GlobalKey> _tabKeys = <GlobalKey>[];
  List<({double center, double width})?> _tabMetrics =
      <({double center, double width})?>[];
  late final AnimationController _glide;
  double _glideFrom = 0;
  double _glideTo = 0;
  bool _pendingReveal = false;
  bool _pendingMeasure = false;
  double? _fullHeadingWidth;

  int _selectedIndex() {
    var i = 0;
    for (final k in widget.options.keys) {
      if (k == widget.selected) return i;
      i++;
    }
    return 0;
  }

  void _syncTabKeys() {
    final len = widget.options.length;
    if (_tabKeys.length == len) return;
    _tabKeys = List<GlobalKey>.generate(len, (_) => GlobalKey());
    _tabMetrics = List<({double center, double width})?>.filled(len, null);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fullHeadingWidth = null;
    _scheduleMeasure();
  }

  @override
  void initState() {
    super.initState();
    _syncTabKeys();
    final initial = _selectedIndex().toDouble();
    _glideFrom = initial;
    _glideTo = initial;
    _glide = AnimationController(
      vsync: this,
      duration: NouveauMotion.quick,
      value: 1.0,
    );
    _reveal(false);
    _scheduleMeasure();
  }

  @override
  void dispose() {
    _glide.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(NouveauTabs<T> old) {
    super.didUpdateWidget(old);
    _syncTabKeys();
    if (_fullHeadingWidth != null && !mapEquals(old.options, widget.options)) {
      _fullHeadingWidth = null;
      _scheduleMeasure();
    }
    if (old.selected != widget.selected) {
      final target = _selectedIndex().toDouble();
      if (widget.progress == null) {
        if (MediaQuery.disableAnimationsOf(context)) {
          _glideFrom = target;
          _glideTo = target;
          _glide.value = 1.0;
        } else {
          _glideFrom = _currentGlideValue();
          _glideTo = target;
          _glide
            ..value = 0.0
            ..forward();
        }
      } else {
        _glideFrom = target;
        _glideTo = target;
        _glide.value = 1.0;
      }
      _reveal(true);
      _scheduleMeasure();
    } else if (old.options.length != widget.options.length ||
        old.style != widget.style) {
      final target = _selectedIndex().toDouble();
      _glideFrom = target;
      _glideTo = target;
      _glide.value = 1.0;
      _reveal(false);
      _scheduleMeasure();
    }
  }

  double _currentGlideValue() {
    final t = NouveauMotion.curve.transform(_glide.value);
    return lerpDouble(_glideFrom, _glideTo, t) ?? _glideTo;
  }

  void _scheduleMeasure() {
    if (widget.style != NouveauTabStyle.underlined || _pendingMeasure) return;
    _pendingMeasure = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pendingMeasure = false;
      if (!mounted) return;
      final rowBox =
          _underlineRowKey.currentContext?.findRenderObject() as RenderBox?;
      if (rowBox == null || !rowBox.attached) return;
      final next = List<({double center, double width})?>.filled(
        _tabKeys.length,
        null,
      );
      var changed = next.length != _tabMetrics.length;
      for (var i = 0; i < _tabKeys.length; i++) {
        final box =
            _tabKeys[i].currentContext?.findRenderObject() as RenderBox?;
        if (box != null && box.attached) {
          final dx = box.localToGlobal(Offset.zero, ancestor: rowBox).dx;
          final metric = (
            center: dx + box.size.width / 2,
            width: box.size.width,
          );
          next[i] = metric;
          final prev = i < _tabMetrics.length ? _tabMetrics[i] : null;
          if (prev == null ||
              (prev.center - metric.center).abs() > 0.5 ||
              (prev.width - metric.width).abs() > 0.5) {
            changed = true;
          }
        }
      }
      if (changed) {
        setState(() => _tabMetrics = next);
      }
    });
  }

  void _reveal(bool animate) {
    if (_pendingReveal) return;
    _pendingReveal = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pendingReveal = false;
      if (!mounted) return;
      final c = _key.currentContext;
      final render = c?.findRenderObject();
      final viewport = context.findRenderObject();
      if (c == null ||
          render is! RenderBox ||
          !render.attached ||
          viewport is! RenderBox ||
          !viewport.attached) {
        return;
      }
      final left = render.localToGlobal(Offset.zero, ancestor: viewport).dx;
      if (left >= 0 && left + render.size.width <= viewport.size.width) return;
      final position = Scrollable.maybeOf(c, axis: Axis.horizontal)?.position;
      if (position == null || !position.hasContentDimensions) return;
      position.ensureVisible(
        render,
        alignment: .5,
        duration: animate && !MediaQuery.disableAnimationsOf(c)
            ? NouveauMotion.quick
            : Duration.zero,
        curve: NouveauMotion.ease,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.adaptToWidth || widget.shortLabels == null) {
      return _strip(context, widget.compact);
    }
    final needed = widget.trailing.isEmpty
        ? (_fullHeadingWidth ??= _measureHeadings()) + widget.padding.horizontal
        : double.infinity;
    return LayoutBuilder(
      builder: (context, bounds) => _strip(context, bounds.maxWidth < needed),
    );
  }

  double _measureHeadings() {
    final metrics = HeadingMetrics(context);
    try {
      return metrics.tabs(widget.options);
    } finally {
      metrics.dispose();
    }
  }

  Widget _strip(BuildContext context, bool compact) {
    final entries = widget.options.entries.toList(growable: false);
    final strip = NotificationListener<ScrollMetricsNotification>(
      onNotification: (event) {
        if (event.depth == 0) {
          _reveal(false);
          _scheduleMeasure();
        }
        return false;
      },
      child: NouveauScrollStrip(
        padding: widget.padding,
        spacing: widget._heading || widget.style == NouveauTabStyle.pills
            ? HeadingMetrics.gap
            : 0,
        children: [
          if (widget.style == NouveauTabStyle.underlined)
            _buildUnderlinedGroup(context, entries, compact)
          else if (widget.style == NouveauTabStyle.pills)
            if (widget.progress != null)
              ValueListenableBuilder<double>(
                valueListenable: widget.progress!,
                builder: (context, value, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < entries.length; i++) ...[
                      if (i > 0) const SizedBox(width: HeadingMetrics.gap),
                      NouveauSelectablePill(
                        key: entries[i].key == widget.selected ? _key : null,
                        label: entries[i].value,
                        selected: entries[i].key == widget.selected,
                        selectionWeight: (1.0 - (i - value).abs()).clamp(
                          0.0,
                          1.0,
                        ),
                        onTap: () {
                          if (entries[i].key != widget.selected) {
                            widget.onSelect(entries[i].key);
                          }
                        },
                      ),
                    ],
                  ],
                ),
              )
            else
              for (final entry in entries)
                NouveauSelectablePill(
                  key: entry.key == widget.selected ? _key : null,
                  label: entry.value,
                  selected: entry.key == widget.selected,
                  onTap: () {
                    if (entry.key != widget.selected) {
                      widget.onSelect(entry.key);
                    }
                  },
                )
          else if (entries.isNotEmpty)
            PrismSegmentedPill<T>(
              options: [
                for (final option in entries)
                  PillOption<T>(
                    value: option.key,
                    label: option.value,
                    key: option.key == widget.selected ? _key : null,
                  ),
              ],
              selected: widget.selected,
              progress: widget.progress,
              onChanged: widget.onSelect,
              compact: widget.compact,
            ),
          if (widget.trailing.isNotEmpty) ...[
            if (entries.isNotEmpty)
              const SizedBox(height: 18, child: VerticalDivider()),
            ...widget.trailing,
          ],
        ],
      ),
    );
    if (widget._heading || widget.style != NouveauTabStyle.underlined) {
      return strip;
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.nouveau.hairline, width: .8),
        ),
      ),
      child: strip,
    );
  }

  Widget _buildUnderlinedGroup(
    BuildContext context,
    List<MapEntry<T, String>> entries,
    bool compact,
  ) {
    final heading = widget._heading;
    final palette = context.nouveau;
    final ink = heading ? palette.accentInk : palette.scheme.primary;
    final gap = heading ? HeadingMetrics.gap : 0.0;
    final Listenable animation = widget.progress ?? _glide;
    final barHeight = heading ? 3.0 : 2.5;
    final baseWidth = heading ? HeadingMetrics.underline : 22.0;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final raw = widget.progress?.value ?? _currentGlideValue();
        final maxIdx = (entries.length - 1).clamp(0, entries.length);
        final pos = raw.clamp(0.0, maxIdx.toDouble());
        final indicator = _computeIndicator(pos, baseWidth);

        return Stack(
          key: _underlineRowKey,
          clipBehavior: Clip.none,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < entries.length; i++) ...[
                  if (i > 0 && gap > 0) SizedBox(width: gap),
                  _underlineTab(
                    context,
                    entries[i],
                    i,
                    compact,
                    weight: (1.0 - (i - pos).abs()).clamp(0.0, 1.0),
                    hasGlidingIndicator: indicator != null,
                  ),
                ],
              ],
            ),
            if (indicator != null)
              Positioned(
                left: indicator.left,
                bottom: heading ? 5 : 0,
                width: indicator.width,
                height: barHeight,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [ink, context.nouveau.companionAccent],
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  ({double left, double width})? _computeIndicator(
    double pos,
    double baseWidth,
  ) {
    if (_tabMetrics.isEmpty) return null;
    final low = pos.floor().clamp(0, _tabMetrics.length - 1);
    final high = pos.ceil().clamp(0, _tabMetrics.length - 1);
    final mLow = _tabMetrics[low];
    final mHigh = _tabMetrics[high];
    if (mLow == null || mHigh == null) return null;
    final frac = (pos - low).clamp(0.0, 1.0);
    final center = lerpDouble(mLow.center, mHigh.center, frac) ?? mLow.center;
    // Elastic worm stretch peaks gracefully mid-swipe for organic fluidity.
    final stretch = 1.0 + 0.65 * math.sin(math.pi * frac);
    final spanLimit = math.max(
      baseWidth,
      math.min(mLow.width, mHigh.width) - 8,
    );
    final width = (baseWidth * stretch)
        .clamp(baseWidth, math.max(baseWidth * 1.65, spanLimit))
        .toDouble();
    return (left: center - width / 2, width: width);
  }

  Widget _underlineTab(
    BuildContext context,
    MapEntry<T, String> entry,
    int index,
    bool compact, {
    required double weight,
    required bool hasGlidingIndicator,
  }) {
    final scheme = context.nouveau.scheme;
    final active = entry.key == widget.selected;
    final heading = widget._heading;
    final ink = heading ? context.nouveau.accentInk : scheme.primary;
    final text = Theme.of(context).textTheme;
    final style = heading ? text.titleMedium : text.labelLarge;
    final inset = HeadingMetrics.inset(compact);
    final color = Color.lerp(scheme.onSurfaceVariant, ink, weight)!;

    return KeyedSubtree(
      key: _tabKeys[index],
      child: Semantics(
        key: active ? _key : null,
        selected: active,
        button: true,
        child: InkWell(
          borderRadius: heading
              ? BorderRadius.circular(14)
              : const BorderRadius.vertical(top: Radius.circular(10)),
          onTap: () {
            if (!active) widget.onSelect(entry.key);
          },
          child: Padding(
            padding: heading
                ? EdgeInsets.fromLTRB(inset, 10, inset, 5)
                : const EdgeInsets.fromLTRB(10, 6, 10, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  compact
                      ? (widget.shortLabels?[entry.key] ?? entry.value)
                      : entry.value,
                  semanticsLabel: heading ? entry.value : null,
                  maxLines: 1,
                  style: style?.copyWith(
                    fontSize: heading && compact
                        ? HeadingMetrics.compactSize
                        : null,
                    color: color,
                    fontWeight: weight > 0.5
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                SizedBox(height: heading ? 5 : 6),
                SizedBox(
                  height: heading ? 3 : 2.5,
                  width: heading ? HeadingMetrics.underline : 22,
                  child: hasGlidingIndicator
                      ? null
                      : Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: active ? ink : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: SizedBox(
                              height: heading ? 3 : 2.5,
                              width: heading
                                  ? HeadingMetrics.underline
                                  : active
                                  ? 22
                                  : 0,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact pill-shaped dropdown selector used to fold secondary dimensions
/// (like media type or sort order) into a single toolbar row on mobile.
class NouveauSelectPill<T> extends StatelessWidget {
  const NouveauSelectPill({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.highlighted = false,
    this.tooltip,
    this.icon,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelect;
  final bool highlighted;
  final String? tooltip;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final label = options[selected] ?? options.values.firstOrNull ?? '';
    final fg = highlighted ? scheme.onPrimaryContainer : scheme.onSurface;

    return PopupMenuButton<T>(
      enabled: options.isNotEmpty,
      tooltip: tooltip ?? label,
      initialValue: selected,
      position: PopupMenuPosition.under,
      onSelected: (value) {
        if (value != selected) onSelect(value);
      },
      itemBuilder: (context) => [
        for (final entry in options.entries)
          PopupMenuItem<T>(
            value: entry.key,
            height: 40,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    entry.value,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: entry.key == selected
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: entry.key == selected ? scheme.primary : null,
                    ),
                  ),
                ),
                if (entry.key == selected) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.check_rounded, size: 17, color: scheme.primary),
                ],
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 5, 6, 5),
        decoration: BoxDecoration(
          color: highlighted ? palette.accentFill : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: highlighted ? palette.accentStroke : palette.hairline,
            width: 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 1),
            Icon(Icons.arrow_drop_down_rounded, size: 17, color: fg),
          ],
        ),
      ),
    );
  }
}
