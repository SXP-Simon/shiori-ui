import 'package:flutter/material.dart';

import '../primitives/nouveau_drag_scroll.dart';
import '../primitives/nouveau_pills.dart';
import '../primitives/prism_kits.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_theme.dart';

/// Data model for a single selectable filter option inside [NouveauFilterGroupData].
@immutable
class NouveauFilterOption {
  const NouveauFilterOption({
    required this.value,
    required this.label,
    this.icon,
  });

  final String value;
  final String label;
  final IconData? icon;
}

/// Data model for one horizontal row in [NouveauFilterPanel].
@immutable
class NouveauFilterGroupData {
  const NouveauFilterGroupData({
    required this.label,
    required this.options,
    required this.selectedValues,
    required this.onToggle,
    this.optionIcon,
  });

  final String label;
  final List<NouveauFilterOption> options;
  final Set<String> selectedValues;
  final ValueChanged<String> onToggle;
  final IconData? optionIcon;
}

/// Labeled horizontal scrolling filter pill row extracted from DiscoverScreen.
class NouveauLabeledFilterRow extends StatelessWidget {
  const NouveauLabeledFilterRow({
    super.key,
    required this.label,
    required this.children,
  });

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final size = MediaQuery.textScalerOf(context).scale(12);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          SizedBox(
            width: (20 + size * 3).clamp(56.0, 112.0),
            child: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Text(
                label,
                maxLines: 1,
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          Expanded(
            child: SizedBox(
              height: (size * 1.25 + 16).clamp(32.0, double.infinity),
              child: NouveauDragScroll(
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(right: 14),
                  itemCount: children.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, index) => children[index],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Collapsible multi-row filter panel extracted from DiscoverScreen.
class NouveauFilterPanel extends StatelessWidget {
  const NouveauFilterPanel({
    super.key,
    required this.isOpen,
    required this.groups,
    this.horizontalPadding = 16,
    this.onReset,
    this.resetLabel = '重置筛选',
  });

  final bool isOpen;
  final List<NouveauFilterGroupData> groups;
  final double horizontalPadding;
  final VoidCallback? onReset;
  final String resetLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return AnimatedSize(
      duration: disableMotion
          ? Duration.zero
          : const Duration(milliseconds: 360),
      curve: NouveauMotion.curve,
      alignment: Alignment.topCenter,
      child: isOpen
          ? Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                0,
                horizontalPadding,
                10,
              ),
              child: PrismGroupedCard(
                radius: 24,
                children: [
                  for (final group in groups)
                    NouveauLabeledFilterRow(
                      label: group.label,
                      children: [
                        for (final option in group.options)
                          NouveauSelectablePill(
                            label: option.label,
                            icon: option.icon ?? group.optionIcon,
                            selected: group.selectedValues.contains(
                              option.value,
                            ),
                            onTap: () => group.onToggle(option.value),
                          ),
                      ],
                    ),
                  if (onReset != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          PrismPress(
                            onTap: onReset,
                            scaleDown: 0.94,
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainer,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: scheme.outlineVariant.withValues(
                                    alpha: 0.7,
                                  ),
                                  width: 0.9,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.restart_alt_rounded,
                                    size: 14,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    resetLabel,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: scheme.primary,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
