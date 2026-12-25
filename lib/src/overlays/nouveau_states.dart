import 'package:flutter/material.dart';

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
      child: Padding(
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

/// Home spotlight + divider + poster pair skeleton extracted from HomeScreen.
class NouveauHomeSkeleton extends StatelessWidget {
  const NouveauHomeSkeleton({
    super.key,
    this.shrinkWrap = false,
  });

  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final fill = palette.scheme.surfaceContainer;
    final border = palette.goldStroke.withValues(alpha: 0.45);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1208),
        child: ListView(
          shrinkWrap: shrinkWrap,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            16,
            shrinkWrap ? 12 : MediaQuery.paddingOf(context).top + 12,
            16,
            shrinkWrap ? 24 : 112,
          ),
          children: [
            Container(
              height: shrinkWrap ? 180 : 340,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: border, width: 1),
              ),
            ),
            const SizedBox(height: 22),
            const NouveauWaveDivider(blossom: true),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 0.67,
                    child: Container(
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: border, width: 1),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 0.67,
                    child: Container(
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: border, width: 1),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Responsive poster grid skeleton extracted from DiscoverScreen.
class NouveauPosterGridSkeleton extends StatelessWidget {
  const NouveauPosterGridSkeleton({
    super.key,
    this.shrinkWrap = false,
  });

  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final fill = palette.scheme.surfaceContainer;
    final border = palette.goldStroke.withValues(alpha: 0.42);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final hPad = width >= 820 ? 24.0 : 16.0;
            final cols = width < 520
                ? 2
                : width < 820
                    ? 3
                    : width < 1120
                        ? 4
                        : 5;
            return GridView.builder(
              shrinkWrap: shrinkWrap,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                hPad,
                8,
                hPad,
                shrinkWrap ? 16 : 112,
              ),
              itemCount: cols * 2,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: 14,
                mainAxisSpacing: 16,
                childAspectRatio: 0.62,
              ),
              itemBuilder: (_, _) => Container(
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: border, width: 1),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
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
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            shrinkWrap ? 16 : 112,
          ),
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
