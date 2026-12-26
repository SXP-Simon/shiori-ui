import 'package:flutter/material.dart';

import '../primitives/nouveau_drag_scroll.dart';
import '../primitives/nouveau_network_image.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// Data model for a season card inside [NouveauSeasonStrip].
@immutable
class NouveauSeasonItem {
  const NouveauSeasonItem({
    required this.order,
    required this.title,
    this.caption = '',
    this.posterUrl = '',
    this.isCurrent = false,
    this.placeholder,
  });

  final int order;
  final String title;
  final String caption;
  final String posterUrl;
  final bool isCurrent;
  final Widget? placeholder;
}

/// Horizontal watch-order / season strip extracted from AnimeDetailScreen.
class NouveauSeasonStrip extends StatelessWidget {
  const NouveauSeasonStrip({
    super.key,
    required this.items,
    this.onSelect,
    this.horizontalPadding = 16,
    this.height = 132,
    this.headers,
  });

  final List<NouveauSeasonItem> items;
  final ValueChanged<int>? onSelect;
  final double horizontalPadding;
  final double height;
  final Map<String, String>? headers;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final palette = context.nouveau;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: height,
      child: NouveauDragScroll(
        child: ListView.separated(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final season = items[index];
            return SizedBox(
              width: 82,
              child: PrismPress(
                selected: season.isCurrent,
                onTap: season.isCurrent || onSelect == null
                    ? null
                    : () => onSelect!(index),
                scaleDown: 0.96,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: season.isCurrent
                                ? palette.accentStroke
                                : palette.hairline,
                            width: season.isCurrent ? 2.0 : 1.0,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(17),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              NouveauNetworkImage(
                                decodeToDisplaySize: true,
                                url: season.posterUrl,
                                headers: headers,
                                placeholder: season.placeholder,
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                top: 6,
                                left: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: season.isCurrent
                                        ? palette.scheme.primaryContainer
                                        : NouveauColors.cinemaPopup,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: season.isCurrent
                                          ? palette.accentStroke
                                          : palette.glassBorder,
                                    ),
                                  ),
                                  child: Text(
                                    '${season.order}',
                                    style: textTheme.labelSmall?.copyWith(
                                      fontSize: 10.5,
                                      color: season.isCurrent
                                          ? palette.scheme.onPrimaryContainer
                                          : NouveauColors.softIvory,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      season.caption.isNotEmpty ? season.caption : season.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 10.5,
                        color: season.isCurrent
                            ? palette.accentInk
                            : palette.scheme.onSurfaceVariant,
                        fontWeight: season.isCurrent ? FontWeight.w700 : null,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
