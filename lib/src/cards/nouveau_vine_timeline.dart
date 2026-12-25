import 'package:flutter/material.dart';

import '../primitives/nouveau_network_image.dart';
import '../primitives/prism_kits.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// Botanical vine timeline entry row extracted from ScheduleScreen.
class NouveauVineTimelineRow extends StatelessWidget {
  const NouveauVineTimelineRow({
    super.key,
    required this.timeLabel,
    required this.title,
    required this.onTap,
    this.posterUrl = '',
    this.episodeLabel,
    this.isCurrentSlot = false,
    this.isAired = false,
    this.isFirst = false,
    this.isLast = false,
    this.currentSlotLabel = '即将播出',
    this.airedSlotLabel = '已播出',
    this.headers,
    this.placeholder,
  });

  final String timeLabel;
  final String title;
  final VoidCallback onTap;
  final String posterUrl;
  final String? episodeLabel;
  final bool isCurrentSlot;
  final bool isAired;
  final bool isFirst;
  final bool isLast;
  final String currentSlotLabel;
  final String airedSlotLabel;
  final Map<String, String>? headers;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final textTheme = Theme.of(context).textTheme;
    final stemColor = NouveauColors.gold.withValues(alpha: 0.48);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 52,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                timeLabel,
                maxLines: 1,
                style: textTheme.labelMedium?.copyWith(
                  fontFamily: kNouveauDisplayFont,
                  fontFamilyFallback: kNouveauCjkFallback,
                  fontSize: 13.5,
                  fontWeight:
                      isCurrentSlot ? FontWeight.w700 : FontWeight.w500,
                  color: isCurrentSlot
                      ? NouveauColors.gold
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: 1,
                    color: isFirst ? Colors.transparent : stemColor,
                  ),
                ),
                if (isCurrentSlot)
                  Container(
                    width: 15,
                    height: 15,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.blossomFill,
                      border: Border.all(
                        color: NouveauColors.gold,
                        width: 1.6,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: NouveauColors.gold.withValues(alpha: 0.55),
                          blurRadius: 10,
                          spreadRadius: 1.5,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: NouveauColors.gold,
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isAired
                          ? NouveauColors.gold.withValues(alpha: 0.65)
                          : scheme.surfaceContainerLow,
                      border: Border.all(
                        color: NouveauColors.gold.withValues(alpha: 0.72),
                        width: 1.2,
                      ),
                    ),
                  ),
                Expanded(
                  child: Container(
                    width: 1,
                    color: isLast ? Colors.transparent : stemColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: PrismPress(
                onTap: onTap,
                scaleDown: 0.985,
                child: NouveauVineCard(
                  showVine: isCurrentSlot,
                  radius: 22,
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 66,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: palette.goldStroke,
                            width: 0.8,
                          ),
                        ),
                        child: NouveauNetworkImage(
                          url: posterUrl,
                          headers: headers,
                          placeholder: placeholder,
                          borderRadius: BorderRadius.circular(13),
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
                              style: textTheme.titleMedium?.copyWith(
                                fontSize: 15.5,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (episodeLabel != null &&
                                    episodeLabel!.trim().isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.surfaceContainer,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: palette.goldStroke,
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      episodeLabel!.trim(),
                                      maxLines: 1,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: scheme.onSurface,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                if (isCurrentSlot)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: NouveauColors.gold.withValues(
                                        alpha: 0.18,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: NouveauColors.gold.withValues(
                                          alpha: 0.65,
                                        ),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const PlayingWaveBars(
                                          color: NouveauColors.gold,
                                          size: 9,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          currentSlotLabel,
                                          maxLines: 1,
                                          style: textTheme.labelSmall?.copyWith(
                                            color: NouveauColors.gold,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else if (isAired)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.primary.withValues(
                                        alpha: 0.11,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: scheme.primary.withValues(
                                          alpha: 0.28,
                                        ),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      airedSlotLabel,
                                      maxLines: 1,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: scheme.primary,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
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
