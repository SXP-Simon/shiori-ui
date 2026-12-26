import 'package:flutter/material.dart';

import '../cards/nouveau_hero_carousel.dart';
import '../cards/nouveau_poster_card.dart';
import '../cards/nouveau_vine_timeline.dart';
import '../primitives/nouveau_network_image.dart';
import '../theme/nouveau_ornaments.dart';

/// Crest-crowned empty / error state extracted from HomeScreen & ShelfScreen.
class NouveauCrestEmptyState extends StatelessWidget {
  const NouveauCrestEmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.crestSize = 84,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.secondaryAction = false,
    this.horizontalPadding = 28,
    this.bottomPadding = 96,
  });

  final String title;
  final String? subtitle;
  final double crestSize;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final bool secondaryAction;
  final double horizontalPadding;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        primary: false,
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          0,
          horizontalPadding,
          bottomPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShioriCrest(size: crestSize),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                color: subtitle != null
                    ? scheme.onSurface
                    : scheme.onSurfaceVariant,
                fontWeight: subtitle != null ? FontWeight.w600 : null,
              ),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            if (onAction != null &&
                actionLabel != null &&
                actionLabel!.isNotEmpty) ...[
              const SizedBox(height: 20),
              NouveauVineButton(
                onPressed: onAction,
                icon: actionIcon,
                label: actionLabel!,
                secondary: secondaryAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Use [NouveauHomeSkeleton.spotlight] when other sections are available
/// independently and can stay interactive while the feed is loading.
class NouveauHomeSkeleton extends StatelessWidget {
  const NouveauHomeSkeleton({super.key, this.shrinkWrap = false, this.header})
    : _spotlightOnly = false;

  const NouveauHomeSkeleton.spotlight({super.key})
    : _spotlightOnly = true,
      shrinkWrap = false,
      header = null;

  final bool shrinkWrap;
  final bool _spotlightOnly;
  final Widget? header;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final inset = _spotlightOnly
          ? 0.0
          : NouveauPosterLayout.inset(constraints.maxWidth);
      final width = constraints.maxWidth - inset * 2;
      final spotlight = SizedBox(
        height: NouveauPosterLayout.spotlightHeight(width),
        child: const RepaintBoundary(child: NouveauSpotlightSkeleton()),
      );
      if (_spotlightOnly) return spotlight;
      return ListView(
        primary: false,
        shrinkWrap: shrinkWrap,
        padding: EdgeInsets.only(bottom: shrinkWrap ? 24 : 112),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          header ??
              SizedBox(
                height:
                    (shrinkWrap ? 0 : MediaQuery.paddingOf(context).top) + 24,
              ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: inset),
            child: spotlight,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(inset, 24, inset, 6),
            child: const Row(
              children: [
                Flexible(
                  child: NouveauStreamingShimmer(
                    width: 140,
                    height: 22,
                    radius: 7,
                  ),
                ),
                Spacer(),
                Flexible(
                  child: NouveauStreamingShimmer(
                    width: 154,
                    height: 36,
                    radius: 18,
                  ),
                ),
              ],
            ),
          ),
          const NouveauPosterGridSkeleton(shrinkWrap: true),
        ],
      );
    },
  );
}

/// A grid cell matching [NouveauPosterCard], including its two-line caption.
class NouveauPosterSkeleton extends StatelessWidget {
  const NouveauPosterSkeleton({super.key, this.index = 0, this.badge = true});

  final int index;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final font = MediaQuery.textScalerOf(context).scale(15);
    final line = font * 1.28;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: .67,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const NouveauStreamingShimmer(radius: 16),
              if (badge)
                const PositionedDirectional(
                  start: 9,
                  bottom: 9,
                  child: Opacity(
                    opacity: .36,
                    child: NouveauStreamingShimmer(
                      width: 64,
                      height: 20,
                      radius: 7,
                      onDark: true,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            children: [
              NouveauSkeletonLine(
                fraction: [1.0, .78, .92][index % 3],
                height: font * .8,
                lineHeight: line,
              ),
              if (index % 3 != 1)
                NouveauSkeletonLine(
                  fraction: index.isEven ? .58 : .39,
                  height: font * .8,
                  lineHeight: line,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class NouveauPosterGridSkeleton extends StatelessWidget {
  const NouveauPosterGridSkeleton({super.key, this.shrinkWrap = false});

  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final layout = NouveauPosterLayout.of(context, constraints.maxWidth);
      return GridView.builder(
        primary: false,
        shrinkWrap: shrinkWrap,
        padding: EdgeInsets.fromLTRB(
          layout.padding,
          8,
          layout.padding,
          shrinkWrap ? 16 : 112,
        ),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: layout.grid.crossAxisCount * 2,
        gridDelegate: layout.grid,
        itemBuilder: (context, index) => NouveauPosterSkeleton(index: index),
      );
    },
  );
}

/// The same vine, time column, card and artwork slots as a schedule entry.
class NouveauTimelineSkeleton extends StatelessWidget {
  const NouveauTimelineSkeleton({
    super.key,
    this.itemCount = 6,
    this.shrinkWrap = false,
  });

  final int itemCount;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 880),
      child: ListView.builder(
        primary: false,
        shrinkWrap: shrinkWrap,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 12, 16, shrinkWrap ? 16 : 112),
        itemCount: itemCount,
        itemBuilder: (context, index) => NouveauVineTimelineRow.loading(
          isFirst: index == 0,
          isLast: index == itemCount - 1,
        ),
      ),
    ),
  );
}

/// A short text block, respecting the reader's configured text scale.
class NouveauParagraphSkeleton extends StatelessWidget {
  const NouveauParagraphSkeleton({super.key, this.lines = 3});

  final int lines;

  @override
  Widget build(BuildContext context) {
    final font = MediaQuery.textScalerOf(context).scale(14);
    return Column(
      children: [
        for (var i = 0; i < lines; i++)
          NouveauSkeletonLine(
            fraction: i == lines - 1
                ? .59
                : i.isEven
                ? 1
                : .93,
            height: font * .76,
            lineHeight: font * 1.6,
          ),
      ],
    );
  }
}
