import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';
import 'resume_backdrop_card.dart';

/// A continue-watching image with source badges and a time summary.
///
/// The caller formats all labels and supplies actions. [onDelete] also handles
/// long press and dismissal on the backdrop. Use [gridDelegate] for a grid
/// that reserves space for the metadata and actions at the current text size.
class NouveauHistoryCard extends StatelessWidget {
  const NouveauHistoryCard({
    super.key,
    required this.title,
    required this.statusLabel,
    required this.modeLabel,
    required this.summary,
    required this.onResume,
    required this.onDelete,
    required this.deleteTooltip,
    this.backdropUrl = '',
    this.posterUrl = '',
    this.progressRatio = 0,
    this.modeIcon,
    this.secondary = false,
    this.sourceLabel = '',
    this.onOpenDetail,
    this.detailTooltip,
  }) : assert(onOpenDetail == null || detailTooltip != null);

  final String title;
  final String statusLabel;
  final String modeLabel;
  final String summary;
  final String deleteTooltip;
  final String backdropUrl;
  final String posterUrl;
  final double progressRatio;
  final IconData? modeIcon;
  final bool secondary;
  final String sourceLabel;
  final VoidCallback onResume;
  final VoidCallback onDelete;
  final VoidCallback? onOpenDetail;
  final String? detailTooltip;

  static const _target = 40.0;

  /// [width] includes the [horizontalInset] applied on *each* side of the grid.
  static SliverGridDelegateWithFixedCrossAxisCount gridDelegate(
    BuildContext context, {
    required double width,
    double horizontalInset = 0,
  }) {
    final columns = width < 560
        ? 1
        : width < 900
        ? 2
        : width < 1200
        ? 3
        : 4;
    const spacing = 16.0;
    final cardWidth =
        math.max(0.0, width - horizontalInset * 2 - (columns - 1) * spacing) /
        columns;
    final scale = MediaQuery.textScalerOf(context);
    final title = scale.scale(15) * 1.28 + 9;
    final label = scale.scale(11) * 1.5 + 2;
    final metadata = 6 + label + 4 + 4 + math.max(_target, label);
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: columns,
      crossAxisSpacing: spacing,
      mainAxisSpacing: 14,
      mainAxisExtent: cardWidth * 9 / 16 + title + metadata,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.nouveau.scheme;
    final textTheme = Theme.of(context).textTheme;
    Widget badge(
      String label, {
      required Color bg,
      required Color fg,
      IconData? icon,
    }) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: fg),
            const SizedBox(width: 3),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );

    Widget action(IconData icon, String tooltip, VoidCallback onPressed) =>
        SizedBox.square(
          dimension: _target,
          child: IconButton(
            tooltip: tooltip,
            onPressed: onPressed,
            icon: Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ResumeBackdropCard(
          title: title,
          backdropUrl: backdropUrl,
          posterUrl: posterUrl,
          statusLabel: statusLabel,
          progressRatio: progressRatio,
          width: double.infinity,
          onTap: onResume,
          onDismiss: onDelete,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Flexible(
              child: badge(
                modeLabel,
                icon: modeIcon,
                bg: secondary
                    ? scheme.secondaryContainer.withValues(alpha: .78)
                    : scheme.primaryContainer.withValues(alpha: .72),
                fg: secondary
                    ? scheme.onSecondaryContainer
                    : scheme.onPrimaryContainer,
              ),
            ),
            if (sourceLabel.isNotEmpty) ...[
              const SizedBox(width: 6),
              Flexible(
                child: badge(
                  sourceLabel,
                  bg: scheme.surfaceContainerHighest.withValues(alpha: .85),
                  fg: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(
              Icons.access_time_rounded,
              size: 13,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                summary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ),
            if (onOpenDetail case final open?)
              action(Icons.info_outline_rounded, detailTooltip!, open),
            action(Icons.delete_outline_rounded, deleteTooltip, onDelete),
          ],
        ),
      ],
    );
  }
}
