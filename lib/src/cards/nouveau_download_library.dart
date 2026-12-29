import 'package:flutter/material.dart';

import '../primitives/nouveau_network_image.dart';
import '../primitives/prism_kits.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_poster_thumbnail.dart';

/// A downloaded show with independent open and quick-play targets. Supply a
/// live [summary] so a progress tick does not have to rebuild the artwork.
class NouveauDownloadCard extends StatelessWidget {
  const NouveauDownloadCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.summary,
    this.posterUrl = '',
    this.backdropUrl = '',
    this.onOpen,
    this.onPlay,
    this.playTooltip,
  }) : assert(onPlay == null || playTooltip != null);

  final String title;
  final String subtitle;
  final String posterUrl;
  final String backdropUrl;
  final Widget summary;
  final VoidCallback? onOpen;
  final VoidCallback? onPlay;
  final String? playTooltip;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final style = Theme.of(context).textTheme;
    return PrismGroupedCard(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: LayoutBuilder(
            builder: (context, box) {
              final compact =
                  box.maxWidth <
                  106 + MediaQuery.textScalerOf(context).scale(12) * 14;
              final meta = [
                Text(
                  subtitle,
                  style: style.labelMedium?.copyWith(color: palette.accentInk),
                ),
                const SizedBox(height: 3),
                summary,
              ];
              final about = Row(
                children: [
                  NouveauPosterThumbnail(
                    size: const Size(48, 72),
                    url: posterUrl,
                    fallbackUrl: backdropUrl,
                    placeholder: const NouveauBotanicalPlaceholder(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: style.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (!compact) ...[const SizedBox(height: 3), ...meta],
                      ],
                    ),
                  ),
                  if (onOpen != null)
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: palette.scheme.onSurfaceVariant,
                    ),
                ],
              );
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: onOpen == null
                            ? about
                            : PrismPress(onTap: onOpen, child: about),
                      ),
                      if (onPlay case final play?)
                        Semantics(
                          label: playTooltip,
                          button: true,
                          onTap: play,
                          excludeSemantics: true,
                          child: IconButton.filledTonal(
                            tooltip: playTooltip,
                            onPressed: play,
                            icon: const Icon(Icons.play_arrow_rounded),
                          ),
                        ),
                    ],
                  ),
                  if (compact) ...[const SizedBox(height: 8), ...meta],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// An episode and audio track with a live [status] slot. A non-null [selected]
/// switches the row into selection mode where both the row and the checkbox
/// invoke [onTap]. [playingLabel] marks an active episode as read-only.
class NouveauDownloadRow extends StatelessWidget {
  const NouveauDownloadRow({
    super.key,
    required this.episodeLabel,
    required this.trackLabel,
    required this.status,
    this.title,
    this.playingLabel,
    this.selected,
    this.onTap,
    this.onLongPress,
    this.actions = const [],
  });

  final String episodeLabel;
  final String trackLabel;
  final Widget status;
  final String? title;
  final String? playingLabel;
  final bool? selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final accent = text.labelMedium?.copyWith(color: context.nouveau.accentInk);
    final labels = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(episodeLabel, style: text.titleSmall),
            if (playingLabel case final playing?) Text(playing, style: accent),
            Text(trackLabel, style: accent),
          ],
        ),
        if (title case final value? when value.isNotEmpty)
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodyMedium,
          ),
        const SizedBox(height: 3),
        status,
      ],
    );
    const inset = EdgeInsets.symmetric(horizontal: 14, vertical: 12);
    if (playingLabel != null) return Padding(padding: inset, child: labels);
    return PrismPress(
      selected: selected,
      onLongPress: onLongPress,
      onTap: onTap,
      child: Padding(
        padding: inset,
        child: LayoutBuilder(
          builder: (context, bounds) {
            if (selected != null) {
              return Row(
                children: [
                  Checkbox(
                    value: selected,
                    onChanged: onTap == null ? null : (_) => onTap!(),
                  ),
                  Expanded(child: labels),
                ],
              );
            }
            if (actions.isEmpty) return labels;
            final buttons = Wrap(children: actions);
            if (bounds.maxWidth <
                148 + MediaQuery.textScalerOf(context).scale(14) * 9) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  labels,
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: buttons,
                  ),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: labels),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: bounds.maxWidth * .55),
                  child: buttons,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
