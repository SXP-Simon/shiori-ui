import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../overlays/nouveau_sheets.dart';
import '../primitives/nouveau_drag_scroll.dart';
import '../primitives/nouveau_network_image.dart';
import '../primitives/prism_kits.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_labels.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_episode_pill_grid.dart';

/// Compact 16:9 episode card displaying an optional thumbnail (with a calm
/// botanical fallback when unavailable and a flowing shimmer while loading),
/// episode number + title, watched pill, optional `DUB` badge, and active
/// playing highlight.
class NouveauEpisodeCard extends StatelessWidget {
  const NouveauEpisodeCard({
    super.key,
    required this.item,
    this.isCurrent = false,
    this.isWatched = false,
    this.isLoadingThumbnail = false,
    this.watchedLabel,
    this.dubLabel,
    this.onTap,
    this.headers,
  });

  final NouveauEpisodeItem item;
  final bool isCurrent;
  final bool isWatched;

  /// When `true` and [NouveauEpisodeItem.thumbnailUrl] is empty, renders a
  /// flowing [NouveauStreamingShimmer] surface while episode still metadata is
  /// being resolved.
  final bool isLoadingThumbnail;

  final String? watchedLabel;
  final String? dubLabel;
  final VoidCallback? onTap;
  final Map<String, String>? headers;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final textTheme = Theme.of(context).textTheme;
    final hasThumb = item.thumbnailUrl.trim().isNotEmpty;
    final title = item.title.trim();
    final labelText = title.isNotEmpty
        ? '${item.paddedLabel}  $title'
        : item.paddedLabel;
    final resolvedWatched =
        watchedLabel ?? context.nouveauText('已看完', 'Watched');

    final radius = BorderRadius.circular(14);
    final innerRadius = BorderRadius.circular(isCurrent ? 12 : 13);

