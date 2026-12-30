import 'package:flutter/material.dart';

import '../primitives/nouveau_network_image.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_theme.dart';

/// Compact horizontal recommendation row pairing a rounded artwork thumbnail
/// on the left with title, release date/year, and collection/score stats.
class NouveauRecommendationRow extends StatelessWidget {
  const NouveauRecommendationRow({
    super.key,
    required this.title,
    this.imageUrl = '',
    this.dateLabel = '',
    this.statsLabel = '',
    this.badge,
    this.onTap,
    this.headers,
    this.thumbnailWidth = 124,
  });

  final String title;
  final String imageUrl;

  /// Release date or year caption (e.g. `2023 年 4 月`).
  final String dateLabel;

  /// Collection count and score summary (e.g. `2 万收藏 · 8.0 分`).
  final String statsLabel;

  /// Optional small trailing pill (for example `英配` or `TV`).
  final String? badge;
  final VoidCallback? onTap;
  final Map<String, String>? headers;
  final double thumbnailWidth;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final textTheme = Theme.of(context).textTheme;
    final thumbHeight = thumbnailWidth * 9 / 16;

    return Semantics(
      button: onTap != null,
      label: [
        title,
        if (dateLabel.isNotEmpty) dateLabel,
        if (statsLabel.isNotEmpty) statsLabel,
      ].join(', '),
      excludeSemantics: true,
      child: PrismPress(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: thumbnailWidth,
                  height: thumbHeight,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    border: Border.all(color: palette.hairline),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: NouveauNetworkImage(
                    url: imageUrl,
                    headers: headers,
                    decodeToDisplaySize: true,
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.35),
                    placeholder: const Center(child: ShioriCrest(size: 32)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                    if (dateLabel.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        dateLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                    if (statsLabel.trim().isNotEmpty ||
                        (badge?.trim().isNotEmpty ?? false)) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (statsLabel.trim().isNotEmpty)
                            Expanded(
                              child: Text(
                                statsLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          if (badge?.trim().isNotEmpty ?? false)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                badge!,
                                style: textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                  color: scheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
