import 'package:flutter/material.dart';

import '../primitives/nouveau_drag_scroll.dart';
import '../primitives/nouveau_pills.dart';
import '../primitives/prism_segmented_pill.dart';
import '../theme/nouveau_theme.dart';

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
class NouveauTabs<T> extends StatefulWidget {
  const NouveauTabs({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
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
  final EdgeInsetsGeometry padding;
  final bool compact;
  @override
  State<NouveauTabs<T>> createState() => _NouveauTabsState<T>();
}

class _NouveauTabsState<T> extends State<NouveauTabs<T>> {
  final _key = GlobalKey();
  bool _pendingReveal = false;
  @override
  void initState() {
    super.initState();
    _reveal(false);
  }

  @override
  void didUpdateWidget(NouveauTabs<T> old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) {
      _reveal(true);
    } else if (old.options.length != widget.options.length ||
        old.style != widget.style) {
      _reveal(false);
    }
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
    return LayoutBuilder(
      builder: (context, bounds) =>
          _strip(context, _needsShortLabels(context, bounds.maxWidth)),
    );
  }

  bool _needsShortLabels(BuildContext context, double width) {
    if (!width.isFinite || widget.options.isEmpty) return false;
    if (widget.trailing.isNotEmpty) return true;
    // Measure in the selected weight so changing tabs cannot alter density.
    final style = Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    );
    try {
      var remaining =
          width - widget.padding.horizontal - 8 * (widget.options.length - 1);
      for (final label in widget.options.values) {
        painter.text = TextSpan(text: label, style: style);
        painter.layout();
        // Each full heading has two 5px insets and a 22px underline.
        remaining -=
            10 + painter.width.ceilToDouble().clamp(22.0, double.infinity);
        if (remaining < 0) return true;
      }
      return false;
    } finally {
      painter.dispose();
    }
  }

  Widget _strip(BuildContext context, bool compact) {
    final strip = NotificationListener<ScrollMetricsNotification>(
      onNotification: (event) {
        if (event.depth == 0) _reveal(false);
        return false;
      },
      child: NouveauScrollStrip(
        padding: widget.padding,
        spacing: widget._heading || widget.style == NouveauTabStyle.pills
            ? 8
            : 0,
        children: [
          if (widget.style == NouveauTabStyle.underlined)
            for (final entry in widget.options.entries)
              _underlineTab(context, entry, compact)
          else if (widget.style == NouveauTabStyle.pills)
            for (final entry in widget.options.entries)
              NouveauSelectablePill(
                key: entry.key == widget.selected ? _key : null,
                label: entry.value,
                selected: entry.key == widget.selected,
                onTap: () {
                  if (entry.key != widget.selected) widget.onSelect(entry.key);
                },
              )
          else if (widget.options.isNotEmpty)
            PrismSegmentedPill<T>(
              options: [
                for (final option in widget.options.entries)
                  PillOption<T>(
                    value: option.key,
                    label: option.value,
                    key: option.key == widget.selected ? _key : null,
                  ),
              ],
              selected: widget.selected,
              onChanged: widget.onSelect,
              compact: widget.compact,
            ),
          if (widget.trailing.isNotEmpty) ...[
            if (widget.options.isNotEmpty)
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

  Widget _underlineTab(
    BuildContext context,
    MapEntry<T, String> entry,
    bool compact,
  ) {
    final scheme = context.nouveau.scheme;
    final active = entry.key == widget.selected;
    final heading = widget._heading;
    final ink = heading ? context.nouveau.accentInk : scheme.primary;
    final text = Theme.of(context).textTheme;
    final style = heading ? text.titleMedium : text.labelLarge;
    final inset = compact ? 2.0 : 5.0;
    return Semantics(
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
                  fontSize: heading && compact ? 14 : null,
                  color: active ? ink : scheme.onSurfaceVariant,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              SizedBox(height: heading ? 5 : 6),
              AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                curve: NouveauMotion.ease,
                height: heading ? 3 : 2.5,
                width: heading
                    ? 22
                    : active
                    ? 20
                    : 0,
                decoration: BoxDecoration(
                  color: active ? ink : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ],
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
