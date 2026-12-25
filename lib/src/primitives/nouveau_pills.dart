import 'package:flutter/material.dart';

import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';
import 'prism_press.dart';

/// Compact factual token pill extracted from HomeScreen rankings & hero slides.
class NouveauTokenPill extends StatelessWidget {
  const NouveauTokenPill({
    super.key,
    required this.label,
    this.leading,
  });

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
        border: Border.all(
          color: palette.goldStroke,
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 4),
          ],
          Text(
            label,
            maxLines: 1,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurface,
                  fontSize: 11,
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
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.goldStroke, width: 1),
      ),
      child: Text(
        label,
        maxLines: 1,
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
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    return PrismPress(
      onTap: onTap,
      scaleDown: 0.94,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.goldStroke, width: 0.9),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.primary,
                fontSize: 11.5,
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
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return PrismPress(
      onTap: onTap,
      scaleDown: 0.94,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: disableMotion
            ? Duration.zero
            : const Duration(milliseconds: 280),
        curve: NouveauMotion.curve,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? NouveauColors.gold.withValues(alpha: 0.65)
                : palette.goldStroke,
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
                color: selected ? scheme.onPrimary : NouveauColors.gold,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              maxLines: 1,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: selected ? scheme.onPrimary : scheme.onSurface,
                    fontSize: 11.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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
  });

  final String label;
  final bool isToday;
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

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: padding,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          final selected = index == selectedIndex;

          return PrismPress(
            onTap: () => onSelect(index),
            scaleDown: 0.94,
            borderRadius: BorderRadius.circular(999),
            child: AnimatedContainer(
              duration: disableMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 340),
              curve: NouveauMotion.curve,
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: selected ? scheme.primary : scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: selected
                      ? NouveauColors.gold.withValues(alpha: 0.65)
                      : palette.goldStroke,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.isToday) ...[
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? NouveauColors.softIvory
                            : NouveauColors.gold,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    item.label,
                    maxLines: 1,
                    style: textTheme.labelMedium?.copyWith(
                      color: selected ? scheme.onPrimary : scheme.onSurface,
                      fontWeight: selected || item.isToday
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
