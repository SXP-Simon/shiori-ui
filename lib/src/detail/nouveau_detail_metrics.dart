import 'package:flutter/material.dart';

import '../primitives/nouveau_pills.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_theme.dart';

/// Compact numeric rating paired with a 5-star indicator and optional metadata
/// such as vote count and chart rank (`7.7  ★★★☆☆  11751 人评 | #536`).
class NouveauStarRating extends StatelessWidget {
  const NouveauStarRating({
    super.key,
    required this.score,
    this.maxScore = 10,
    this.caption = '',
    this.starSize = 15,
  });

  /// Score value on a `0..maxScore` scale.
  final double score;

  /// Upper bound of [score] (for example, `10` for Bangumi or `100` for AniList).
  final double maxScore;

  /// Concise supporting line rendered beneath the stars (votes, rank).
  final String caption;

  /// Diameter of each star glyph.
  final double starSize;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final textTheme = Theme.of(context).textTheme;
    final safeMax = maxScore > 0 ? maxScore : 10.0;
    final normalized = (score / safeMax).clamp(0.0, 1.0);
    final stars = normalized * 5.0;
    final scoreLabel = maxScore >= 50
        ? '${score.round()}%'
        : score.toStringAsFixed(1);

    return Semantics(
      label: caption.isNotEmpty ? '$scoreLabel, $caption' : scoreLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            scoreLabel,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: palette.accentInk,
              height: 1.05,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 5; i++)
                      Icon(
                        stars >= i + 0.75
                            ? Icons.star_rounded
                            : stars >= i + 0.25
                            ? Icons.star_half_rounded
                            : Icons.star_outline_rounded,
                        size: starSize,
                        color: stars >= i + 0.25
                            ? scheme.primary
                            : scheme.onSurfaceVariant.withValues(alpha: 0.42),
                      ),
                  ],
                ),
                if (caption.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// First-screen summary bar pairing concise community counts (for example,
/// `28k 收藏 / 2.7k 在看 / 612 抛弃`) with an optional collection-status button.
class NouveauDetailMetricsBar extends StatelessWidget {
  const NouveauDetailMetricsBar({
    super.key,
    this.summary = '',
    this.chips = const <String>[],
    this.trailing,
  });

  /// Compact inline summary text shown on the leading side.
  final String summary;

  /// Optional short pills shown above or beside [summary].
  final List<String> chips;

  /// Action control on the trailing edge (typically a collection status pill).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = context.nouveau.scheme;
    final textTheme = Theme.of(context).textTheme;
    final hasSummary = summary.trim().isNotEmpty;
    if (!hasSummary && chips.isEmpty && trailing == null) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < 340 ||
            MediaQuery.textScalerOf(context).scale(14) > 19;
        final leading = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (chips.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(bottom: hasSummary ? 6 : 0),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [for (final c in chips) NouveauFactPill(label: c)],
                ),
              ),
            if (hasSummary)
              Text(
                summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        );

        if (compact || trailing == null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasSummary || chips.isNotEmpty) leading,
              if (trailing != null) ...[
                if (hasSummary || chips.isNotEmpty) const SizedBox(height: 10),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: trailing!,
                ),
              ],
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: leading),
            const SizedBox(width: 12),
            trailing!,
          ],
        );
      },
    );
  }
}

/// Full-width primary playback bar with an optional leading utility icon
/// (for example, opening the full episode grid or source controls).
class NouveauDetailActionBar extends StatelessWidget {
  const NouveauDetailActionBar({
    super.key,
    required this.primaryLabel,
    required this.onPrimaryPressed,
    this.primaryIcon = Icons.play_arrow_rounded,
    this.primarySecondary = false,
    this.leadingIcon,
    this.leadingTooltip,
    this.onLeadingPressed,
    this.trailing,
  });

  final String primaryLabel;
  final VoidCallback? onPrimaryPressed;
  final IconData primaryIcon;
  final bool primarySecondary;
  final IconData? leadingIcon;
  final String? leadingTooltip;
  final VoidCallback? onLeadingPressed;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;

    return Row(
      children: [
        if (leadingIcon != null && onLeadingPressed != null) ...[
          IconButton(
            tooltip: leadingTooltip,
            style: IconButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: scheme.onSurface,
              backgroundColor: scheme.surfaceContainerLow,
              side: BorderSide(color: palette.hairline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: onLeadingPressed,
            icon: Icon(leadingIcon, size: 22),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: NouveauVineButton(
            icon: primaryIcon,
            label: primaryLabel,
            secondary: primarySecondary,
            onPressed: onPrimaryPressed,
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    );
  }
}
