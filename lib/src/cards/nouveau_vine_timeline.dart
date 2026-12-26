import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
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
    this.currentSlotLabel,
    this.airedSlotLabel,
    this.headers,
    this.placeholder,
    this.loading = false,
  });

  const NouveauVineTimelineRow.loading({
    super.key,
    this.isFirst = false,
    this.isLast = false,
  }) : loading = true,
       timeLabel = '',
       title = '',
       posterUrl = '',
       onTap = _inactive,
       isAired = false,
       isCurrentSlot = false,
       currentSlotLabel = null,
       airedSlotLabel = null,
       episodeLabel = null,
       headers = null,
       placeholder = const NouveauStreamingShimmer();

  static void _inactive() {}
  final bool loading;

  final String timeLabel;
  final String title;
  final VoidCallback onTap;
  final String posterUrl;
  final String? episodeLabel;
  final bool isCurrentSlot;
  final bool isAired;
  final bool isFirst;
  final bool isLast;
  final String? currentSlotLabel;
  final String? airedSlotLabel;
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
              child: loading
                  ? const NouveauSkeletonLine(fraction: .86)
                  : FittedBox(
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
                              ? palette.accentInk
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
                        ? palette.accentInk
                        : isAired
                        ? palette.accentStroke
                        : scheme.surface,
                    border: Border.all(
                      color: isCurrentSlot
                          ? scheme.primaryContainer
                          : palette.accentStroke,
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
                onTap: loading ? null : onTap,
                scaleDown: 0.985,
                child: NouveauVineCard(
                  showVine: false,
                  color: isCurrentSlot
                      ? Color.alphaBlend(
                          palette.accentFill,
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
                          decodeToDisplaySize: true,
                          url: posterUrl,
                          headers: headers,
                          placeholder: placeholder,
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: loading
                            ? const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  NouveauSkeletonLine(
                                    fraction: .86,
                                    height: 14,
                                  ),
                                  SizedBox(height: 10),
                                  NouveauSkeletonLine(
                                    fraction: .46,
                                    height: 11,
                                  ),
                                ],
                              )
                            : Column(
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
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      if (episodeLabel?.trim().isNotEmpty ??
                                          false)
                                        Text(
                                          episodeLabel!.trim(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.labelMedium
                                              ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                        ),
                                      if (isCurrentSlot)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            PlayingWaveBars(
                                              color: palette.accentInk,
                                              size: 11,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                currentSlotLabel ??
                                                    context.nouveauText(
                                                      '即将播出',
                                                      'Up next',
                                                    ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: textTheme.labelMedium
                                                    ?.copyWith(
                                                      color: palette.accentInk,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        )
                                      else if (isAired)
                                        Text(
                                          airedSlotLabel ??
                                              context.nouveauText(
                                                '已播出',
                                                'Aired',
                                              ),
                                          style: textTheme.labelSmall?.copyWith(
                                            color: palette.accentInk,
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
