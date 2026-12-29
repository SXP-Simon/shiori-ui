import 'package:flutter/material.dart';

import '../primitives/nouveau_avatar.dart';
import '../primitives/nouveau_drag_scroll.dart';
import '../primitives/nouveau_feedback_controls.dart';
import '../primitives/nouveau_streaming_shimmer.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_theme.dart';

/// Presentation data shared by [NouveauCastTile] and [NouveauCreditCard].
@immutable
class NouveauCredit {
  const NouveauCredit({
    required this.name,
    this.nativeName = '',
    this.caption = '',
    this.imageUrl = '',
    this.fallbackIcon = Icons.person_outline_rounded,
    this.tooltip,
    this.onTap,
    this.actionKey,
  });

  final String name;
  final String nativeName;
  final String caption;
  final String imageUrl;
  final IconData fallbackIcon;
  final String? tooltip;
  final VoidCallback? onTap;
  final Key? actionKey;

  String get _native => nativeName == name ? '' : nativeName;
  String get _description =>
      tooltip ??
      [name, _native, caption].where((s) => s.isNotEmpty).join(' · ');

  Widget _portrait(double width, double height, double radius) => NouveauAvatar(
    url: imageUrl,
    size: width,
    height: height,
    radius: radius,
    alignment: const Alignment(0, -.42),
    fallbackIcon: fallbackIcon,
  );
}

double _portraitHeight(double width) => (width * 1.16).roundToDouble();

/// A shelf of portrait tiles with a matching, non-interactive loading state.
class NouveauCastRail extends StatelessWidget {
  const NouveauCastRail({
    super.key,
    this.inset = 0,
    this.header,
    required this.itemCount,
    required IndexedWidgetBuilder this.itemBuilder,
  }) : assert(itemCount >= 0),
       assert(inset >= 0);

  const NouveauCastRail.loading({
    super.key,
    this.inset = 0,
    this.header,
    this.itemCount = 12,
  }) : itemBuilder = null,
       assert(itemCount >= 0),
       assert(inset >= 0);

  final double inset;
  final int itemCount;
  final Widget? header;

  /// Each tile gets the same size. Use [NouveauCastTile] for a portrait and
  /// optional linked caption.
  final IndexedWidgetBuilder? itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (itemCount == 0) return const SizedBox.shrink();
    final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
    final width =
        ((MediaQuery.sizeOf(context).width < 520 ? 100.0 : 110.0) *
                scale.clamp(1, 1.28))
            .ceilToDouble();
    final height = _portraitHeight(width);
    final textHeight = (scale * 19).ceilToDouble();
    final rail = SizedBox(
      height: height + textHeight * 3 + 20,
      child: NouveauDragScroll(
        child: ListView.separated(
          primary: false,
          padding: EdgeInsets.symmetric(horizontal: inset),
          scrollDirection: Axis.horizontal,
          physics: itemBuilder == null
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(),
          itemCount: itemCount,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (context, index) => SizedBox(
            width: width,
            child:
                itemBuilder?.call(context, index) ??
                Column(
                  children: [
                    NouveauStreamingShimmer(height: height, radius: 12),
                    const SizedBox(height: 8),
                    NouveauSkeletonLine(
                      fraction: index.isEven ? .82 : .98,
                      lineHeight: textHeight,
                    ),
                    const SizedBox(height: 5),
                    NouveauSkeletonLine(
                      fraction: .64,
                      lineHeight: textHeight,
                      height: 10,
                    ),
                  ],
                ),
          ),
        ),
      ),
    );
    return header == null
        ? rail
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(inset, 22, inset, 12),
                child: header,
              ),
              rail,
            ],
          );
  }
}

/// A role with a separate pointer and keyboard target for a related credit.
/// Without a second credit, the primary caption occupies the second line.
class NouveauCastTile extends StatelessWidget {
  const NouveauCastTile({super.key, required this.primary, this.secondary});
  final NouveauCredit primary;
  final NouveauCredit? secondary;

