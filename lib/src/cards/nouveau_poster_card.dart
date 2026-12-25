import 'package:flutter/material.dart';

import '../primitives/nouveau_network_image.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// Vertical poster card with hover elevation and dual SUB/DUB audio badge.
/// Extracted from `shiori/lib/ui/widgets/anime_poster_card.dart` and decoupled
/// from domain models.
class NouveauPosterCard extends StatefulWidget {
  const NouveauPosterCard({
    super.key,
    required this.title,
    required this.onTap,
    this.posterUrl = '',
    this.fallbackUrl = '',
    this.subCount = 0,
    this.dubCount = 0,
    this.badgeFallback,
    this.aspectRatio = 0.67,
    this.headers,
    this.placeholder,
  });

  final String title;
  final VoidCallback onTap;
  final String posterUrl;
  final String fallbackUrl;
  final int subCount;
  final int dubCount;
  final String? badgeFallback;
  final double aspectRatio;
  final Map<String, String>? headers;
  final Widget? placeholder;

  @override
  State<NouveauPosterCard> createState() => _NouveauPosterCardState();
}

/// Backwards-compatible alias matching the original Shiori widget name.
typedef AnimePosterCard = NouveauPosterCard;

class _NouveauPosterCardState extends State<NouveauPosterCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final textTheme = Theme.of(context).textTheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final hasSub = widget.subCount > 0;
    final hasDub = widget.dubCount > 0;
    final epFallback =
        !hasSub && !hasDub && (widget.badgeFallback?.trim().isNotEmpty ?? false)
            ? widget.badgeFallback!.trim()
            : null;
    const cardRadius = BorderRadius.all(Radius.circular(24));

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: PrismPress(
        onTap: widget.onTap,
        scaleDown: 0.972,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: widget.aspectRatio,
              child: AnimatedContainer(
                duration: disableMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: NouveauMotion.curve,
                decoration: BoxDecoration(
                  borderRadius: cardRadius,
                  border: Border.all(
                    color: NouveauColors.gold.withValues(
                      alpha: _hovered ? 0.65 : 0.32,
                    ),
                    width: _hovered ? 1.25 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: palette.shadowColor.withValues(
                        alpha: _hovered ? 0.32 : 0.20,
                      ),
                      blurRadius: _hovered ? 22 : 16,
                      offset: Offset(0, _hovered ? 9 : 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: cardRadius,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      NouveauNetworkImage(
                        url: widget.posterUrl,
                        fallbackUrl: widget.fallbackUrl,
                        headers: widget.headers,
                        placeholder: widget.placeholder,
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 44,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.36),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (hasSub || hasDub || epFallback != null)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: NouveauAudioDualBadge(
                            subCount: widget.subCount,
                            dubCount: widget.dubCount,
                            fallback: epFallback,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                widget.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 14.5,
                  height: 1.24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dual SUB / DUB capsule badge overlaid on poster cards.
class NouveauAudioDualBadge extends StatelessWidget {
  const NouveauAudioDualBadge({
    super.key,
    required this.subCount,
    required this.dubCount,
    this.fallback,
  });

  final int subCount;
  final int dubCount;
  final String? fallback;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final hasSub = subCount > 0;
    final hasDub = dubCount > 0;

    final baseStyle = textTheme.labelSmall?.copyWith(
      fontSize: 10,
      fontWeight: FontWeight.w700,
      height: 1.0,
      letterSpacing: 0.2,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xA608080B),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: dark
              ? Colors.white.withValues(alpha: 0.16)
              : NouveauColors.gold.withValues(alpha: 0.48),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasSub)
            Text(
              'SUB $subCount',
              maxLines: 1,
              style: baseStyle?.copyWith(color: NouveauColors.softIvory),
            ),
          if (hasSub && hasDub)
            Container(
              width: 1,
              height: 9,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              color: NouveauColors.gold.withValues(alpha: 0.52),
            ),
          if (hasDub)
            Text(
              'DUB $dubCount',
              maxLines: 1,
              style: baseStyle?.copyWith(color: NouveauColors.gold),
            ),
          if (!hasSub && !hasDub && fallback != null)
            Text(
              fallback!,
              maxLines: 1,
              style: baseStyle?.copyWith(color: NouveauColors.softIvory),
            ),
        ],
      ),
    );
  }
}
