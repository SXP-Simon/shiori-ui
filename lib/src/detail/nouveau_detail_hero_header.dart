import 'package:flutter/material.dart';

import '../primitives/nouveau_network_image.dart';
import '../primitives/nouveau_pills.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// Detail page hero backdrop with whisper-light corner controls, overlapping
/// [NouveauArchFrame] poster, title, fact pills, and primary action button.
/// Extracted from `AnimeDetailScreen._buildHeroAndHeader`.
class NouveauDetailHeroHeader extends StatelessWidget {
  const NouveauDetailHeroHeader({
    super.key,
    required this.title,
    this.backdropUrl = '',
    this.posterUrl = '',
    this.backdropPlaceholder,
    this.posterPlaceholder,
    this.headers,
    this.factChips = const <String>[],
    this.primaryActionLabel,
    this.primaryActionIcon = Icons.play_arrow_rounded,
    this.onPrimaryAction,
    this.actionTrailing,
    this.onBack,
    this.backTooltip = '返回',
    this.topCenterWidget,
    this.topTrailingWidget,
    this.isBookmarked = false,
    this.onToggleBookmark,
    this.bookmarkTooltip = '收藏番剧',
    this.unbookmarkTooltip = '取消收藏',
    this.horizontalPadding = 16,
    this.backdropHeight = 260,
  });

  final String title;
  final String backdropUrl;
  final String posterUrl;
  final Widget? backdropPlaceholder;
  final Widget? posterPlaceholder;
  final Map<String, String>? headers;
  final List<String> factChips;
  final String? primaryActionLabel;
  final IconData primaryActionIcon;
  final VoidCallback? onPrimaryAction;
  final Widget? actionTrailing;
  final VoidCallback? onBack;
  final String backTooltip;
  final Widget? topCenterWidget;
  final Widget? topTrailingWidget;
  final bool isBookmarked;
  final VoidCallback? onToggleBookmark;
  final String bookmarkTooltip;
  final String unbookmarkTooltip;
  final double horizontalPadding;
  final double backdropHeight;

  @override
  Widget build(BuildContext context) {
    final scheme = context.nouveau.scheme;
    final textTheme = Theme.of(context).textTheme;

    return Stack(
      children: [
        // 260px immersive backdrop fading into scheme.surface
        SizedBox(
          height: backdropHeight,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              NouveauNetworkImage(
                url: backdropUrl,
                fallbackUrl: posterUrl,
                headers: headers,
                placeholder: backdropPlaceholder,
                fit: BoxFit.cover,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.34, 0.72, 1.0],
                    colors: [
                      Colors.black.withValues(alpha: 0.42),
                      Colors.transparent,
                      scheme.surface.withValues(alpha: 0.76),
                      scheme.surface,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Minimal whisper-light corner controls so backdrop artwork stays unobstructed
        SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                child: Row(
                  children: [
                    if (onBack != null)
                      IconButton(
                        tooltip: backTooltip,
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          shadows: [
                            Shadow(blurRadius: 10, color: Colors.black87),
                          ],
                        ),
                        onPressed: onBack,
                      ),
                    const Spacer(),
                    ?topCenterWidget,
                    if (topCenterWidget != null &&
                        (topTrailingWidget != null || onToggleBookmark != null))
                      const SizedBox(width: 8),
                    if (topTrailingWidget != null)
                      topTrailingWidget!
                    else if (onToggleBookmark != null)
                      IconButton(
                        tooltip: isBookmarked
                            ? unbookmarkTooltip
                            : bookmarkTooltip,
                        icon: Icon(
                          isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color:
                              isBookmarked ? NouveauColors.gold : Colors.white,
                          shadows: const [
                            Shadow(blurRadius: 10, color: Colors.black87),
                          ],
                        ),
                        onPressed: onToggleBookmark,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Header Row positioned cleanly over the lower backdrop fade
        Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            backdropHeight - 108,
            horizontalPadding,
            0,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              NouveauArchFrame(
                width: 118,
                height: 174,
                child: NouveauNetworkImage(
                  url: posterUrl,
                  fallbackUrl: backdropUrl,
                  headers: headers,
                  placeholder: posterPlaceholder,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.headlineMedium?.copyWith(
                        fontSize: 24,
                        height: 1.16,
                      ),
                    ),
                    if (factChips.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: factChips
                            .map((label) => NouveauFactPill(label: label))
                            .toList(),
                      ),
                    ],
                    if ((primaryActionLabel != null &&
                            primaryActionLabel!.isNotEmpty) ||
                        actionTrailing != null) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (primaryActionLabel != null &&
                              primaryActionLabel!.isNotEmpty)
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: NouveauVineButton(
                                icon: primaryActionIcon,
                                label: primaryActionLabel!,
                                onPressed: onPrimaryAction,
                              ),
                            ),
                          ?actionTrailing,
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
