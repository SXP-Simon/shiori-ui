import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../theme/theme_barrel.dart';

/// Tab descriptor displayed inside [ShioriTabs] and [ShioriTabView].
@immutable
class ShioriTabItem {
  /// Creates a tab descriptor.
  const ShioriTabItem({required this.label, this.glyph, this.badgeText});

  /// Serif label displayed inside the tab button.
  final String label;

  /// Optional botanical glyph rendered before [label].
  final ShioriGlyph? glyph;

  /// Optional tiny badge label rendered after [label].
  final String? badgeText;
}

/// Horizontal tab strip featuring a straight `1px` baseline and a sleek
/// gliding `2px` luminous primary indicator bar.
class ShioriTabs extends StatefulWidget {
  /// Creates a horizontal gilded tab strip.
  const ShioriTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.scrollable = false,
  });

  /// Tabs rendered along the strip.
  final List<ShioriTabItem> tabs;

  /// Currently selected tab index.
  final int selectedIndex;

  /// Callback invoked when the user activates a tab.
  final ValueChanged<int> onChanged;

  /// Allows horizontal scrolling with natural tab widths when `true`.
  final bool scrollable;

  @override
  State<ShioriTabs> createState() => _ShioriTabsState();
}

class _ShioriTabsState extends State<ShioriTabs> {
  final GlobalKey _rowKey = GlobalKey();
  List<GlobalKey> _tabKeys = <GlobalKey>[];
  List<_TabSpan> _measuredSpans = <_TabSpan>[];
  double? _lastWidth;

  @override
  void initState() {
    super.initState();
    _syncKeys();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureTabs());
  }

  @override
  void didUpdateWidget(covariant ShioriTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabs.length != widget.tabs.length) {
      _syncKeys();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureTabs();
      if (widget.scrollable &&
          oldWidget.selectedIndex != widget.selectedIndex) {
        _ensureSelectedVisible();
      }
    });
  }

  void _syncKeys() {
    _tabKeys = List<GlobalKey>.generate(
      widget.tabs.length,
      (int index) => index < _tabKeys.length ? _tabKeys[index] : GlobalKey(),
    );
    _measuredSpans = List<_TabSpan>.empty();
  }

  void _measureTabs() {
    if (!mounted) return;
    final RenderBox? rowBox =
        _rowKey.currentContext?.findRenderObject() as RenderBox?;
    if (rowBox == null || !rowBox.hasSize) return;

    final List<_TabSpan> next = <_TabSpan>[];
    for (final GlobalKey key in _tabKeys) {
      final RenderBox? box =
          key.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) {
        return;
      }
      final Offset topLeft = box.localToGlobal(Offset.zero, ancestor: rowBox);
      next.add(_TabSpan(left: topLeft.dx, width: box.size.width));
    }

    if (!_spansEqual(_measuredSpans, next)) {
      setState(() {
        _measuredSpans = next;
      });
    }
  }

  bool _spansEqual(List<_TabSpan> a, List<_TabSpan> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if ((a[i].left - b[i].left).abs() > 0.5 ||
          (a[i].width - b[i].width).abs() > 0.5) {
        return false;
      }
    }
    return true;
  }

  void _ensureSelectedVisible() {
    if (widget.tabs.isEmpty) return;
    final int safeIndex = widget.selectedIndex.clamp(0, _tabKeys.length - 1);
    final BuildContext? tabContext = _tabKeys[safeIndex].currentContext;
    if (tabContext != null) {
      Scrollable.ensureVisible(
        tabContext,
        duration: ShioriMotion.resolveDuration(
          context,
          ShioriMotion.gentleDuration,
        ),
        curve: ShioriMotion.gentleCurve,
        alignment: 0.5,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tabs.isEmpty) {
      return const SizedBox.shrink();
    }

    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final int safeIndex = widget.selectedIndex.clamp(0, widget.tabs.length - 1);
    final Duration duration = ShioriMotion.resolveDuration(
      context,
      ShioriMotion.unfurlDuration,
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.hasBoundedWidth &&
            (_lastWidth == null ||
                (_lastWidth! - constraints.maxWidth).abs() > 0.5)) {
          _lastWidth = constraints.maxWidth;
          WidgetsBinding.instance.addPostFrameCallback((_) => _measureTabs());
        }
        final double fallbackWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth / widget.tabs.length
            : 120.0;
        final _TabSpan targetSpan = safeIndex < _measuredSpans.length
            ? _measuredSpans[safeIndex]
            : _TabSpan(left: fallbackWidth * safeIndex, width: fallbackWidth);

        final Widget row = KeyedSubtree(
          key: _rowKey,
          child: TweenAnimationBuilder<_TabSpan>(
            tween: _TabSpanTween(end: targetSpan),
            duration: duration,
            curve: ShioriMotion.unfurlCurve,
            builder:
                (BuildContext context, _TabSpan animatedSpan, Widget? child) {
                  return CustomPaint(
                    foregroundPainter: _ShioriTabIndicatorPainter(
                      span: animatedSpan,
                      baselineColor: colors.borderGold,
                      indicatorColor: colors.primary,
                      isDark: colors.isDark,
                    ),
                    child: child,
                  );
                },
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Row(
                mainAxisSize: widget.scrollable
                    ? MainAxisSize.min
                    : MainAxisSize.max,
                children: <Widget>[
                  for (int i = 0; i < widget.tabs.length; i++)
                    widget.scrollable
                        ? _ShioriTabButton(
                            key: _tabKeys[i],
                            item: widget.tabs[i],
                            selected: i == safeIndex,
                            onTap: () => widget.onChanged(i),
                          )
                        : Expanded(
                            child: _ShioriTabButton(
                              key: _tabKeys[i],
                              item: widget.tabs[i],
                              selected: i == safeIndex,
                              onTap: () => widget.onChanged(i),
                            ),
                          ),
                ],
              ),
            ),
          ),
        );

        if (widget.scrollable) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: row,
          );
        }
        return row;
      },
    );
  }
}