  @override
  Widget build(BuildContext context) {
    final actor = secondary;
    final second = actor?.name ?? primary.caption;
    final style = Theme.of(context).textTheme;
    final scheme = context.nouveau.scheme;
    final label = Text(
      second,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: style.labelSmall?.copyWith(
        fontSize: 11.5,
        height: 1.26,
        color: actor == null ? scheme.onSurfaceVariant : scheme.primary,
        fontWeight: actor == null ? FontWeight.normal : FontWeight.w600,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : 110.0;
        final height = _portraitHeight(width);
        final secondaryTarget = actor == null
            ? null
            : Tooltip(
                message: actor._description,
                child: PrismPress(
                  key: actor.actionKey,
                  onTap: actor.onTap,
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 5, bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          actor._portrait(18, 18, 9),
                          const SizedBox(width: 4),
                          Expanded(child: label),
                        ],
                      ),
                    ),
                  ),
                ),
              );
        return SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: primary._description,
                child: PrismPress(
                  key: primary.actionKey,
                  onTap: primary.onTap,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      primary._portrait(width, height, 15),
                      const SizedBox(height: 8),
                      Text(
                        primary.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style.labelMedium?.copyWith(
                          fontSize: 13,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                      if (actor == null && second.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: label,
                        ),
                    ],
                  ),
                ),
              ),
              if (secondaryTarget != null)
                constraints.hasBoundedHeight
                    ? Expanded(child: secondaryTarget)
                    : secondaryTarget,
            ],
          ),
        );
      },
    );
  }
}

/// A cast or production credit with zero or more linked works, roles or people.
/// Secondary items stack below the primary item on narrow screens.
class NouveauCreditCard extends StatelessWidget {
  const NouveauCreditCard({
    super.key,
    required this.primary,
    this.secondary = const [],
    this.emptyLabel,
  });
  final NouveauCredit primary;
  final List<NouveauCredit> secondary;
  final String? emptyLabel;

  /// Use the same breakpoint when rendering a matching placeholder.
  static bool fitsPair(BuildContext context, double width) =>
      width >= 310 && MediaQuery.textScalerOf(context).scale(14) < 18;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    Widget side(NouveauCredit ref, {bool reverse = false}) {
      final text = Theme.of(context).textTheme;
      final name = ref._native;
      final meta = ref.caption;
      final direction = Directionality.of(context);
      return Tooltip(
        message: ref._description,
        child: PrismPress(
          key: ref.actionKey,
          onTap: ref.onTap,
          child: Row(
            textDirection: !reverse
                ? direction
                : direction == TextDirection.ltr
                ? TextDirection.rtl
                : TextDirection.ltr,
            children: [
              ref._portrait(50, 66, 12),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: reverse
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      ref.name,
                      textAlign: reverse ? TextAlign.end : TextAlign.start,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.22,
                      ),
                    ),
                    if (name.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelSmall?.copyWith(
                          color: palette.scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (meta.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        meta,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelSmall?.copyWith(
                          color: palette.scheme.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final first = side(primary);
    return NouveauContentPanel(
      padding: const EdgeInsets.all(10),
      child: LayoutBuilder(
        builder: (context, box) {
          final paired = fitsPair(context, box.maxWidth);
          final more = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, ref) in secondary.indexed) ...[
                if (i > 0) const SizedBox(height: 10),
                side(ref, reverse: paired),
              ],
            ],
          );
          if (secondary.isEmpty && emptyLabel == null) return first;
          if (secondary.isEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                first,
                const SizedBox(height: 8),
                Text(
                  emptyLabel!,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: palette.scheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          }
          if (!paired) {
            return Column(
              children: [
                first,
                Divider(height: 20, color: palette.hairline),
                more,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: first),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Icon(
                  Icons.link_rounded,
                  color: palette.brassInk,
                  size: 16,
                ),
              ),
              Expanded(child: more),
            ],
          );
        },
      ),
    );
  }
}
