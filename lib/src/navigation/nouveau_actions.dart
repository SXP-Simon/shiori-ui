import 'package:flutter/material.dart';

import '../theme/nouveau_metrics.dart';
import '../theme/nouveau_theme.dart';

/// A single-line route header with Shiori typography and status-bar contrast.
/// Set [solid] when content can scroll behind the toolbar.
class NouveauAppBar extends StatelessWidget implements PreferredSizeWidget {
  const NouveauAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions,
    this.solid = false,
    this.titleSpacing,
    this.automaticallyImplyLeading = true,
  });

  final Widget title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool solid, automaticallyImplyLeading;
  final double? titleSpacing;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    return AppBar(
      leading: leading,
      actions: actions,
      titleSpacing: titleSpacing,
      automaticallyImplyLeading: automaticallyImplyLeading,
      backgroundColor: solid ? palette.scheme.surface : Colors.transparent,
      systemOverlayStyle: nouveauSystemBars(palette.brightness),
      elevation: 0,
      scrolledUnderElevation: 0,
      title: DefaultTextStyle.merge(
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        child: title,
      ),
    );
  }
}

/// A bounded, theme-aware count. Zero and negative counts hide the badge.
/// The full count can be spoken even when the visible label is abbreviated.
class NouveauBadge extends StatelessWidget {
  const NouveauBadge({
    super.key,
    required this.count,
    required this.child,
    this.maximum = 999,
    this.semanticLabel,
  }) : assert(maximum > 0);

  final int count, maximum;
  final Widget child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.nouveau.scheme;
    return Badge(
      label: Text(
        count > maximum ? '$maximum+' : '$count',
        semanticsLabel: semanticLabel ?? '$count',
      ),
      backgroundColor: scheme.error,
      textColor: scheme.onError,
      isLabelVisible: count > 0,
      child: child,
    );
  }
}

/// A bounded explanation for a compact action, with localized text supplied
/// by the caller. Blank tooltips add no gesture recognizers or overlay.
class NouveauTooltip extends StatelessWidget {
  const NouveauTooltip({
    super.key,
    required this.message,
    required this.child,
    this.excludeFromSemantics = false,
  });

  final String message;
  final Widget child;
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) {
    if (message.trim().isEmpty) return child;
    final theme = Theme.of(context);
    final palette = context.nouveau;
    final width = (MediaQuery.sizeOf(context).width - 32).clamp(0.0, 360.0);
    return Tooltip(
      message: message,
      excludeFromSemantics: excludeFromSemantics,
      constraints: BoxConstraints(maxWidth: width, minHeight: 30),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      textStyle: theme.textTheme.labelMedium?.copyWith(
        color: palette.scheme.onSurface,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.nouveauMetrics.fieldRadius),
        border: Border.all(color: palette.hairline),
        color: Color.alphaBlend(
          palette.scheme.surfaceContainerHigh,
          palette.scheme.surface,
        ),
      ),
      child: child,
    );
  }
}

@immutable
class NouveauMenuItem<T extends Object> {
  const NouveauMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
    this.destructive = false,
  });
  final T value;
  final String label;
  final IconData? icon;
  final bool enabled, destructive;
}

/// Contextual menu for commands. Disabled and deleted entries are re-checked
/// before delivering a selection. Host authorization remains the caller's job.
class NouveauMenu<T extends Object> extends StatelessWidget {
  const NouveauMenu({
    super.key,
    required this.tooltip,
    required this.items,
    required this.onSelect,
    this.icon = const Icon(Icons.more_horiz_rounded),
  });

  final String tooltip;
  final List<NouveauMenuItem<T>> items;
  final ValueChanged<T>? onSelect;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    return PopupMenuButton<T>(
      tooltip: tooltip,
      icon: icon,
      enabled: onSelect != null && items.any((option) => option.enabled),
      popUpAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.nouveauMetrics.fieldRadius),
        side: BorderSide(color: palette.hairline),
      ),
      onSelected: (selection) {
        if (items.any((entry) => entry.value == selection && entry.enabled)) {
          onSelect?.call(selection);
        }
      },
      itemBuilder: (context) => [
        for (final entry in items)
          PopupMenuItem<T>(
            value: entry.value,
            enabled: entry.enabled,
            child: IconTheme.merge(
              data: IconThemeData(
                size: 20,
                color: entry.destructive && entry.enabled
                    ? palette.scheme.error
                    : null,
              ),
              child: Row(
                children: [
                  if (entry.icon != null) ...[
                    Icon(entry.icon),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Text(
                      entry.label,
                      style: entry.destructive && entry.enabled
                          ? TextStyle(color: palette.scheme.error)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
