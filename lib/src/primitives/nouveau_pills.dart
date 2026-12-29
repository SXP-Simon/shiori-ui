import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';
import 'nouveau_drag_scroll.dart';
import 'prism_press.dart';

/// Compact factual token pill extracted from HomeScreen rankings & hero slides.
class NouveauTokenPill extends StatelessWidget {
  const NouveauTokenPill({super.key, required this.label, this.leading});

  final String label;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.hairline, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 4)],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onSurface,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtle metadata chip extracted from AnimeDetailScreen header.
class NouveauFactPill extends StatelessWidget {
  const NouveauFactPill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: scheme.onSurfaceVariant,
          height: 1.1,
        ),
      ),
    );
  }
}

/// Section header link pill extracted from HomeScreen (e.g. '全部 →').
class NouveauSectionLinkPill extends StatelessWidget {
  const NouveauSectionLinkPill({
    super.key,
    required this.label,
    required this.onTap,
    this.maxLines = 1,
  });

  final String label;
  final VoidCallback onTap;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    return PrismPress(
      onTap: onTap,
      scaleDown: 0.94,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: palette.accentFill,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.accentStroke, width: 0.9),
        ),
        child: Text(
          label,
          maxLines: maxLines,
          overflow: maxLines == null
              ? TextOverflow.clip
              : TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: palette.accentInk,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Selectable filter/tag capsule pill extracted from DiscoverScreen.
class NouveauSelectablePill extends StatelessWidget {
  const NouveauSelectablePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.enabled = true,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Disables activation and focus without hiding the selected value.
  final bool enabled;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    final disabledColor = enabled ? null : Theme.of(context).disabledColor;
    return PrismPress(
      onTap: enabled ? onTap : null,
      selected: selected,
      scaleDown: 0.94,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        key: ValueKey(palette.brightness),
        duration: disableMotion
            ? Duration.zero
            : const Duration(milliseconds: 280),
        curve: NouveauMotion.curve,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? palette.accentFill : scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? palette.accentStroke : palette.hairline,
            width: 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13,
                color:
                    disabledColor ??
                    (selected ? palette.accentInk : scheme.onSurfaceVariant),
              ),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color:
                      disabledColor ??
                      (selected ? palette.accentInk : scheme.onSurface),
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Data model for a day item inside [NouveauDayPillStrip].
@immutable
class NouveauDayPillItem {
  const NouveauDayPillItem({
    required this.label,
    this.isToday = false,
    this.dateLabel,
    this.semanticLabel,
  });

  final String label;
  final bool isToday;
  final String? dateLabel;
  final String? semanticLabel;
}

/// Horizontal scrolling day selector strip extracted from ScheduleScreen.
class NouveauDayPillStrip extends StatelessWidget {
  const NouveauDayPillStrip({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    this.height = 42,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final List<NouveauDayPillItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final double height;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final textTheme = Theme.of(context).textTheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    if (items.isEmpty) return const SizedBox.shrink();
    final withDates = items.any((item) => item.dateLabel != null);
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final rowHeight = withDates ? height.clamp(64.0, double.infinity) : height;

    Widget day(int index) {
      final item = items[index];
      final selected = index == selectedIndex;
      final ink = selected || item.isToday
          ? palette.accentInk
          : scheme.onSurfaceVariant;
      final radius = BorderRadius.circular(withDates ? 15 : 999);
      final label = Text(
        item.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.labelMedium?.copyWith(
          fontSize: withDates ? 12 : 13,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: ink,
        ),
      );
      return Semantics(
        label: item.semanticLabel,
        child: PrismPress(
          selected: selected,
          onTap: () => onSelect(index),
          scaleDown: .94,
          borderRadius: radius,
          child: AnimatedContainer(
            key: ValueKey(palette.brightness),
            duration: disableMotion ? Duration.zero : NouveauMotion.quick,
            curve: NouveauMotion.curve,
            padding: EdgeInsets.symmetric(horizontal: withDates ? 2 : 15),
            decoration: BoxDecoration(
              color: selected ? palette.accentFill : scheme.surfaceContainerLow,
              borderRadius: radius,
              border: Border.all(
                color: selected || item.isToday
                    ? palette.accentStroke
                    : palette.hairline,
              ),
            ),
            child: Center(
              child: withDates
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        label,
                        const SizedBox(height: 4),
                        Text(
                          item.dateLabel ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            fontSize: 19,
                            height: 1.15,
                            color: selected || item.isToday
                                ? ink
                                : scheme.onSurface,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (item.isToday) ...[
                          DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ink,
                            ),
                            child: const SizedBox.square(dimension: 5),
                          ),
                          const SizedBox(width: 6),
                        ],
                        label,
                      ],
                    ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: rowHeight * scale.clamp(1.0, double.infinity),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final available = constraints.maxWidth - padding.horizontal;
          final gap = available < 375 ? 4.0 : 8.0;
          final dayWidth =
              (available - gap * (items.length - 1)) / items.length;
          if (withDates && dayWidth >= 34 * scale) {
            return Padding(
              padding: padding,
              child: Row(
                spacing: gap,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: List.generate(
                  items.length,
                  (i) => Expanded(child: day(i)),
                ),
              ),
            );
          }
          return NouveauDragScroll(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: padding,
              itemCount: items.length,
              separatorBuilder: (_, _) => SizedBox(width: gap),
              itemBuilder: (context, i) => withDates
                  ? SizedBox(width: 50 * scale, child: day(i))
                  : day(i),
            ),
          );
        },
      ),
    );
  }
}
