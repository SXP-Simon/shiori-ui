import 'package:flutter/material.dart';

import '../cards/nouveau_poster_card.dart';
import '../primitives/nouveau_network_image.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_theme.dart';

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

/// A motion-aware placeholder. Its layout matches the loaded poster grid.
class _ShimmerBlock extends StatelessWidget {
  const _ShimmerBlock({this.radius = 16, this.height, this.width});

  final double radius;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: const NouveauStreamingShimmer(),
    ),
  );
}

class NouveauHomeSkeleton extends StatelessWidget {
  const NouveauHomeSkeleton({super.key, this.shrinkWrap = false, this.header});

  final bool shrinkWrap;
  final Widget? header;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final inset = NouveauPosterLayout.inset(constraints.maxWidth);
      final width = constraints.maxWidth - inset * 2;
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
            child: _ShimmerBlock(
              height: shrinkWrap
                  ? 180
                  : NouveauPosterLayout.spotlightHeight(width),
              radius: 22,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(inset, 30, inset, 14),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: _ShimmerBlock(width: 140, height: 24),
            ),
          ),
          const NouveauPosterGridSkeleton(shrinkWrap: true),
        ],
      );
    },
  );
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
        itemBuilder: (context, index) => const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(aspectRatio: .67, child: _ShimmerBlock()),
            SizedBox(height: 12),
            FractionallySizedBox(
              widthFactor: .72,
              child: _ShimmerBlock(height: 14),
            ),
          ],
        ),
      );
    },
  );
}

/// Timeline skeleton list extracted from ScheduleScreen.
class NouveauTimelineSkeleton extends StatelessWidget {
  const NouveauTimelineSkeleton({
    super.key,
    this.itemCount = 6,
    this.shrinkWrap = false,
  });

  final int itemCount;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final fill = palette.scheme.surfaceContainer;
    final border = palette.goldStroke.withValues(alpha: 0.4);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880),
        child: ListView.separated(
          shrinkWrap: shrinkWrap,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 16, 16, shrinkWrap ? 16 : 112),
          itemCount: itemCount,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, _) {
            return Row(
              children: [
                Container(
                  width: 44,
                  height: 14,
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Container(
                    height: 86,
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: border, width: 1),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
