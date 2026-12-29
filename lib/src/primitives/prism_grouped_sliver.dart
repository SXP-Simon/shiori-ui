import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';

/// A lazy, separated list with a single rounded group outline.
///
/// Place in a [CustomScrollView], optionally wrapped in [SliverPadding].
/// Only visible and cached rows are built. This keeps large collections lazy
/// even when each row has its own live status or progress.
class PrismGroupedSliverList extends StatelessWidget {
  const PrismGroupedSliverList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.radius = 20,
    this.dividerInset = 16,
  }) : assert(itemCount >= 0),
       assert(radius >= 0),
       assert(dividerInset >= 0);

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double radius;
  final double dividerInset;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    return DecoratedSliver(
      decoration: BoxDecoration(
        color: palette.scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: palette.hairline),
      ),
      sliver: SliverList.separated(
        itemCount: itemCount,
        separatorBuilder: (_, _) => Divider(
          height: 1,
          indent: dividerInset,
          endIndent: dividerInset,
          color: palette.hairline,
        ),
        itemBuilder: itemBuilder,
      ),
    );
  }
}
