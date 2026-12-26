import 'package:flutter/material.dart';

import '../primitives/prism_press.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// Capsule-shaped floating search bar extracted from DiscoverScreen.
class NouveauSearchBar extends StatelessWidget {
  const NouveauSearchBar({
    super.key,
    required this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.hintText = '搜索片名或罗马音',
    this.clearTooltip = '清除',
    this.filterLabel = '筛选',
    this.showFilterButton = false,
    this.filtersHighlighted = false,
    this.activeFilterCount = 0,
    this.onToggleFilters,
    this.trailingAction,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final String hintText;
  final String clearTooltip;
  final String filterLabel;
  final bool showFilterButton;
  final bool filtersHighlighted;
  final int activeFilterCount;
  final VoidCallback? onToggleFilters;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    child: LayoutBuilder(
      builder: (context, bounds) =>
          _field(context, Focus.of(context).hasFocus, bounds.maxWidth),
    ),
  );

  Widget _field(BuildContext context, bool focused, double width) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final scaler = MediaQuery.textScalerOf(context);
    final compact = width < 300 || (width < 390 && scaler.scale(14) > 19);

    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : NouveauMotion.quick,
      height: (scaler.scale(15) * 1.4 + 22).clamp(54.0, double.infinity),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: focused ? scheme.primary : palette.hairline,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.shadowColor,
            blurRadius: 12,
            spreadRadius: -3,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 10),
          if (!compact) ...[
            Icon(
              Icons.search_rounded,
              size: 20,
              color: focused ? scheme.primary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontSize: 15),
              decoration: InputDecoration(
                isDense: true,
                hintText: hintText,
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  color: scheme.onSurfaceVariant,
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return Tooltip(
                message: clearTooltip,
                child: NouveauCapsuleIconButton(
                  icon: Icons.close_rounded,
                  color: scheme.onSurfaceVariant,
                  onTap: () {
                    controller.clear();
                    if (onClear != null) {
                      onClear!();
                    } else {
                      onChanged?.call('');
                    }
                  },
                ),
              );
            },
          ),
          if (showFilterButton && onToggleFilters != null)
            NouveauFilterCapsuleButton(
              label: filterLabel,
              iconOnly: compact && (activeFilterCount > 0 || focused),
              highlighted: filtersHighlighted,
              activeCount: activeFilterCount,
              onTap: onToggleFilters!,
            ),
          if (trailingAction != null) ...[
            const SizedBox(width: 4),
            trailingAction!,
          ],
        ],
      ),
    );
  }
}

/// Compact 34×34 capsule icon button extracted from DiscoverScreen.
class NouveauCapsuleIconButton extends StatelessWidget {
  const NouveauCapsuleIconButton({
    super.key,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PrismPress(
      onTap: onTap,
      scaleDown: 0.9,
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        width: 34,
        height: 34,
        child: Center(child: Icon(icon, size: 19, color: color)),
      ),
    );
  }
}

/// Filter toggle capsule button with optional active count badge extracted from DiscoverScreen.
class NouveauFilterCapsuleButton extends StatelessWidget {
  const NouveauFilterCapsuleButton({
    super.key,
    required this.highlighted,
    required this.activeCount,
    required this.onTap,
    this.label = '筛选',
    this.iconOnly = false,
  });

  final bool highlighted;
  final int activeCount;
  final VoidCallback onTap;
  final String label;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return PrismPress(
      onTap: onTap,
      selected: highlighted,
      scaleDown: 0.93,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: highlighted ? scheme.primary : scheme.surfaceContainer,
          border: Border.all(color: Colors.transparent, width: 0.9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.tune_rounded,
              semanticLabel: iconOnly ? label : null,
              size: 16,
              color: highlighted ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
            if (!iconOnly) ...[
              const SizedBox(width: 4),
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: highlighted
                      ? scheme.onPrimary
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
            if (activeCount > 0) ...[
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: scheme.onPrimary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$activeCount',
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 38×38 gold-tinted circular action button with optional spin animation
/// (extracted from DiscoverScreen's random roam dice button).
class NouveauGoldSpinActionButton extends StatelessWidget {
  const NouveauGoldSpinActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onTap,
    this.turns,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Animation<double>? turns;

  @override
  Widget build(BuildContext context) {
    final Widget iconWidget = Icon(
      icon,
      size: 20,
      color: context.nouveau.brassInk,
    );

    return Tooltip(
      message: tooltip,
      child: PrismPress(
        onTap: onTap,
        scaleDown: 0.9,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: NouveauColors.gold.withValues(alpha: 0.16),
          ),
          child: Center(
            child: turns != null
                ? RotationTransition(turns: turns!, child: iconWidget)
                : iconWidget,
          ),
        ),
      ),
    );
  }
}
