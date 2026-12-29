import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../primitives/nouveau_button.dart';
import '../theme/nouveau_labels.dart';
import 'heading_metrics.dart';
import 'nouveau_actions.dart';
import 'nouveau_tabs.dart';

/// A wrapping row of text buttons backed by the same commands as [NouveauMenu].
///
/// Useful when there is room for direct actions, including empty states.
/// Disabled and destructive commands retain their treatment. A null [onSelect]
/// disables all commands.
class NouveauActionButtons<A extends Object> extends StatelessWidget {
  const NouveauActionButtons({
    super.key,
    required this.items,
    required this.onSelect,
    this.alignment = WrapAlignment.start,
  });

  final List<NouveauMenuItem<A>> items;
  final ValueChanged<A>? onSelect;
  final WrapAlignment alignment;

  static const _iconSize = 17.0;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: alignment,
    children: [
      for (final item in items)
        NouveauButton(
          variant: NouveauButtonVariant.text,
          destructive: item.destructive,
          icon: item.icon == null ? null : Icon(item.icon, size: _iconSize),
          label: Text(item.label),
          onPressed: item.enabled && onSelect != null
              ? () => onSelect!(item.value)
              : null,
        ),
    ],
  );
}

/// A controlled row of heading tabs, optional shortcuts and a trailing action.
///
/// [options] supplies full, accessible titles in display order. [shortLabels]
/// may replace visible captions when space is tight. Commands stay outside the
/// scrolling tab strip and move into [NouveauMenu] when direct buttons no
/// longer fit. If compact tabs still cannot fit, the full titles wrap as
/// individual buttons instead of being cut off.
///
/// [selected] belongs to the caller. [onSelect] only reports changes, while
/// [onAction] receives the chosen command's value. Pass immutable collections
/// and replace them when changing their contents. An empty [options] map
/// hides the bar. Use [NouveauActionButtons] for standalone commands.
class NouveauHeadingBar<T, A extends Object> extends StatefulWidget {
  const NouveauHeadingBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.shortLabels = const {},
    this.actions = const [],
    this.actionsTooltip,
    this.onAction,
    this.onViewAll,
    this.viewAllTooltip,
    this.trailingLabels = const {},
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelect;
  final Map<T, String> shortLabels;
  final List<NouveauMenuItem<A>> actions;

  /// Localized name of the collapsed menu, also announced to screen readers.
  final String? actionsTooltip;
  final ValueChanged<A>? onAction;

  /// Show a trailing chevron that opens the selected category.
  final ValueChanged<T>? onViewAll;
  final String? viewAllTooltip;

  /// Optional per-category captions replacing the chevron, for example a
  /// weekday and time zone. Space for the widest visible caption is reserved
  /// across selections, keeping the menu stationary.
  final Map<T, String> trailingLabels;

  @override
  State<NouveauHeadingBar<T, A>> createState() =>
      _NouveauHeadingBarState<T, A>();
}

typedef _Widths = ({double full, double compact, double actions, double end});