class _TabSpan {
  const _TabSpan({required this.left, required this.width});

  final double left;
  final double width;
}

class _TabSpanTween extends Tween<_TabSpan> {
  _TabSpanTween({required _TabSpan end}) : super(begin: end, end: end);

  @override
  _TabSpan lerp(double t) {
    final _TabSpan start = begin ?? end!;
    final _TabSpan finish = end ?? begin!;
    return _TabSpan(
      left: lerpDouble(start.left, finish.left, t) ?? finish.left,
      width: lerpDouble(start.width, finish.width, t) ?? finish.width,
    );
  }
}

class _ShioriTabButton extends StatefulWidget {
  const _ShioriTabButton({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ShioriTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_ShioriTabButton> createState() => _ShioriTabButtonState();
}

class _ShioriTabButtonState extends State<_ShioriTabButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final bool selected = widget.selected;
    final Color foreground = selected
        ? colors.ink
        : (_hovered ? colors.ink : colors.inkMuted);

    return Semantics(
      button: true,
      selected: selected,
      label: widget.item.label,
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (bool value) {
          if (_hovered != value) setState(() => _hovered = value);
        },
        onShowFocusHighlight: (bool value) {
          if (_focused != value) setState(() => _focused = value);
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: ShioriMotion.resolveDuration(
              context,
              const Duration(milliseconds: 220),
            ),
            decoration: BoxDecoration(
              borderRadius: ShioriRadius.pillBorder,
              color: _hovered && !selected
                  ? colors.primary.withValues(alpha: 0.06)
                  : const Color(0x00000000),
              border: _focused
                  ? Border.all(
                      color: colors.primary.withValues(alpha: 0.45),
                      width: 1.0,
                    )
                  : null,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: ShioriSpacing.md,
              vertical: 10.0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (widget.item.glyph != null) ...<Widget>[
                  ShioriGlyphIcon(
                    widget.item.glyph!,
                    size: 16.0,
                    color: selected ? colors.primary : foreground,
                    stamenColor: colors.gold,
                  ),
                  const SizedBox(width: 7.0),
                ],
                Flexible(
                  child: Text(
                    widget.item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.label.copyWith(
                      fontSize: 13.5,
                      height: 1.2,
                      letterSpacing: 0.9,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: foreground,
                    ),
                  ),
                ),
                if (widget.item.badgeText != null &&
                    widget.item.badgeText!.isNotEmpty) ...<Widget>[
                  const SizedBox(width: 6.0),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: ShioriRadius.pillBorder,
                      border: Border.all(
                        color: colors.primary.withValues(alpha: 0.22),
                        width: 0.8,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6.0,
                        vertical: 1.0,
                      ),
                      child: Text(
                        widget.item.badgeText!,
                        maxLines: 1,
                        style: theme.typography.label.copyWith(
                          fontSize: 10.0,
                          height: 1.15,
                          letterSpacing: 0.2,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShioriTabIndicatorPainter extends CustomPainter {
  const _ShioriTabIndicatorPainter({
    required this.span,
    required this.baselineColor,
    required this.indicatorColor,
    required this.isDark,
  });

  final _TabSpan span;
  final Color baselineColor;
  final Color indicatorColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final double baseY = size.height - 1.5;

    // Quiet straight 1px baseline extending beneath the full tab row.
    canvas.drawLine(
      Offset(0.0, baseY),
      Offset(size.width, baseY),
      Paint()
        ..color = baselineColor
        ..strokeWidth = 1.0,
    );

    if (span.width <= 4.0) return;

    final double inset = math.min(12.0, span.width * 0.14);
    final double xStart = span.left + inset;
    final double barWidth = math.max(0.0, span.width - inset * 2.0);
    if (barWidth <= 2.0) return;

    final RRect bar = RRect.fromRectAndRadius(
      Rect.fromLTWH(xStart, baseY - 1.0, barWidth, 2.0),
      const Radius.circular(1.0),
    );

    if (isDark) {
      canvas.drawRRect(
        bar.inflate(1.0),
        Paint()
          ..color = indicatorColor.withValues(alpha: 0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
      );
    }

    canvas.drawRRect(bar, Paint()..color = indicatorColor);
  }

  @override
  bool shouldRepaint(covariant _ShioriTabIndicatorPainter oldDelegate) {
    return oldDelegate.span.left != span.left ||
        oldDelegate.span.width != span.width ||
        oldDelegate.baselineColor != baselineColor ||
        oldDelegate.indicatorColor != indicatorColor ||
        oldDelegate.isDark != isDark;
  }
}

/// Composes [ShioriTabs] with a gentle `550ms` cross-fade and `8px` vertical
/// rise transition between tab panes.
class ShioriTabView extends StatelessWidget {
  /// Creates a tabbed view pair.
  const ShioriTabView({
    super.key,
    required this.tabs,
    required this.children,
    required this.selectedIndex,
    required this.onChanged,
    this.scrollableTabs = false,
    this.spacing = ShioriSpacing.md,
    this.duration = ShioriMotion.unfurlDuration,
  });

  /// Tab labels shown in the header strip.
  final List<ShioriTabItem> tabs;

  /// Content panes aligned by index with [tabs].
  final List<Widget> children;

  /// Currently displayed tab index.
  final int selectedIndex;

  /// Callback invoked when the user switches tabs.
  final ValueChanged<int> onChanged;

  /// Passes through to [ShioriTabs.scrollable].
  final bool scrollableTabs;

  /// Vertical gap between the tab strip and the active content pane.
  final double spacing;

  /// Cross-fade and vertical rise transition duration (defaults to `550ms`).
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final Duration resolvedDuration = ShioriMotion.resolveDuration(
      context,
      duration,
    );
    final int safeIndex = children.isEmpty
        ? 0
        : selectedIndex.clamp(0, children.length - 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ShioriTabs(
          tabs: tabs,
          selectedIndex: selectedIndex,
          onChanged: onChanged,
          scrollable: scrollableTabs,
        ),
        SizedBox(height: spacing),
        AnimatedSwitcher(
          duration: resolvedDuration,
          switchInCurve: ShioriMotion.unfurlCurve,
          switchOutCurve: ShioriMotion.bloomCurve,
          layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
            return Stack(
              alignment: AlignmentDirectional.topStart,
              children: <Widget>[...previousChildren, ?currentChild],
            );
          },
          transitionBuilder: (Widget child, Animation<double> animation) {
            if (resolvedDuration == Duration.zero) {
              return child;
            }
            return FadeTransition(
              opacity: animation,
              child: AnimatedBuilder(
                animation: animation,
                builder: (BuildContext context, Widget? inner) {
                  return Transform.translate(
                    offset: Offset(0.0, 8.0 * (1.0 - animation.value)),
                    child: inner,
                  );
                },
                child: child,
              ),
            );
          },
          child: children.isEmpty
              ? const SizedBox.shrink()
              : KeyedSubtree(
                  key: ValueKey<int>(safeIndex),
                  child: children[safeIndex],
                ),
        ),
      ],
    );
  }
}

/// Segment descriptor rendered inside [ShioriBreadcrumb].
@immutable
class ShioriBreadcrumbItem {
  /// Creates a breadcrumb trail item.
  const ShioriBreadcrumbItem({required this.label, this.glyph, this.onTap});

  /// Visible segment label.
  final String label;

  /// Optional small botanical icon preceding [label].
  final ShioriGlyph? glyph;

  /// Optional activation callback; `null` indicates the current resting leaf.
  final VoidCallback? onTap;
}

/// Navigational trail separated by curved [ShioriGlyphs.tendrilArrowRight]
/// glyphs with subtle straight hover underlines on clickable items.
class ShioriBreadcrumb extends StatelessWidget {
  /// Creates a breadcrumb trail.
  const ShioriBreadcrumb({super.key, required this.items});

  /// Ordered trail segments from root ancestor to current location.
  final List<ShioriBreadcrumbItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final ShioriColorScheme colors = ShioriTheme.of(context).colorScheme;
    final List<Widget> children = <Widget>[];
    for (int i = 0; i < items.length; i++) {
      if (i > 0) {
        children.add(
          ShioriGlyphIcon(
            ShioriGlyphs.tendrilArrowRight,
            size: 14.0,
            color: colors.inkSubtle.withValues(alpha: 0.65),
            stamenColor: colors.inkSubtle.withValues(alpha: 0.65),
          ),
        );
      }
      children.add(
        _ShioriBreadcrumbSegment(item: items[i], isLast: i == items.length - 1),
      );
    }

    return Semantics(
      label: 'Breadcrumb',
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6.0,
        runSpacing: 4.0,
        children: children,
      ),
    );
  }
}

class _ShioriBreadcrumbSegment extends StatefulWidget {
  const _ShioriBreadcrumbSegment({required this.item, required this.isLast});

  final ShioriBreadcrumbItem item;
  final bool isLast;

  @override
  State<_ShioriBreadcrumbSegment> createState() =>
      _ShioriBreadcrumbSegmentState();
}

class _ShioriBreadcrumbSegmentState extends State<_ShioriBreadcrumbSegment> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final VoidCallback? onTap = widget.item.onTap;
    final bool clickable = onTap != null;

    final Color textColor = widget.isLast || !clickable
        ? colors.ink
        : (_hovered ? colors.primary : colors.inkMuted);

    final Widget labelRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.item.glyph != null) ...<Widget>[
          ShioriGlyphIcon(
            widget.item.glyph!,
            size: 14.0,
            color: widget.isLast ? colors.primary : textColor,
            stamenColor: widget.isLast ? colors.primary : textColor,
          ),
          const SizedBox(width: 5.0),
        ],
        Text(
          widget.item.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.typography.bodySm.copyWith(
            fontSize: 13.5,
            height: 1.3,
            fontWeight: widget.isLast ? FontWeight.w700 : FontWeight.w500,
            color: textColor,
          ),
        ),
      ],
    );

    if (!clickable) {
      return Semantics(
        label: widget.item.label,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.0),
          child: labelRow,
        ),
      );
    }

    return Semantics(
      button: true,
      label: widget.item.label,
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (bool value) {
          if (_hovered != value) setState(() => _hovered = value);
        },
        onShowFocusHighlight: (bool value) {
          if (_focused != value) setState(() => _focused = value);
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: CustomPaint(
            foregroundPainter: (_hovered || _focused)
                ? _ShioriBreadcrumbUnderlinePainter(
                    color: colors.primary.withValues(alpha: 0.72),
                  )
                : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: labelRow,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShioriBreadcrumbUnderlinePainter extends CustomPainter {
  const _ShioriBreadcrumbUnderlinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final double y = size.height - 1.0;
    canvas.drawLine(
      Offset(0.0, y),
      Offset(size.width, y),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(
    covariant _ShioriBreadcrumbUnderlinePainter oldDelegate,
  ) {
    return oldDelegate.color != color;
  }
}
