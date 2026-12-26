import 'package:flutter/material.dart';

import '../primitives/nouveau_network_image.dart';
import '../primitives/prism_kits.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_ornaments.dart';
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
    final stemColor = scheme.primary.withValues(alpha: .21);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: MediaQuery.textScalerOf(context).scale(46).clamp(46.0, 82.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  timeLabel,
                  maxLines: 1,
                  style: textTheme.labelMedium?.copyWith(
                    fontFamily: kNouveauDisplayFont,
                    fontFamilyFallback: kNouveauCjkFallback,
                    fontSize: 14.5,
                    fontWeight: isCurrentSlot
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: isCurrentSlot
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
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
                Container(
                  width: isCurrentSlot ? 14 : 8,
                  height: isCurrentSlot ? 14 : 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCurrentSlot
                        ? scheme.primary
                        : isAired
                        ? scheme.primary.withValues(alpha: .42)
                        : scheme.surface,
                    border: Border.all(
                      color: isCurrentSlot
                          ? scheme.primaryContainer
                          : scheme.primary.withValues(alpha: .42),
                      width: isCurrentSlot ? 3 : 1,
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
          const SizedBox(width: 6),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: PrismPress(
                onTap: onTap,
                scaleDown: 0.985,
                child: NouveauVineCard(
                  showVine: false,
                  color: isCurrentSlot
                      ? Color.alphaBlend(
                          scheme.primary.withValues(alpha: .08),
                          scheme.surfaceContainerLow,
                        )
                      : null,
                  radius: 18,
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 66,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: palette.hairline,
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
                              spacing: 10,
                              runSpacing: 5,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (episodeLabel?.trim().isNotEmpty ?? false)
                                  Text(
                                    episodeLabel!.trim(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                if (isCurrentSlot)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      PlayingWaveBars(
                                        color: scheme.primary,
                                        size: 11,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          currentSlotLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.labelMedium
                                              ?.copyWith(
                                                color: scheme.primary,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                    ],
                                  )
                                else if (isAired)
                                  Text(
                                    airedSlotLabel,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: scheme.primary,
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
