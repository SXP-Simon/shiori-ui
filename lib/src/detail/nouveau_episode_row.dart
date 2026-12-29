import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';

/// A single episode with independently tappable details, playback and status.
///
/// [states] maps each allowed state to a localized name. [commands] are extra,
/// unchecked menu actions, such as marking a range. Give each action a unique
/// value outside the state keys. Omit [onPlay] for non-playable entries.
class NouveauEpisodeRow<T extends Object> extends StatelessWidget {
  const NouveauEpisodeRow({
    super.key,
    required this.label,
    required this.onOpen,
    required this.states,
    required this.selected,
    required this.statusIcon,
    required this.onSelected,
    this.title = '',
    this.metadata = '',
    this.commands = const {},
    this.highlighted = false,
    this.playLabel,
    this.onPlay,
  }) : assert(onPlay == null || playLabel != null);

  final String label;
  final String title;
  final String metadata;
  final VoidCallback onOpen;
  final Map<T, String> states;
  final Map<T, String> commands;
  final T selected;
  final IconData statusIcon;
  final bool highlighted;
  final ValueChanged<T> onSelected;
  final String? playLabel;
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) {
    assert(states.containsKey(selected));
    assert(!commands.keys.any(states.containsKey));
    final text = Theme.of(context).textTheme;
    final palette = context.nouveau;
    final summary = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: text.labelMedium?.copyWith(color: palette.accentInk),
        ),
        if (title.isNotEmpty)
          Text(
            title,
            style: text.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        if (metadata.isNotEmpty)
          Text(
            metadata,
            style: text.bodySmall?.copyWith(
              color: palette.scheme.onSurfaceVariant,
            ),
          ),
      ],
    );
    final controls = [
      if (onPlay != null)
        IconButton(
          onPressed: onPlay,
          icon: const Icon(Icons.play_circle_outline_rounded),
          tooltip: playLabel,
        ),
      PopupMenuButton<T>(
        tooltip: states[selected],
        icon: Icon(statusIcon, color: highlighted ? palette.accentInk : null),
        onSelected: onSelected,
        itemBuilder: (context) => [
          for (final state in states.entries)
            CheckedPopupMenuItem<T>(
              value: state.key,
              checked: selected == state.key,
              child: Text(state.value),
            ),
          for (final command in commands.entries)
            PopupMenuItem<T>(value: command.key, child: Text(command.value)),
        ],
      ),
    ];
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 4, 10),
          child: LayoutBuilder(
            builder: (context, bounds) {
              final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
              if (bounds.maxWidth <
                  controls.length * kMinInteractiveDimension + 108 * scale) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    summary,
                    Wrap(alignment: WrapAlignment.end, children: controls),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: summary),
                  ...controls,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Navigation strip for a selected episode with an explicit picker.
///
/// Set [onPrevious] or [onNext] to null at a boundary or a numbering gap.
/// The selected label is a live region. Use [spokenLabel] to expand
/// abbreviations when the label is read aloud.
class NouveauEpisodeSwitcher extends StatelessWidget {
  const NouveauEpisodeSwitcher({
    super.key,
    required this.label,
    required this.pickLabel,
    required this.previousLabel,
    required this.nextLabel,
    required this.onPick,
    this.spokenLabel,
    this.onPrevious,
    this.onNext,
    this.maxWidth = 420,
  }) : assert(maxWidth > 0);

  final String label;
  final String? spokenLabel;
  final String pickLabel;
  final String previousLabel;
  final String nextLabel;
  final VoidCallback onPick;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final previous = IconButton(
      tooltip: previousLabel,
      icon: const Icon(Icons.chevron_left_rounded),
      onPressed: onPrevious,
    );
    final next = IconButton(
      tooltip: nextLabel,
      icon: const Icon(Icons.chevron_right_rounded),
      onPressed: onNext,
    );
    final current = Semantics(
      liveRegion: true,
      child: Text(
        label,
        semanticsLabel: spokenLabel,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
    return Material(
      color: context.nouveau.scheme.surfaceContainerLow,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final labelWidth =
                    MediaQuery.textScalerOf(context).scale(14) * 5;
                final compact =
                    bounds.maxWidth <
                    2 * kMinInteractiveDimension + labelWidth + 66;
                final picker = Tooltip(
                  message: pickLabel,
                  child: compact
                      ? FilledButton.tonal(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: onPick,
                          child: current,
                        )
                      : FilledButton.tonalIcon(
                          onPressed: onPick,
                          icon: const Icon(Icons.view_module_rounded),
                          label: current,
                        ),
                );
                if (bounds.maxWidth <
                    2 * kMinInteractiveDimension + labelWidth + 16) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      picker,
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        children: [previous, next],
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    previous,
                    Expanded(child: picker),
                    next,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
