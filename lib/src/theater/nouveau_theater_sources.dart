import 'package:flutter/material.dart';

import '../primitives/nouveau_streaming_shimmer.dart';
import '../primitives/prism_kits.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_theater_chrome.dart';

/// Display data only. A tap uses the route once. Pinning is an independent,
/// explicit action and never a consequence of automatic failover.
@immutable
class NouveauTheaterSourceItem {
  const NouveauTheaterSourceItem({
    required this.label,
    required this.description,
    required this.icon,
    this.active = false,
    this.pinned = false,
    this.failed = false,
    this.onPlay,
    this.onPin,
    this.onPage,
  });

  final String label;
  final String description;
  final IconData icon;
  final bool active;
  final bool pinned;
  final bool failed;
  final VoidCallback? onPlay;
  final VoidCallback? onPin;
  final VoidCallback? onPage;
}

/// A scrollable, theme-aware playback source picker. [actions] contains the
/// icon, localized label and command for each quick action. The host owns
/// progress, playback, persistence and the optional [autoNext] switch.
class NouveauTheaterSourcePicker extends StatelessWidget {
  const NouveauTheaterSourcePicker({
    super.key,
    required this.title,
    required this.status,
    required this.items,
    required this.onClose,
    required this.openPageTooltip,
    required this.pinTooltip,
    required this.unpinTooltip,
    this.actions = const [],
    this.pinHint,
    this.pending = false,
    this.audioTracks,
    this.problems = const [],
    this.problemsTitle,
    this.autoNext,
  });

