import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';
import 'nouveau_progress.dart';
import 'prism_press.dart';

/// A full-width panel with an optional press target and highlighted border.
class NouveauContentPanel extends StatelessWidget {
  const NouveauContentPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.highlighted = false,
    this.onTap,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: highlighted
            ? Color.alphaBlend(
                palette.scheme.primary.withValues(alpha: .065),
                palette.scheme.surfaceContainerLow,
              )
            : palette.scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlighted
              ? palette.scheme.primary.withValues(alpha: .4)
              : palette.hairline,
        ),
      ),
      child: child,
    );
    return onTap == null
        ? card
        : PrismPress(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: card,
          );
  }
}

/// A favorite toggle with an optional count in [label].
///
/// The host controls selection and pending writes. Setting [busy] prevents
/// repeated presses until the current operation finishes.
class NouveauFavoriteButton extends StatelessWidget {
  const NouveauFavoriteButton({
    super.key,
    required this.label,
    required this.tooltip,
    required this.selected,
    required this.onPressed,
    this.busy = false,
    this.compact = false,
  });

  final String label;
  final String tooltip;
  final bool selected;
  final VoidCallback? onPressed;
  final bool busy;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = context.nouveau.scheme;
    final color = selected ? scheme.error : scheme.primary;
    final icon = busy
        ? NouveauSpinner(size: 17, color: color)
        : Icon(
            selected ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: compact ? 22 : 18,
            color: color,
          );
    if (compact) {
      return IconButton(
        tooltip: tooltip,
        isSelected: selected,
        onPressed: busy ? null : onPressed,
        icon: icon,
      );
    }
    return Tooltip(
      message: tooltip,
      child: PrismPress(
        onTap: busy ? null : onPressed,
        selected: selected,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? Color.alphaBlend(color.withValues(alpha: .12), scheme.surface)
                : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? color.withValues(alpha: .32)
                  : context.nouveau.goldStroke,
              width: .9,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected ? color : scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
