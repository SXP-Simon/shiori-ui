import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import '../primitives/prism_press.dart';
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
    this.hintText,
    this.clearTooltip,
    this.filterLabel,
    this.showFilterButton = false,
    this.filtersHighlighted = false,
    this.activeFilterCount = 0,
    this.onToggleFilters,
    this.leadingAction,
    this.trailingAction,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final String? hintText;
  final String? clearTooltip;
  final String? filterLabel;
  final bool showFilterButton;
  final bool filtersHighlighted;
  final int activeFilterCount;
  final VoidCallback? onToggleFilters;

  /// Optional compact alternative to typing, in place of the magnifier.
  /// On narrow screens a nonempty query needs that room for the clear button.
  final Widget? leadingAction;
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
    final radius = BorderRadius.circular(22);

    // Keep the input mounted and animate its focus ring independently of the
    // surface. The fill must follow the text when the app switches brightness.
    final field = AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : NouveauMotion.quick,
      height: (scaler.scale(15) * 1.4 + 22).clamp(54.0, double.infinity),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: focused
              ? palette.accentInk.withValues(alpha: 0.72)
              : palette.hairline,
          width: 1.2,
        ),
        boxShadow: [
          if (focused)
            BoxShadow(
              color: palette.accentFill,
              blurStyle: BlurStyle.outer,
              spreadRadius: 3,
            ),
        ],
      ),
      child: Row(
        children: [
          if (leadingAction != null)
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (_, value, action) =>
                  width < 350 && value.text.isNotEmpty
                  ? const SizedBox(width: 10)
                  : Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: action,
                    ),
              child: leadingAction,
            )
          else ...[
            const SizedBox(width: 10),
            if (!compact) ...[
              Icon(
                Icons.search_rounded,
                size: 20,
                color: focused ? palette.accentInk : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
            ],
          ],
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              cursorColor: palette.accentInk,
              textInputAction: TextInputAction.search,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontSize: 15),
              decoration: InputDecoration(
                isDense: true,
                hintText:
                    hintText ??
                    context.nouveauText('搜索片名或罗马音', 'Search titles or romaji'),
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
                message: clearTooltip ?? context.nouveauText('清除', 'Clear'),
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
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width * .4),
              child: NouveauFilterCapsuleButton(
                label: filterLabel ?? context.nouveauText('筛选', 'Filters'),
                iconOnly: compact,
                highlighted: filtersHighlighted,
                activeCount: activeFilterCount,
                onTap: onToggleFilters!,
              ),
            ),
          if (trailingAction != null) ...[
            const SizedBox(width: 4),
            trailingAction!,
          ],
        ],
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: palette.shadowColor,
            blurStyle: BlurStyle.outer,
            blurRadius: 12,
            spreadRadius: -3,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: field,
    );
  }
}

/// Compact capsule icon button extracted from DiscoverScreen.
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
        width: 40,
        height: 40,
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
    this.label,
    this.iconOnly = false,
  });

  final bool highlighted;
  final int activeCount;
  final VoidCallback onTap;
  final String? label;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final label = this.label ?? context.nouveauText('筛选', 'Filters');
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final textTheme = Theme.of(context).textTheme;
    final ink = highlighted ? palette.accentInk : scheme.onSurfaceVariant;
    final radius = BorderRadius.circular(999);

    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: PrismPress(
        onTap: onTap,
        selected: highlighted,
        scaleDown: 0.93,
        borderRadius: radius,
        child: AnimatedContainer(
          key: ValueKey(palette.brightness),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : NouveauMotion.quick,
          curve: NouveauMotion.curve,
          constraints: const BoxConstraints(minHeight: 40, minWidth: 40),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: radius,
            color: highlighted ? palette.accentFill : scheme.surfaceContainer,
            border: Border.all(
              color: highlighted ? palette.accentStroke : palette.hairline,
              width: 0.9,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.tune_rounded,
                semanticLabel: iconOnly ? label : null,
                size: 16,
                color: ink,
              ),
              if (!iconOnly) ...[
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                ),
              ],
              if (activeCount > 0) ...[
                const SizedBox(width: 5),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: highlighted
                          ? scheme.surfaceContainerLow
                          : palette.accentFill,
                      borderRadius: radius,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$activeCount',
                        style: textTheme.labelSmall?.copyWith(
                          color: palette.accentInk,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Gold-tinted circular action button with optional spin animation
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
    final ink = context.nouveau.brassInk;
    final Widget iconWidget = Icon(
      icon,
      size: 20,
      color: onTap == null ? ink.withValues(alpha: 0.5) : ink,
    );

    return Tooltip(
      message: tooltip,
      child: PrismPress(
        onTap: onTap,
        scaleDown: 0.9,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ink.withValues(alpha: 0.09),
            border: Border.all(color: ink.withValues(alpha: 0.18), width: 0.9),
          ),
          child: Center(
            child: turns != null && !MediaQuery.disableAnimationsOf(context)
                ? RotationTransition(turns: turns!, child: iconWidget)
                : iconWidget,
          ),
        ),
      ),
    );
  }
}
