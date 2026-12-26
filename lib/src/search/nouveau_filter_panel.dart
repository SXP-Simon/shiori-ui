import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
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
    final size = MediaQuery.textScalerOf(context).scale(12.5);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: (20 + size * 3).clamp(56.0, 112.0),
            child: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
              height: (size * 1.35 + 16).clamp(38.0, double.infinity),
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
    this.resetLabel,
  });

  final bool isOpen;
  final List<NouveauFilterGroupData> groups;
  final double horizontalPadding;
  final VoidCallback? onReset;
  final String? resetLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final textTheme = Theme.of(context).textTheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    final panel = isOpen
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
                          selected: group.selectedValues.contains(option.value),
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
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: PrismPress(
                        onTap: onReset,
                        scaleDown: 0.94,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: palette.scheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: palette.hairline,
                              width: 0.9,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.restart_alt_rounded,
                                size: 14,
                                color: palette.accentInk,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  resetLabel ??
                                      context.nouveauText(
                                        '重置筛选',
                                        'Reset filters',
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: palette.accentInk,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          )
        : const SizedBox.shrink();
    if (disableMotion) return panel;
    return AnimatedSize(
      duration: const Duration(milliseconds: 360),
      curve: NouveauMotion.curve,
      alignment: Alignment.topCenter,
      child: panel,
    );
  }
}