    Widget fallbackSurface() => DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            isCurrent
                ? scheme.primaryContainer.withValues(alpha: 0.72)
                : scheme.surfaceContainerLow,
            isCurrent
                ? scheme.primaryContainer.withValues(alpha: 0.36)
                : scheme.surfaceContainerHigh,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          PositionedDirectional(
            end: 6,
            top: 6,
            child: Opacity(
              opacity: isCurrent ? 0.18 : 0.10,
              child: const ShioriCrest(size: 36, useMascot: false),
            ),
          ),
          if (item.subtitle.trim().isNotEmpty)
            PositionedDirectional(
              start: 10,
              end: 10,
              bottom: 28,
              child: Text(
                item.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontSize: 10.5,
                ),
              ),
            ),
        ],
      ),
    );

    return Semantics(
      button: onTap != null,
      selected: isCurrent,
      label: [
        labelText,
        if (isWatched) resolvedWatched,
        if (item.hasDub) dubLabel ?? 'DUB',
      ].join(', '),
      child: PrismPress(
        selected: isCurrent,
        scaleDown: 0.97,
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: isCurrent ? palette.accentStroke : palette.hairline,
              width: isCurrent ? 2 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: innerRadius,
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: hasThumb
                  ? NouveauNetworkImage(
                      url: item.thumbnailUrl,
                      headers: headers,
                      decodeToDisplaySize: true,
                      fit: BoxFit.cover,
                      placeholder: fallbackSurface(),
                      frameBuilder: (context, image, decoded) => _buildOverlay(
                        context: context,
                        background: image,
                        hasPhoto: decoded,
                        labelText: labelText,
                        resolvedWatched: resolvedWatched,
                        palette: palette,
                        scheme: scheme,
                        textTheme: textTheme,
                      ),
                    )
                  : _buildOverlay(
                      context: context,
                      background: isLoadingThumbnail
                          ? const NouveauStreamingShimmer()
                          : fallbackSurface(),
                      hasPhoto: false,
                      labelText: labelText,
                      resolvedWatched: resolvedWatched,
                      palette: palette,
                      scheme: scheme,
                      textTheme: textTheme,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverlay({
    required BuildContext context,
    required Widget background,
    required bool hasPhoto,
    required String labelText,
    required String resolvedWatched,
    required NouveauPalette palette,
    required ColorScheme scheme,
    required TextTheme textTheme,
  }) {
    final labelInk = hasPhoto ? NouveauColors.softIvory : scheme.onSurface;
    return Stack(
      fit: StackFit.expand,
      children: [
        background,
        if (hasPhoto)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.35, 1.0],
                colors: [Colors.transparent, Color(0xC9000000)],
              ),
            ),
          ),
        if (item.hasDub)
          PositionedDirectional(
            top: 6,
            start: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: hasPhoto
                    ? NouveauColors.cinemaPopup
                    : scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: hasPhoto ? palette.glassBorder : palette.hairline,
                ),
              ),
              child: Text(
                dubLabel ?? 'DUB',
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: hasPhoto
                      ? NouveauColors.softIvory
                      : scheme.onSecondaryContainer,
                ),
              ),
            ),
          ),
        if (isWatched)
          PositionedDirectional(
            top: 6,
            end: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: hasPhoto
                    ? const Color(0xB8181C20)
                    : scheme.surfaceContainerHighest.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                resolvedWatched,
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: hasPhoto
                      ? NouveauColors.softIvory
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        PositionedDirectional(
          start: 10,
          end: 10,
          bottom: 8,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (isCurrent) ...[
                PlayingWaveBars(
                  size: 13,
                  color: hasPhoto ? NouveauColors.softIvory : palette.accentInk,
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  labelText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: labelInk,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    shadows: hasPhoto
                        ? const [
                            Shadow(color: Color(0x88000000), blurRadius: 4),
                          ]
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Horizontal episode preview strip intended for the detail page above the fold,
/// pairing a section header, optional utility action (such as download), a
/// progress link (`已看完 · 全 12 话 >`), and scrollable 16:9 [NouveauEpisodeCard]s.
class NouveauEpisodeStrip extends StatelessWidget {
  const NouveauEpisodeStrip({
    super.key,
    required this.episodes,
    required this.onSelectEpisode,
    this.currentEpisodeNumber,
    this.watchedEpisodes = const <int>{},
    this.loadingThumbnails = false,
    this.sectionTitle,
    this.sectionIcon = Icons.view_carousel_outlined,
    this.summaryLabel,
    this.onViewAll,
    this.trailingAction,
    this.watchedLabel,
    this.dubLabel,
    this.cardWidth = 172,
    this.horizontalPadding = 16,
    this.headers,
  });

  final List<NouveauEpisodeItem> episodes;
  final ValueChanged<NouveauEpisodeItem> onSelectEpisode;
  final int? currentEpisodeNumber;
  final Set<int> watchedEpisodes;

  /// When `true`, cards without a thumbnail URL render a flowing shimmer
  /// while episode still metadata is being resolved.
  final bool loadingThumbnails;

  final String? sectionTitle;
  final IconData sectionIcon;
  final String? summaryLabel;
  final VoidCallback? onViewAll;
  final Widget? trailingAction;
  final String? watchedLabel;
  final String? dubLabel;
  final double cardWidth;
  final double horizontalPadding;
  final Map<String, String>? headers;

  @override
  Widget build(BuildContext context) {
    if (episodes.isEmpty) return const SizedBox.shrink();
    final palette = context.nouveau;
    final textTheme = Theme.of(context).textTheme;
    final resolvedSummary =
        summaryLabel ??
        context.nouveauText(
          '已看 ${watchedEpisodes.length} · 全 ${episodes.length} 话',
          '${watchedEpisodes.length} / ${episodes.length} eps',
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: PrismSectionHeader(
            title: sectionTitle ?? context.nouveauText('选集', 'Episodes'),
            icon: sectionIcon,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (trailingAction != null) ...[
                  trailingAction!,
                  const SizedBox(width: 4),
                ],
                if (onViewAll != null)
                  Flexible(
                    child: PrismPress(
                      onTap: onViewAll,
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                resolvedSummary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelMedium?.copyWith(
                                  color: palette.accentInk,
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: palette.accentInk,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: cardWidth * 9 / 16,
          child: NouveauDragScroll(
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: episodes.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final ep = episodes[index];
                return SizedBox(
                  width: cardWidth,
                  child: NouveauEpisodeCard(
                    item: ep,
                    isCurrent: ep.number == currentEpisodeNumber,
                    isWatched: watchedEpisodes.contains(ep.number),
                    isLoadingThumbnail: loadingThumbnails,
                    watchedLabel: watchedLabel,
                    dubLabel: dubLabel,
                    headers: headers,
                    onTap: () => onSelectEpisode(ep),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Opens a responsive 2-column (up to 4 columns on wide screens) modal bottom
/// sheet displaying [NouveauEpisodeCard]s with optional watched and playing
/// indicators.
Future<NouveauEpisodeItem?> showNouveauEpisodeSheet({
  required BuildContext context,
  required List<NouveauEpisodeItem> episodes,
  int? currentEpisodeNumber,
  Set<int> watchedEpisodes = const <int>{},
  bool loadingThumbnails = false,
  String? title,
  String? watchedLabel,
  String? dubLabel,
  Map<String, String>? headers,
}) {
  return showNouveauModalSheet<NouveauEpisodeItem>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      final size = MediaQuery.sizeOf(sheetContext);
      final columns = size.width >= 960
          ? 4
          : size.width >= 640
          ? 3
          : 2;
      final maxHeight = math.max(260.0, size.height * 0.72);
      return NouveauGlassBottomSheet(
        title: title ?? sheetContext.nouveauText('选择剧集', 'Select episode'),
        titleIcon: Icons.video_library_outlined,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: GridView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 16 / 9,
            ),
            itemCount: episodes.length,
            itemBuilder: (context, index) {
              final ep = episodes[index];
              return NouveauEpisodeCard(
                item: ep,
                isCurrent: ep.number == currentEpisodeNumber,
                isWatched: watchedEpisodes.contains(ep.number),
                isLoadingThumbnail: loadingThumbnails,
                watchedLabel: watchedLabel,
                dubLabel: dubLabel,
                headers: headers,
                onTap: () => Navigator.of(sheetContext).pop(ep),
              );
            },
          ),
        ),
      );
    },
  );
}
