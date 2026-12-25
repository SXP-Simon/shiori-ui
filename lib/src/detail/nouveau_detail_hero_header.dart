import 'package:flutter/material.dart';

import '../primitives/nouveau_network_image.dart';
import '../primitives/nouveau_pills.dart';
import '../primitives/prism_glass_bar.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// Detail page hero backdrop with floating glass top bar, overlapping
/// [NouveauArchFrame] poster, title, fact pills, and primary action button.
/// Extracted verbatim from `AnimeDetailScreen._buildHeroAndHeader`.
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

        // Floating frosted top controls
        SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(
                  children: [
                    if (onBack != null)
                      NouveauGlassCircleButton(
                        tooltip: backTooltip,
                        icon: Icons.arrow_back_rounded,
                        onTap: onBack!,
                      ),
                    const Spacer(),
                    ?topCenterWidget,
                    if (topCenterWidget != null &&
                        (topTrailingWidget != null || onToggleBookmark != null))
                      const SizedBox(width: 8),
                    if (topTrailingWidget != null)
                      topTrailingWidget!
                    else if (onToggleBookmark != null)
                      NouveauGlassCircleButton(
                        tooltip: isBookmarked
                            ? unbookmarkTooltip
                            : bookmarkTooltip,
                        icon: isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        iconColor: isBookmarked ? NouveauColors.gold : null,
                        onTap: onToggleBookmark!,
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
                    if (primaryActionLabel != null &&
                        primaryActionLabel!.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: NouveauVineButton(
                          icon: primaryActionIcon,
                          label: primaryActionLabel!,
                          onPressed: onPrimaryAction,
                        ),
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
