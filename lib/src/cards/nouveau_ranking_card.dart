import 'package:flutter/material.dart';

import '../primitives/nouveau_network_image.dart';
import '../primitives/nouveau_pills.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// Metallic rank medallion (gold/silver/bronze/serif) extracted from HomeScreen.
class RankMedallion extends StatelessWidget {
  const RankMedallion({super.key, required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    if (rank > 3) {
      return SizedBox(
        width: 40,
        child: Center(
          child: Text(
            '$rank',
            style: textTheme.displaySmall?.copyWith(
              color: scheme.onSurfaceVariant.withValues(alpha: 0.72),
              fontSize: rank >= 10 ? 22 : 25,
              height: 1.0,
            ),
          ),
        ),
      );
    }

    final (Color top, Color bottom, Color rim, Color fg) = switch (rank) {
      1 => (
          const Color(0xFFF3DC9B),
          const Color(0xFFC5993E),
          const Color(0xFFE7C772),
          const Color(0xFF3E2B07),
        ),
      2 => (
          const Color(0xFFE8ECEF),
          const Color(0xFF9AA5B1),
          const Color(0xFFD2DAE2),
          const Color(0xFF252D35),
        ),
      _ => (
          const Color(0xFFE6B995),
          const Color(0xFFA96E44),
          const Color(0xFFD69A6F),
          const Color(0xFF3A1E0C),
        ),
    };

    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [top, bottom],
              ),
              border: Border.all(color: rim, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: bottom.withValues(alpha: 0.36),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.48),
                  width: 0.8,
                ),
              ),
              child: Center(
                child: Text(
                  '$rank',
                  style: textTheme.titleMedium?.copyWith(
                    fontFamily: kNouveauDisplayFont,
                    fontFamilyFallback: kNouveauCjkFallback,
                    color: fg,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                  ),
                ),
              ),
            ),
          ),
          if (rank == 1)
            const Positioned(
              top: -5,
              child: Icon(
                Icons.workspace_premium_rounded,
                size: 13,
                color: NouveauColors.gold,
              ),
            ),
        ],
      ),
    );
  }
}

/// Ranking list row card extracted from HomeScreen.
class NouveauRankingRowCard extends StatelessWidget {
  const NouveauRankingRowCard({
    super.key,
    required this.rank,
    required this.title,
    required this.onTap,
    this.posterUrl = '',
    this.fallbackUrl = '',
    this.tokens = const <String>[],
    this.headers,
    this.placeholder,
  });

  final int rank;
  final String title;
  final VoidCallback onTap;
  final String posterUrl;
  final String fallbackUrl;
  final List<String> tokens;
  final Map<String, String>? headers;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final textTheme = Theme.of(context).textTheme;

    return PrismPress(
      onTap: onTap,
      scaleDown: 0.985,
      child: NouveauVineCard(
        showVine: rank <= 3,
        radius: 24,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            RankMedallion(rank: rank),
            const SizedBox(width: 12),
            Container(
              width: 52,
              height: 74,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: palette.goldStroke,
                  width: 0.9,
                ),
              ),
              child: NouveauNetworkImage(
                url: posterUrl,
                fallbackUrl: fallbackUrl,
                headers: headers,
                placeholder: placeholder,
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                  if (tokens.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: tokens
                          .map((token) => NouveauTokenPill(label: token))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: palette.scheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}
