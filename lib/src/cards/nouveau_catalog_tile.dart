import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';

/// A text-first catalog result. Use [NouveauYearBadge] for an offline item
/// or pass a poster as [leading]. Set [surface] to false in a divided list.
class NouveauCatalogTile extends StatelessWidget {
  const NouveauCatalogTile({
    super.key,
    required this.title,
    required this.onTap,
    this.leading,
    this.subtitle = '',
    this.accent = '',
    this.details = '',
    this.trailing = const Icon(Icons.chevron_right_rounded, size: 19),
    this.surface = true,
    this.titleLines = 3,
  }) : assert(titleLines > 0);

  final String title;
  final String subtitle;

  /// Highlighted information, e.g. the scheduled airtime or a search match.
  final String accent;

  /// Additional muted text following [accent].
  final String details;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback onTap;
  final bool surface;
  final int titleLines;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    final palette = context.nouveau;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: type.titleMedium,
          maxLines: titleLines,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle.isNotEmpty)
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: type.bodySmall?.copyWith(
              color: palette.scheme.onSurfaceVariant,
            ),
          ),
        if (accent.isNotEmpty) ...[
          const SizedBox(height: 5),
          Text(
            accent,
            style: type.labelMedium?.copyWith(color: palette.accentInk),
          ),
        ],
        if (details.isNotEmpty)
          Text(
            details,
            style: type.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
    final tile = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: surface ? const EdgeInsets.all(12) : EdgeInsets.zero,
        child: LayoutBuilder(
          builder: (context, bounds) {
            if (leading == null && trailing == null) return content;
            if (bounds.maxWidth < 190 && leading != null) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [leading!, ?trailing],
                  ),
                  const SizedBox(height: 8),
                  content,
                ],
              );
            }
            return Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 12)],
                Expanded(child: content),
                ?trailing,
              ],
            );
          },
        ),
      ),
    );
    if (!surface) return tile;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: tile,
    );
  }
}

/// An arched date or year marker for results without artwork.
class NouveauYearBadge extends StatelessWidget {
  const NouveauYearBadge({
    super.key,
    required this.label,
    this.icon = Icons.local_florist_outlined,
  });

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = context.nouveau.scheme;
    return Container(
      width: 60,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: .62),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(32),
          bottom: Radius.circular(11),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: scheme.primary),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// An icon and a short line of metadata, e.g. a release date or a pinned reply.
/// Set [compact] for a single-line caption above a card.
class NouveauMetadataLine extends StatelessWidget {
  const NouveauMetadataLine({
    super.key,
    required this.icon,
    required this.label,
    this.highlighted = false,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final bool highlighted;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final text = Theme.of(context).textTheme;
    final color = highlighted
        ? palette.accentInk
        : palette.scheme.onSurfaceVariant;
    return Row(
      crossAxisAlignment: compact
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Icon(icon, size: compact ? 14 : 18, color: color),
        SizedBox(width: compact ? 5 : 8),
        Expanded(
          child: Text(
            label,
            maxLines: compact ? 1 : null,
            overflow: compact ? TextOverflow.ellipsis : null,
            style: (compact ? text.labelMedium : text.bodyMedium)?.copyWith(
              color: color,
              fontWeight: highlighted ? FontWeight.w700 : null,
            ),
          ),
        ),
      ],
    );
  }
}