class _NouveauHeadingBarState<T, A extends Object>
    extends State<NouveauHeadingBar<T, A>> {
  _Widths? _widths;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _widths = null;
  }

  @override
  void didUpdateWidget(NouveauHeadingBar<T, A> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Callbacks, selection, and newly allocated but equivalent menu items
    // should not cause text shaping during unrelated parent rebuilds.
    if (!mapEquals(oldWidget.options, widget.options) ||
        !mapEquals(oldWidget.shortLabels, widget.shortLabels) ||
        !mapEquals(oldWidget.trailingLabels, widget.trailingLabels) ||
        (oldWidget.onViewAll == null) != (widget.onViewAll == null) ||
        !_sameCaptions(oldWidget.actions)) {
      _widths = null;
    }
  }

  bool _sameCaptions(List<NouveauMenuItem<A>> previous) {
    if (previous.length != widget.actions.length) return false;
    for (var i = 0; i < previous.length; i++) {
      final next = widget.actions[i];
      if (previous[i].label != next.label ||
          (previous[i].icon == null) != (next.icon == null)) {
        return false;
      }
    }
    return true;
  }

  _Widths _measure() {
    final metrics = HeadingMetrics(context);
    try {
      var end = widget.onViewAll == null ? 0.0 : kMinInteractiveDimension;
      for (final entry in widget.trailingLabels.entries) {
        if (widget.options.containsKey(entry.key)) {
          end = math.max(
            end,
            metrics.width(entry.value, metrics.text.labelSmall),
          );
        }
      }
      final style = TextButtonTheme.of(context).style;
      final label = style?.textStyle?.resolve({}) ?? metrics.text.labelLarge;
      final padding = style?.padding?.resolve({})?.horizontal ?? 32.0;
      final minimum = style?.minimumSize?.resolve({})?.width ?? 64.0;
      var actions = 0.0;
      for (final item in widget.actions) {
        final icon = item.icon == null
            ? 0.0
            : NouveauActionButtons._iconSize + 8;
        actions += math.max(
          minimum,
          padding + icon + metrics.width(item.label, label),
        );
      }
      return (
        full: metrics.tabs(widget.options),
        compact: metrics.tabs(widget.options, shortLabels: widget.shortLabels),
        actions: actions,
        end: end,
      );
    } finally {
      metrics.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.options.isEmpty) return const SizedBox.shrink();
    final widths = _widths ??= _measure();
    return LayoutBuilder(
      builder: (context, bounds) {
        // Keep the final heading clear of the first command's touch target.
        final gap = widget.actions.isEmpty ? 0.0 : HeadingMetrics.gap;
        final available = bounds.maxWidth - widths.end - gap;
        final minimum = math.min(widths.full, widths.compact);
        final inline = available >= minimum + widths.actions;
        final room =
            available - (inline ? widths.actions : kMinInteractiveDimension);
        final controls = [
          if (widget.actions.isNotEmpty)
            if (inline)
              NouveauActionButtons<A>(
                items: widget.actions,
                onSelect: widget.onAction,
              )
            else
              NouveauMenu<A>(
                tooltip:
                    widget.actionsTooltip ??
                    context.nouveauText('更多操作', 'More actions'),
                items: widget.actions,
                onSelect: widget.onAction,
              ),
          if (widths.end > 0)
            SizedBox(
              width: widths.end,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                heightFactor: 1,
                child: _trailing(context),
              ),
            ),
        ];
        if (room < minimum) {
          return Wrap(
            spacing: HeadingMetrics.gap,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final entry in widget.options.entries)
                _wrappedTab(entry.key, entry.value),
              ...controls,
            ],
          );
        }
        final tabs = NouveauTabs<T>.headings(
          options: widget.options,
          selected: widget.selected,
          onSelect: widget.onSelect,
          shortLabels: room < widths.full ? widget.shortLabels : null,
        );
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (bounds.hasBoundedWidth) Expanded(child: tabs) else tabs,
            if (gap > 0) SizedBox(width: gap),
            ...controls,
          ],
        );
      },
    );
  }

  Widget? _trailing(BuildContext context) {
    final caption = widget.trailingLabels[widget.selected];
    if (caption != null) {
      return Text(caption, style: Theme.of(context).textTheme.labelSmall);
    }
    if (widget.onViewAll == null) return null;
    return NouveauIconButton(
      tooltip: widget.viewAllTooltip ?? context.nouveauText('查看全部', 'View all'),
      icon: const Icon(Icons.chevron_right_rounded),
      onPressed: () => widget.onViewAll!(widget.selected),
    );
  }

  Widget _wrappedTab(T value, String label) {
    final selected = widget.selected == value;
    // Material buttons have their own semantic boundary. Keep the selection
    // and activation on the same node so focus announces both together.
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        child: NouveauButton(
          variant: selected
              ? NouveauButtonVariant.tonal
              : NouveauButtonVariant.text,
          label: Text(label),
          onPressed: () {
            if (!selected) widget.onSelect(value);
          },
        ),
      ),
    );
  }
}