  final String title;
  final String status;
  final List<NouveauTheaterSourceItem> items;
  final VoidCallback onClose;
  final String openPageTooltip;
  final String pinTooltip;
  final String unpinTooltip;
  final List<(IconData, String, VoidCallback)> actions;
  final String? pinHint;
  final bool pending;
  final Widget? audioTracks;
  final List<String> problems;
  final String? problemsTitle;
  final ({
    String title,
    String? subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  })?
  autoNext;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final text = Theme.of(context).textTheme;
    return SafeArea(
      top: false,
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
        children: [
          Row(
            children: [
              if (pending)
                NouveauCinemaSpinner(
                  icon: Icons.radar_rounded,
                  size: 32,
                  color: palette.accentInk,
                )
              else
                const PrismGlyphBadge(icon: Icons.dns_rounded),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: text.titleLarge)),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            child: Text(
              status,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          if (pending) ...[
            const SizedBox(height: 10),
            const NouveauStreamingShimmer(
              width: double.infinity,
              height: 4,
              radius: 2,
            ),
          ],
          ?audioTracks,
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 2,
              children: [
                for (final (icon, label, onPressed) in actions)
                  TextButton.icon(
                    onPressed: onPressed,
                    icon: Icon(icon, size: 18),
                    label: Text(label),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      backgroundColor: palette.accentFill,
                      foregroundColor: palette.accentInk,
                    ),
                  ),
              ],
            ),
          ],
          if (items.isNotEmpty) ...[
            if (pinHint != null && items.any((item) => item.onPin != null)) ...[
              const SizedBox(height: 8),
              Text(
                pinHint!,
                style: text.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 8),
            for (final item in items)
              _SourceRow(
                item: item,
                pageTooltip: openPageTooltip,
                pinTooltip: item.pinned ? unpinTooltip : pinTooltip,
              ),
          ],
          if (problems.isNotEmpty) ...[
            const SizedBox(height: 6),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 12),
              title: Text(problemsTitle ?? status, style: text.titleSmall),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final problem in problems)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(problem, style: text.bodyMedium),
                    ),
                  ),
              ],
            ),
          ],
          if (autoNext case final toggle?) ...[
            const SizedBox(height: 6),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: toggle.value,
              onChanged: toggle.onChanged,
              title: Text(toggle.title, style: text.titleMedium),
              subtitle: toggle.subtitle == null ? null : Text(toggle.subtitle!),
            ),
          ],
        ],
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.item,
    required this.pageTooltip,
    required this.pinTooltip,
  });

  final NouveauTheaterSourceItem item;
  final String pageTooltip;
  final String pinTooltip;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final text = Theme.of(context).textTheme;
    final color = item.active ? palette.accentInk : scheme.onSurface;
    final labels = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: text.titleSmall?.copyWith(color: color),
        ),
        const SizedBox(height: 3),
        Text(
          item.description,
          style: text.bodySmall?.copyWith(
            color: item.failed && !item.active
                ? scheme.error
                : scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    final actions = <Widget>[
      if (item.onPage != null)
        IconButton(
          tooltip: pageTooltip,
          icon: const Icon(Icons.open_in_new_rounded, size: 20),
          onPressed: item.onPage,
        ),
      if (item.onPin != null)
        IconButton(
          tooltip: pinTooltip,
          icon: Icon(
            item.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
            size: 20,
            color: item.pinned ? palette.accentInk : scheme.onSurfaceVariant,
          ),
          onPressed: item.onPin,
        ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: item.active ? palette.accentFill : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: item.active ? palette.accentStroke : palette.hairline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          selected: item.active,
          child: InkWell(
            onTap: item.onPlay,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(13, 11, 6, 11),
              child: LayoutBuilder(
                builder: (context, box) {
                  final narrow =
                      box.maxWidth < 285 ||
                      MediaQuery.textScalerOf(context).scale(16) > 21;
                  return Row(
                    children: [
                      if (!narrow) ...[
                        PrismGlyphBadge(
                          icon: item.active
                              ? Icons.play_arrow_rounded
                              : item.icon,
                          color: item.active
                              ? palette.accentInk
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: narrow && actions.length > 1
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  labels,
                                  Wrap(children: actions),
                                ],
                              )
                            : labels,
                      ),
                      if (!narrow || actions.length == 1) ...actions,
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A compact source summary with optional progress and error treatment.
class NouveauTheaterSourceRow extends StatelessWidget {
  const NouveauTheaterSourceRow({
    super.key,
    required this.title,
    required this.status,
    required this.onTap,
    this.icon = Icons.dns_rounded,
    this.pending = false,
    this.failed = false,
  });

  final String title;
  final String status;
  final IconData icon;
  final VoidCallback onTap;
  final bool pending;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final text = Theme.of(context).textTheme;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              PrismGlyphBadge(icon: icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleSmall),
                    const SizedBox(height: 3),
                    Text(
                      status,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: failed
                            ? palette.scheme.error
                            : palette.accentInk,
                      ),
                    ),
                    if (pending) ...[
                      const SizedBox(height: 5),
                      const NouveauStreamingShimmer(height: 3, radius: 2),
                    ],
                  ],
                ),
              ),
              Icon(Icons.expand_more_rounded, color: palette.accentInk),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-width radio menu for embedded audio tracks. [fallbackLabel] represents
/// automatic selection when no explicit ID matches the current stream.
class NouveauTheaterAudioMenu<T> extends StatelessWidget {
  const NouveauTheaterAudioMenu({
    super.key,
    required this.title,
    required this.choices,
    required this.value,
    required this.onChanged,
    required this.fallbackLabel,
  });

  final String title;
  final Map<T, String> choices;
  final T value;
  final ValueChanged<T> onChanged;
  final String fallbackLabel;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: PopupMenuButton<T>(
      tooltip: title,
      enabled: choices.isNotEmpty,
      itemBuilder: (_) => [
        for (final choice in choices.entries)
          CheckedPopupMenuItem<T>(
            value: choice.key,
            checked: choice.key == value,
            child: Text(
              choice.value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onSelected: onChanged,
      child: ListTile(
        leading: const PrismGlyphBadge(icon: Icons.graphic_eq_rounded),
        title: Text(title),
        subtitle: Text(
          choices[value] ?? fallbackLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.expand_more_rounded),
      ),
    ),
  );
}
