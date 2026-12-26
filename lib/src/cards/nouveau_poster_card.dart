import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../primitives/nouveau_network_image.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// Shared spacing and two-line title height for the feed, library and skeletons.
@immutable
class NouveauPosterLayout {
  const NouveauPosterLayout._(this.padding, this.grid);

  static const double maxContentWidth = 1200;
  final double padding;
  final SliverGridDelegateWithFixedCrossAxisCount grid;

  static double inset(double width) =>
      math.max(width >= 820 ? 28.0 : 16.0, (width - maxContentWidth) / 2);

  /// The compact slide has 20 logical pixels of inset on each side.
  /// Keep a second action row when scaling would shrink both touch targets.
  static bool stackSpotlightActions(double contentWidth, TextScaler scaler) =>
      scaler.scale(14) > 22 && contentWidth < scaler.scale(14) * 11.5;

  static double spotlightHeight(
    double width, {
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    if (width >= 620) return (width * .34).clamp(300.0, 376.0);
    final regular = (width + 14).clamp(260.0, 334.0);
    if (!stackSpotlightActions(width - 40, textScaler)) return regular;
    // Two title lines, one badge, one subtitle, two actions and their gaps.
    final title = textScaler.scale(width < 340 ? 27 : 30);
    return math.max(regular, 200 + 2.2 * title + 2.8 * textScaler.scale(14));
  }

  static double captionHeight(BuildContext context) =>
      (MediaQuery.textScalerOf(context).scale(15) * 1.28 * 2).ceilToDouble() +
      12;

  factory NouveauPosterLayout.of(BuildContext context, double width) {
    final padding = inset(width);
    final available = math.max(0.0, width - padding * 2);
    final gap = width < 520 ? 14.0 : 18.0;
    final columns = available < 244
        ? 1
        : available < 480
        ? 2
        : available < 690
        ? 3
        : available < 900
        ? 4
        : available < 1110
        ? 5
        : 6;
    final tile = (available - gap * (columns - 1)) / columns;
    return NouveauPosterLayout._(
      padding,
      SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: gap,
        mainAxisSpacing: 16,
        mainAxisExtent: tile / .67 + captionHeight(context),
      ),
    );
  }
}

/// Vertical poster with a two-line caption and optional track counts.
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
    const cardRadius = BorderRadius.all(Radius.circular(16));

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
                    color: _hovered ? palette.accentStroke : palette.hairline,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: palette.shadowColor,
                      blurRadius: _hovered ? 18 : 10,
                      spreadRadius: _hovered ? 0 : -2,
                      offset: Offset(0, _hovered ? 5 : 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: cardRadius,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedScale(
                        scale: _hovered && !disableMotion ? 1.045 : 1.0,
                        duration: disableMotion
                            ? Duration.zero
                            : NouveauMotion.quick,
                        curve: NouveauMotion.curve,
                        child: NouveauNetworkImage(
                          decodeToDisplaySize: true,
                          url: widget.posterUrl,
                          fallbackUrl: widget.fallbackUrl,
                          headers: widget.headers,
                          placeholder: widget.placeholder,
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (hasSub || hasDub || epFallback != null)
                        Positioned(
                          left: 8,
                          right: 8,
                          bottom: 8,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: NouveauAudioDualBadge(
                                subCount: widget.subCount,
                                dubCount: widget.dubCount,
                                fallback: epFallback,
                              ),
                            ),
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
                  fontSize: 15,
                  height: 1.28,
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
    final textTheme = Theme.of(context).textTheme;
    final hasSub = subCount > 0;
    final hasDub = dubCount > 0;

    final baseStyle = textTheme.labelSmall?.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      height: 1.0,
      letterSpacing: 0.2,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xDB0B1115),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: Colors.white24, width: 0.8),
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
              color: Colors.white38,
            ),
          if (hasDub)
            Text(
              'DUB $dubCount',
              maxLines: 1,
              style: baseStyle?.copyWith(color: const Color(0xFFFFDA91)),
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
