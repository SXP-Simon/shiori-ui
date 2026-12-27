import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nouveau_labels.dart';
import '../primitives/nouveau_network_image.dart';
import '../primitives/nouveau_pills.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_signature.dart';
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
    this.backTooltip,
    this.topCenterWidget,
    this.topTrailingWidget,
    this.isBookmarked = false,
    this.onToggleBookmark,
    this.bookmarkTooltip,
    this.unbookmarkTooltip,
    this.horizontalPadding = 16,
    this.backdropHeight = 260,
    this.backdropAlignment = const Alignment(.34, 0),
    this.loading = false,
  });

  /// Keep any known artwork, title and controls visible while metadata arrives.
  final bool loading;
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
  final String? backTooltip;
  final Widget? topCenterWidget;
  final Widget? topTrailingWidget;
  final bool isBookmarked;
  final VoidCallback? onToggleBookmark;
  final String? bookmarkTooltip;
  final String? unbookmarkTooltip;
  final double horizontalPadding;
  final double backdropHeight;

  /// Focal point for the wide crop only. A portrait illustration typically
  /// benefits from showing more of the top than a landscape backdrop.
  final AlignmentGeometry backdropAlignment;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _build(context, constraints.maxWidth),
  );

  Widget _backdrop(BuildContext context, Widget art, bool photo) {
    final scheme = context.nouveau.scheme;
    final lightIcons = photo || scheme.brightness == Brightness.dark;
    final bars = lightIcons
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: bars.copyWith(statusBarColor: Colors.transparent),
      child: Stack(
        fit: StackFit.expand,
        children: [
          art,
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, .33, .76, 1],
                colors: [
                  if (photo)
                    Colors.black.withValues(alpha: .42)
                  else
                    scheme.surface.withValues(alpha: .42),
                  scheme.surface.withValues(alpha: photo ? 0 : .10),
                  scheme.surface.withValues(alpha: .92),
                  scheme.surface,
                ],
              ),
            ),
          ),
          if (!photo && backdropPlaceholder == null)
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: const SizedBox.expand(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(end: 64),
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.topEnd,
                      heightFactor: .58,
                      widthFactor: .42,
                      child: RotatedBox(quarterTurns: 2, child: NouveauSprig()),
                    ),
                  ),
                ),
              ),
            ),
          Align(
            alignment: Alignment.topCenter,
            child: _controls(context, photo),
          ),
        ],
      ),
    );
  }

  Widget _controls(BuildContext context, bool photo) {
    final scheme = context.nouveau.scheme;
    final ink = photo ? Colors.white : scheme.onSurface;
    final shadows = photo
        ? const [Shadow(blurRadius: 10, color: Colors.black87)]
        : null;
    return SafeArea(
      bottom: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
            child: Row(
              children: [
                if (onBack != null)
                  IconButton(
                    tooltip: backTooltip ?? context.nouveauText('返回', 'Back'),
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      color: ink,
                      shadows: shadows,
                    ),
                    onPressed: onBack,
                  ),
                const Spacer(),
                ?topCenterWidget,
                if (topCenterWidget != null &&
                    (topTrailingWidget != null || onToggleBookmark != null))
                  const SizedBox(width: 8),
                if (topTrailingWidget != null)
                  IconButtonTheme(
                    data: IconButtonThemeData(
                      style: IconButton.styleFrom(foregroundColor: ink),
                    ),
                    child: topTrailingWidget!,
                  )
                else if (onToggleBookmark != null)
                  IconButton(
                    tooltip: isBookmarked
                        ? unbookmarkTooltip ??
                              context.nouveauText('取消收藏', 'Remove bookmark')
                        : bookmarkTooltip ??
                              context.nouveauText('收藏番剧', 'Bookmark'),
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: isBookmarked
                          ? (photo ? NouveauColors.gold : scheme.primary)
                          : ink,
                      shadows: shadows,
                    ),
                    onPressed: onToggleBookmark,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _build(BuildContext context, double width) {
    final scheme = context.nouveau.scheme;
    final textTheme = Theme.of(context).textTheme;

    final available = width - horizontalPadding * 2;
    final compact = available < 540;
    final posterWidth = compact ? (available * .30).clamp(84.0, 110.0) : 136.0;
    final hasActions =
        loading ||
        (primaryActionLabel?.isNotEmpty ?? false) ||
        actionTrailing != null;
    final awaitingArt =
        loading && posterUrl.trim().isEmpty && backdropUrl.trim().isEmpty;
    final actions = Wrap(
      spacing: 12,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (primaryActionLabel?.isNotEmpty ?? false)
          NouveauVineButton(
            icon: primaryActionIcon,
            label: primaryActionLabel!,
            onPressed: onPrimaryAction,
          )
        else if (loading)
          const NouveauStreamingShimmer(width: 124, height: 44, radius: 22),
        ?actionTrailing,
      ],
    );

    return Stack(
      children: [
        SizedBox(
          height: backdropHeight,
          width: double.infinity,
          child: NouveauNetworkImage(
            url: backdropUrl,
            fallbackUrl: posterUrl,
            alignment: backdropAlignment,
            headers: headers,
            placeholder: awaitingArt
                ? const NouveauStreamingShimmer()
                : backdropPlaceholder ??
                      ColoredBox(color: scheme.surfaceContainer),
            frameBuilder: _backdrop,
          ),
        ),
        // Only the arch overlaps the artwork. Start the title on the opaque
        // end of the fade so very light backdrops still give readable text.
        Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            (backdropHeight - 86).clamp(0, double.infinity),
            horizontalPadding,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NouveauArchFrame(
                    width: posterWidth,
                    height: posterWidth * 1.47,
                    child: NouveauNetworkImage(
                      url: posterUrl,
                      fallbackUrl: backdropUrl,
                      headers: headers,
                      placeholder: awaitingArt
                          ? const NouveauStreamingShimmer()
                          : posterPlaceholder,
                    ),
                  ),
                  SizedBox(width: compact ? 16 : 24),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 38),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (loading && title.trim().isEmpty) ...[
                            NouveauSkeletonLine(
                              fraction: .9,
                              height: compact ? 19 : 26,
                            ),
                            const SizedBox(height: 8),
                            NouveauSkeletonLine(
                              fraction: .62,
                              height: compact ? 19 : 26,
                            ),
                          ] else
                            Semantics(
                              header: true,
                              child: Text(
                                title,
                                style: textTheme.headlineMedium?.copyWith(
                                  fontSize: compact ? 22 : 32,
                                  height: 1.16,
                                ),
                              ),
                            ),
                          if (factChips.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final label in factChips)
                                  NouveauFactPill(label: label),
                              ],
                            ),
                          ],
                          if (loading && factChips.isEmpty) ...[
                            const SizedBox(height: 12),
                            const Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                NouveauStreamingShimmer(
                                  width: 52,
                                  height: 26,
                                  radius: 13,
                                ),
                                NouveauStreamingShimmer(
                                  width: 66,
                                  height: 26,
                                  radius: 13,
                                ),
                                NouveauStreamingShimmer(
                                  width: 48,
                                  height: 26,
                                  radius: 13,
                                ),
                              ],
                            ),
                          ],
                          if (!compact && hasActions) ...[
                            const SizedBox(height: 18),
                            actions,
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (compact && hasActions) ...[
                const SizedBox(height: 18),
                actions,
              ],
            ],
          ),
        ),
      ],
    );
  }
}
