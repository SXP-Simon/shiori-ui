import 'package:flutter/material.dart';

import '../primitives/nouveau_progress.dart';
import '../theme/nouveau_theme.dart';

/// A tracked library entry. An optional [footer] makes space for playback
/// commands and moves the edit affordance beside the title.
///
/// The host supplies authorized [metadata], [excerpt] and [tags] only.
/// Omit [progress] if the position or total is unknown.
class NouveauCollectionCard extends StatelessWidget {
  const NouveauCollectionCard({
    super.key,
    required this.artwork,
    required this.title,
    required this.metadata,
    required this.onOpen,
    required this.onEdit,
    required this.editLabel,
    this.editIcon = Icons.edit_outlined,
    this.hint,
    this.excerpt,
    this.tags,
    this.progress,
    this.footer,
  }) : assert(progress == null || (progress >= 0 && progress <= 1));

  final Widget artwork;
  final String title;
  final String metadata;

  /// Optional disambiguation, e.g. a second title or season name.
  final String? hint;
  final String? excerpt;
  final String? tags;

  /// Fraction complete, from zero to one inclusive.
  final double? progress;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final String editLabel;
  final IconData editIcon;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final type = Theme.of(context).textTheme;
    final playable = footer != null;
    final edit = IconButton(
      visualDensity: playable ? VisualDensity.compact : null,
      tooltip: editLabel,
      onPressed: onEdit,
      icon: Icon(editIcon, size: 20, color: scheme.onSurfaceVariant),
    );
    final heading = Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: type.titleSmall,
    );
    final line = Text(
      metadata,
      style: type.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
    );
    Widget info({bool stacked = false}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (playable && !stacked)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: heading),
              edit,
            ],
          )
        else
          heading,
        const SizedBox(height: 4),
        if (hint == null || hint!.isEmpty)
          line
        else
          Wrap(
            spacing: 6,
            children: [
              line,
              Text(
                hint!,
                style: type.bodySmall?.copyWith(color: palette.accentInk),
              ),
            ],
          ),
        if (progress != null) ...[
          const SizedBox(height: 7),
          NouveauProgressBar(value: progress, height: playable ? 3 : null),
        ],
        if (excerpt?.isNotEmpty ?? false) ...[
          const SizedBox(height: 4),
          Text(
            excerpt!,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: type.bodySmall,
          ),
        ],
        if (tags?.isNotEmpty ?? false)
          Text(
            tags!,
            style: type.labelSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(playable ? 16 : 18),
        side: playable
            ? BorderSide(color: palette.hairline, width: .8)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            10,
            10,
            playable ? 10 : 2,
            10,
          ),
          child: LayoutBuilder(
            builder: (context, bounds) {
              if (bounds.maxWidth < 200) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [artwork, edit],
                    ),
                    const SizedBox(height: 8),
                    info(stacked: true),
                    if (playable) ...[const SizedBox(height: 8), footer!],
                  ],
                );
              }
              final fullWidthFooter =
                  playable &&
                  (bounds.maxWidth < 235 ||
                      MediaQuery.textScalerOf(context).scale(14) > 21);
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: playable
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      artwork,
                      const SizedBox(width: 12),
                      Expanded(
                        child: !playable || fullWidthFooter
                            ? info()
                            : ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 108,
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    info(),
                                    const SizedBox(height: 8),
                                    footer!,
                                  ],
                                ),
                              ),
                      ),
                      if (!playable) edit,
                    ],
                  ),
                  if (fullWidthFooter) ...[const SizedBox(height: 8), footer!],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
