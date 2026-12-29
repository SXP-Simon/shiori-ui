import 'package:flutter/material.dart';

import '../primitives/nouveau_avatar.dart';
import '../primitives/nouveau_network_image.dart';
import '../primitives/nouveau_pills.dart';
import '../primitives/prism_kits.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_contrast.dart';
import '../theme/nouveau_labels.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_theme.dart';

/// A user summary with optional cover artwork, badge and account actions.
///
/// The accent outlines the avatar only. A remote color never determines the
/// contrast of the user's name or controls. Supply [avatar] or [banner] to
/// render access-controlled media without making requests to the given URLs.
class NouveauIdentityCard extends StatelessWidget {
  const NouveauIdentityCard({
    super.key,
    required this.name,
    this.avatarUrl = '',
    this.bannerUrl = '',
    this.avatar,
    this.banner,
    this.accentColor,
    this.badge = '',
    this.subtitle = '',
    this.actions,
    this.details,
    this.compact = false,
    this.onAvatarTap,
    this.onBannerTap,
  });

  final String name;
  final String avatarUrl;
  final String bannerUrl;
  final Widget? avatar;
  final Widget? banner;
  final Color? accentColor;
  final String badge;
  final String subtitle;
  final Widget? actions;

  /// Extra profile information below the avatar and actions.
  final Widget? details;
  final bool compact;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onBannerTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final text = Theme.of(context).textTheme;
    final hasBanner = banner != null || bannerUrl.trim().isNotEmpty;
    return NouveauVineCard(
      padding: EdgeInsets.zero,
      showVine: !hasBanner,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasBanner)
            PrismPress(
              onTap: onBannerTap,
              child: Semantics(
                image: true,
                label: onBannerTap == null
                    ? null
                    : context.nouveauText('横幅 · $name', 'Banner · $name'),
                child: SizedBox(
                  height: 126,
                  width: double.infinity,
                  child: banner ?? NouveauNetworkImage(url: bannerUrl),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, box) {
                final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                final stacked = box.maxWidth < 450 * scale;
                final narrow = box.maxWidth < 180 * scale;
                final size = !compact && box.maxWidth > 260 ? 68.0 : 52.0;
                final portrait = PrismPress(
                  onTap: onAvatarTap,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(size * .35),
                      border: Border.all(
                        width: 2,
                        color: accentColor ?? palette.accentStroke,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: NouveauAvatar(
                        url: avatarUrl,
                        size: size,
                        radius: size * .25,
                        alignment: const Alignment(0, -.42),
                        semanticLabel: onAvatarTap == null
                            ? null
                            : context.nouveauText(
                                '头像 · $name',
                                'Avatar · $name',
                              ),
                        child: avatar,
                      ),
                    ),
                  ),
                );
                final description = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: narrow ? text.titleMedium : text.titleLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (badge.isNotEmpty || subtitle.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          if (badge.isNotEmpty) NouveauFactPill(label: badge),
                          if (subtitle.isNotEmpty)
                            Text(
                              subtitle,
                              style: text.bodySmall?.copyWith(
                                color: palette.scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (narrow) ...[
                      portrait,
                      const SizedBox(height: 10),
                      description,
                    ] else
                      Row(
                        children: [
                          portrait,
                          const SizedBox(width: 14),
                          Expanded(child: description),
                          if (!stacked && actions != null) ...[
                            const SizedBox(width: 12),
                            Flexible(child: actions!),
                          ],
                        ],
                      ),
                    if (stacked && actions != null) ...[
                      const SizedBox(height: 14),
                      actions!,
                    ],
                    if (details != null) ...[
                      const SizedBox(height: 14),
                      details!,
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A selectable profile title with a portrait or emblem, optional aliases,
/// actions and facts. Only pass aliases the current viewer may read.
class NouveauProfileHeader extends StatelessWidget {
  const NouveauProfileHeader({
    super.key,
    required this.name,
    this.nativeName = '',
    this.aliases = '',
    this.emblem,
    this.imageUrl = '',
    this.imageTooltip = '',
    this.onImageTap,
    this.fallbackIcon = Icons.person_outline_rounded,
    this.aliasAction,
    this.actions = const [],
    this.facts,
    this.loading = false,
  });

  final String name;
  final String nativeName;
  final String aliases;
  final IconData? emblem;
  final String imageUrl;
  final String imageTooltip;
  final VoidCallback? onImageTap;
  final IconData fallbackIcon;
  final Widget? aliasAction;
  final List<Widget> actions;
  final Widget? facts;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final text = Theme.of(context).textTheme;

    return NouveauVineCard(
      padding: const EdgeInsets.all(18),
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth > 660;
          final vertical =
              box.maxWidth < 230 ||
              (box.maxWidth < 330 &&
                  MediaQuery.textScalerOf(context).scale(14) > 20);
          final width = emblem != null
              ? 70.0
              : wide
              ? 148.0
              : vertical
              ? 116.0
              : box.maxWidth < 380
              ? 88.0
              : 112.0;
          final portrait = emblem != null
              ? PrismGlyphBadge(icon: emblem!, size: width, iconSize: 32)
              : loading && imageUrl.isEmpty
              ? NouveauStreamingShimmer(
                  width: width,
                  height: width * 1.42,
                  radius: 20,
                )
              : Tooltip(
                  message: imageTooltip,
                  child: PrismPress(
                    onTap: onImageTap,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: palette.hairline),
                        color: palette.glassFill,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: NouveauAvatar(
                          url: imageUrl,
                          fallbackIcon: fallbackIcon,
                          radius: 17,
                          alignment: const Alignment(0, -.42),
                          size: width - 6,
                          height: width * 1.42 - 6,
                        ),
                      ),
                    ),
                  ),
                );
          final identity = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (loading && name.isEmpty)
                const NouveauSkeletonLine(fraction: .82, height: 22)
              else
                SelectableText(
                  name,
                  style: (wide ? text.headlineMedium : text.titleLarge)
                      ?.copyWith(fontWeight: FontWeight.bold, height: 1.17),
                ),
              if (nativeName.isNotEmpty && nativeName != name) ...[
                const SizedBox(height: 5),
                SelectableText(
                  nativeName,
                  style: text.titleMedium?.copyWith(
                    color: palette.scheme.primary,
                  ),
                ),
              ],
              if (aliases.isNotEmpty) ...[
                const SizedBox(height: 6),
                SelectableText(
                  aliases,
                  style: text.bodySmall?.copyWith(
                    color: palette.scheme.onSurfaceVariant,
                  ),
                ),
              ],
              ?aliasAction,
              if (loading || actions.isNotEmpty) const SizedBox(height: 12),
              if (loading)
                const NouveauStreamingShimmer(
                  width: 106,
                  height: 40,
                  radius: 20,
                )
              else if (actions.isNotEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: actions,
                ),
              if (wide && facts != null) ...[
                const SizedBox(height: 16),
                facts!,
              ],
            ],
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (vertical) ...[
                portrait,
                const SizedBox(height: 16),
                identity,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    portrait,
                    SizedBox(width: wide ? 24 : 14),
                    Expanded(child: identity),
                  ],
                ),
              if (!wide && facts != null) ...[
                Divider(height: 30, color: palette.hairline),
                facts!,
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Selectable fact values in one to five columns, depending on available space
/// and the user's text size.
class NouveauFactGrid extends StatelessWidget {
  const NouveauFactGrid({super.key, required this.facts});
  final Map<String, String> facts;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = context.nouveau;
    return LayoutBuilder(
      builder: (context, box) {
        final columns =
            (box.maxWidth /
                    (148 *
                        (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
                          1,
                          2,
                        )))
                .floor()
                .clamp(1, 5);
        return Wrap(
          spacing: 12,
          runSpacing: 14,
          children: [
            for (final fact in facts.entries)
              SizedBox(
                width: (box.maxWidth - (columns - 1) * 12) / columns,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fact.key,
                      style: text.labelSmall?.copyWith(
                        color: palette.scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    SelectableText(
                      fact.value,
                      style: text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A color choice with an explicit selection mark and accessible [label].
class NouveauColorSwatch extends StatelessWidget {
  const NouveauColorSwatch({
    super.key,
    required this.color,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final fill = Color.alphaBlend(color, palette.scheme.surface);
    return Semantics(
      selected: selected,
      child: IconButton(
        padding: const EdgeInsets.all(4),
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        onPressed: onPressed,
        tooltip: label,
        icon: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              width: 1.6,
              color: selected ? palette.accentInk : Colors.transparent,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
              child: selected
                  ? Icon(
                      Icons.check_rounded,
                      size: 19,
                      color: nouveauContrastingInk(fill),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
