import 'package:flutter/material.dart';

import '../primitives/nouveau_network_image.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_theme.dart';

/// Immutable node rendered inside [NouveauRelationTimeline].
@immutable
class NouveauRelationTimelineNode {
  const NouveauRelationTimelineNode({
    required this.label,
    required this.title,
    this.statusLabel = '',
    this.meta = '',
    this.posterUrl = '',
    this.isCurrent = false,
    this.hasProgress = false,
    this.onTap,
  });

  /// Short part/relation label (e.g. `第 1 部` or `续集`).
  final String label;

  /// Title of the season or related entry.
  final String title;

  /// Optional status label shown beside [label] (e.g. `想看` or `当前`).
  final String statusLabel;

  /// Concise metadata line (e.g. `2024 · TV · 25 话`).
  final String meta;

  /// Optional vertical cover URL; renders a calm placeholder when empty.
  final String posterUrl;

  /// Highlights the node rail and surrounds the entry in a tonal card.
  final bool isCurrent;

  /// Uses a filled accent dot when true, or a hollow ring when false.
  final bool hasProgress;

  final VoidCallback? onTap;
}

/// Vertical connected relation graph for multi-season anime franchises.
class NouveauRelationTimeline extends StatelessWidget {
  const NouveauRelationTimeline({super.key, required this.nodes, this.headers});

  final List<NouveauRelationTimelineNode> nodes;
  final Map<String, String>? headers;

  @override
  Widget build(BuildContext context) {
    if (nodes.isEmpty) return const SizedBox.shrink();
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final textTheme = Theme.of(context).textTheme;
    final currentIdx = nodes.indexWhere((n) => n.isCurrent);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < nodes.length; i++)
          _TimelineEntry(
            node: nodes[i],
            isFirst: i == 0,
            isLast: i == nodes.length - 1,
            topActive: currentIdx >= 0 && i <= currentIdx,
            bottomActive: currentIdx >= 0 && i < currentIdx,
            scheme: scheme,
            textTheme: textTheme,
            headers: headers,
          ),
      ],
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({
    required this.node,
    required this.isFirst,
    required this.isLast,
    required this.topActive,
    required this.bottomActive,
    required this.scheme,
    required this.textTheme,
    this.headers,
  });

  final NouveauRelationTimelineNode node;
  final bool isFirst;
  final bool isLast;
  final bool topActive;
  final bool bottomActive;
  final ColorScheme scheme;
  final TextTheme textTheme;
  final Map<String, String>? headers;

  @override
  Widget build(BuildContext context) {
    final activeColor = scheme.primary;
    final inactiveColor = scheme.outlineVariant.withValues(alpha: 0.7);
    final labelAccent = node.isCurrent ? activeColor : scheme.onSurfaceVariant;
    final cardColor = node.isCurrent
        ? scheme.surfaceContainerHigh
        : Colors.transparent;
    final borderColor = node.isCurrent
        ? scheme.primary.withValues(alpha: 0.28)
        : Colors.transparent;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: isFirst
                        ? const SizedBox.shrink()
                        : Container(
                            width: 2.5,
                            color: topActive ? activeColor : inactiveColor,
                          ),
                  ),
                ),
                SizedBox(
                  height: 22,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        left: 17,
                        right: 0,
                        child: Container(
                          height: 2,
                          color: node.isCurrent || node.hasProgress
                              ? activeColor
                              : inactiveColor,
                        ),
                      ),
                      if (node.isCurrent)
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: activeColor.withValues(alpha: 0.22),
                          ),
                          child: Center(
                            child: Container(
                              width: 11,
                              height: 11,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: activeColor,
                              ),
                            ),
                          ),
                        )
                      else if (node.hasProgress || topActive)
                        Container(
                          width: 11,
                          height: 11,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: activeColor,
                          ),
                        )
                      else
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: scheme.surface,
                            border: Border.all(
                              color: scheme.onSurfaceVariant.withValues(
                                alpha: 0.65,
                              ),
                              width: 2,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: isLast
                        ? const SizedBox.shrink()
                        : Container(
                            width: 2.5,
                            color: bottomActive ? activeColor : inactiveColor,
                          ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: PrismPress(
                selected: node.isCurrent,
                onTap: node.onTap,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 68,
                          height: 98,
                          color: scheme.surfaceContainerLow,
                          child: node.posterUrl.trim().isNotEmpty
                              ? NouveauNetworkImage(
                                  url: node.posterUrl,
                                  headers: headers,
                                  decodeToDisplaySize: true,
                                  fit: BoxFit.cover,
                                  placeholder: const Center(
                                    child: ShioriCrest(size: 28),
                                  ),
                                )
                              : const Center(child: ShioriCrest(size: 28)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  node.label,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: labelAccent,
                                    fontWeight: node.isCurrent
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                                if (node.statusLabel.trim().isNotEmpty)
                                  Text(
                                    node.isCurrent
                                        ? '· ${node.statusLabel}'
                                        : node.statusLabel,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: labelAccent,
                                      fontWeight: node.isCurrent
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              node.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                height: 1.22,
                              ),
                            ),
                            if (node.meta.trim().isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                node.meta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ],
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
    );
  }
}
