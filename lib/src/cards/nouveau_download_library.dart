import 'package:flutter/material.dart';

import '../primitives/nouveau_network_image.dart';
import '../primitives/prism_kits.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_labels.dart';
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
  });

  final String title;
  final String subtitle;
  final String posterUrl;
  final String backdropUrl;
  final Widget summary;
  final VoidCallback? onOpen;
  final VoidCallback? onPlay;

  /// The quick-play button's accessible name. Defaults to localized text
  /// including [title] to distinguish actions in a collection.
  final String? playTooltip;

  String _playLabel(BuildContext context) {
    final custom = playTooltip;
    if (custom != null && custom.trim().isNotEmpty) return custom;
    final action = context.nouveauText('离线播放', 'Play offline');
    return title.trim().isEmpty ? action : '$action · $title';
  }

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
              final textSize = MediaQuery.textScalerOf(context).scale(12);
              final compact = box.maxWidth < 106 + textSize * 14;
              // Leave room for a few readable title characters after the
              // poster, chevron and optional play target in split panes.
              final stackPlay =
                  onPlay != null && box.maxWidth < 122 + textSize * 4;
              final stackTitle = box.maxWidth < 74 + textSize * 4;
              final meta = [
                Text(
                  subtitle,
                  style: style.labelMedium?.copyWith(color: palette.accentInk),
                ),
                const SizedBox(height: 3),
                summary,
              ];
              final artwork = NouveauPosterThumbnail(
                size: const Size(48, 72),
                url: posterUrl,
                fallbackUrl: backdropUrl,
                placeholder: const NouveauBotanicalPlaceholder(),
              );
              final heading = Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: style.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              );
              final chevron = onOpen == null
                  ? null
                  : Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: palette.scheme.onSurfaceVariant,
                    );
              final about = stackTitle
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        artwork,
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(child: heading),
                            ?chevron,
                          ],
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        artwork,
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              heading,
                              if (!compact) ...[
                                const SizedBox(height: 3),
                                ...meta,
                              ],
                            ],
                          ),
                        ),
                        ?chevron,
                      ],
                    );
              final open = onOpen == null
                  ? about
                  : PrismPress(onTap: onOpen, child: about);
              final playLabel = onPlay == null ? null : _playLabel(context);
              final play = playLabel == null
                  ? null
                  : Tooltip(
                      message: playLabel,
                      excludeFromSemantics: true,
                      child: IconButton.filledTonal(
                        onPressed: onPlay,
                        icon: Icon(
                          Icons.play_arrow_rounded,
                          semanticLabel: playLabel,
                        ),
                      ),
                    );
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (stackPlay || play == null)
                    open
                  else
                    Row(
                      children: [
                        Expanded(child: open),
                        play,
                      ],
                    ),
                  if (compact) ...[const SizedBox(height: 8), ...meta],
                  if (stackPlay)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: play,
                    ),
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
    final row = PrismPress(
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
                  // The surrounding press target already handles Space and
                  // Enter. Keep pointer activation on the checkbox itself.
                  ExcludeFocus(
                    child: Checkbox(
                      value: selected,
                      onChanged: onTap == null ? null : (_) => onTap!(),
                    ),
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
    return selected == null ? row : MergeSemantics(child: row);
  }
}
