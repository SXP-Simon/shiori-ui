import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import '../primitives/nouveau_drag_scroll.dart';
import '../primitives/nouveau_streaming_shimmer.dart';
import '../primitives/prism_kits.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_theme.dart';

/// Data model for a single episode pill inside [NouveauEpisodePillGrid].
@immutable
class NouveauEpisodeItem {
  const NouveauEpisodeItem({
    required this.number,
    this.title = '',
    this.label,
    this.thumbnailUrl = '',
    this.subtitle = '',
    this.hasDub = false,
    this.data,
  });

  final int number;
  final String title;
  final String? label;

  /// Optional 16:9 still image URL for episode cards and sheets.
  final String thumbnailUrl;

  /// Optional secondary caption (such as airdate or duration).
  final String subtitle;

  /// Whether an English dub track is available for this episode.
  final bool hasDub;
  final Object? data;

  String get displayLabel =>
      (label != null && label!.trim().isNotEmpty) ? label!.trim() : '$number';

  /// Two-digit episode label used on compact thumbnail cards (e.g. `01`).
  String get paddedLabel => (label != null && label!.trim().isNotEmpty)
      ? label!.trim()
      : number.toString().padLeft(2, '0');
}

/// Episode picker with watched badge, sort toggle, range chunking, filter field,
/// responsive 4/6/12 pill grid, and 3-state pills (current / watched / unwatched).
/// Extracted from `AnimeDetailScreen._buildEpisodePicker`.
class NouveauEpisodePillGrid extends StatefulWidget {
  const NouveauEpisodePillGrid({
    super.key,
    required this.episodes,
    required this.onSelectEpisode,
    this.currentEpisodeNumber,
    this.watchedEpisodes = const <int>{},
    this.sectionTitle,
    this.sectionIcon = Icons.view_module_rounded,
    this.badgeText,
    this.ascendingLabel,
    this.descendingLabel,
    this.searchHint,
    this.rangeChunkSize = 50,
    this.enableSearchThreshold = 24,
    this.enableSearch = true,
    this.maxColumns = 12,
    this.initialDescending = false,
  });

  final List<NouveauEpisodeItem> episodes;
  final ValueChanged<NouveauEpisodeItem> onSelectEpisode;
  final int? currentEpisodeNumber;
  final Set<int> watchedEpisodes;
  final String? sectionTitle;
  final IconData sectionIcon;
  final String? badgeText;
  final String? ascendingLabel;
  final String? descendingLabel;
  final String? searchHint;
  final int rangeChunkSize;
  final int enableSearchThreshold;
  final bool enableSearch;
  final int maxColumns;
  final bool initialDescending;

  @override
  State<NouveauEpisodePillGrid> createState() => _NouveauEpisodePillGridState();
}

class _NouveauEpisodePillGridState extends State<NouveauEpisodePillGrid> {
  final TextEditingController _filterController = TextEditingController();
  late bool _descending = widget.initialDescending;
  int _selectedRangeIndex = 0;
  String _filter = '';

  @override
  void initState() {
    super.initState();
    _filterController.addListener(_onFilterChanged);
    _syncRangeToCurrentEpisode();
  }

  @override
  void didUpdateWidget(covariant NouveauEpisodePillGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentEpisodeNumber != oldWidget.currentEpisodeNumber ||
        (oldWidget.episodes.isEmpty && widget.episodes.isNotEmpty)) {
      _syncRangeToCurrentEpisode();
    }
  }

  void _syncRangeToCurrentEpisode() {
    final cur = widget.currentEpisodeNumber;
    if (cur == null || widget.episodes.length <= widget.rangeChunkSize) return;
    final ordered = _descending
        ? widget.episodes.reversed.toList()
        : widget.episodes;
    final idx = ordered.indexWhere((e) => e.number == cur);
    if (idx >= 0) {
      _selectedRangeIndex = idx ~/ widget.rangeChunkSize;
    }
  }

  void _onFilterChanged() {
    final next = _filterController.text.trim();
    if (next != _filter) {
      setState(() => _filter = next);
    }
  }

  @override
  void dispose() {
    _filterController.removeListener(_onFilterChanged);
    _filterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final textTheme = Theme.of(context).textTheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final scaler = MediaQuery.textScalerOf(context);

    final orderedEpisodes = _descending
        ? widget.episodes.reversed.toList()
        : widget.episodes;
    final showRanges = orderedEpisodes.length > widget.rangeChunkSize;
    final showFilter =
        widget.enableSearch &&
        orderedEpisodes.length > widget.enableSearchThreshold;
    final totalRanges = orderedEpisodes.isEmpty
        ? 1
        : (orderedEpisodes.length / widget.rangeChunkSize).ceil();
    final safeRange = _selectedRangeIndex.clamp(0, totalRanges - 1);

    final List<NouveauEpisodeItem> visibleEpisodes;
    if (_filter.isNotEmpty) {
      final q = _filter.toLowerCase();
      visibleEpisodes = orderedEpisodes.where((ep) {
        return ep.number.toString().contains(q) ||
            ep.displayLabel.toLowerCase().contains(q) ||
            ep.title.toLowerCase().contains(q);
      }).toList();
    } else if (showRanges) {
      final start = safeRange * widget.rangeChunkSize;
      final end = (start + widget.rangeChunkSize).clamp(
        0,
        orderedEpisodes.length,
      );
      visibleEpisodes = orderedEpisodes.sublist(start, end);
    } else {
      visibleEpisodes = orderedEpisodes;
    }

    final watchedCount = widget.watchedEpisodes.length;
    final resolvedBadge =
        widget.badgeText ??
        context.nouveauText(
          '已看 $watchedCount / ${widget.episodes.length} 集',
          '$watchedCount / ${widget.episodes.length} watched',
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PrismSectionHeader(
          title: widget.sectionTitle ?? context.nouveauText('选集列表', 'Episodes'),
          icon: widget.sectionIcon,
          badge: resolvedBadge,
          trailing: PrismPress(
            onTap: () => setState(() {
              _descending = !_descending;
              _selectedRangeIndex = 0;
            }),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: palette.hairline, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _descending
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
                    size: 14,
                    color: palette.accentInk,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _descending
                        ? widget.descendingLabel ??
                              context.nouveauText('倒序', 'Latest')
                        : widget.ascendingLabel ??
                              context.nouveauText('正序', 'First'),
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (showRanges) ...[
          SizedBox(
            height: (scaler.scale(12) * 1.4 + 18).clamp(36.0, double.infinity),
            child: NouveauDragScroll(
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: totalRanges,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final startEp =
                      orderedEpisodes[index * widget.rangeChunkSize].number;
                  final endIdx = ((index + 1) * widget.rangeChunkSize - 1)
                      .clamp(0, orderedEpisodes.length - 1);
                  final endEp = orderedEpisodes[endIdx].number;
                  final selected = index == safeRange && _filter.isEmpty;
                  return PrismPress(
                    selected: selected,
                    onTap: () {
                      if (_filter.isNotEmpty) {
                        _filterController.clear();
                      }
                      setState(() => _selectedRangeIndex = index);
                    },
                    borderRadius: BorderRadius.circular(999),
                    child: AnimatedContainer(
                      key: ValueKey(palette.brightness),
                      duration: disableMotion
                          ? Duration.zero
                          : NouveauMotion.quick,
                      curve: NouveauMotion.curve,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? palette.accentFill
                            : scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: selected
                              ? palette.accentStroke
                              : palette.hairline,
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '$startEp–$endEp',
                          style: textTheme.labelSmall?.copyWith(
                            color: selected
                                ? palette.accentInk
                                : scheme.onSurfaceVariant,
                            fontWeight: selected ? FontWeight.w700 : null,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (showFilter) ...[
          SizedBox(
            height: (scaler.scale(14) * 1.45 + 20).clamp(42.0, double.infinity),
            width: 240,
            child: TextField(
              controller: _filterController,
              keyboardType: TextInputType.text,
              style: textTheme.labelMedium,
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                hintText:
                    widget.searchHint ??
                    context.nouveauText(
                      '搜索集数或分集标题…',
                      'Search by number or title…',
                    ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 34,
                  minHeight: 34,
                ),
                suffixIcon: _filter.isEmpty
                    ? null
                    : GestureDetector(
                        onTap: _filterController.clear,
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                suffixIconConstraints: const BoxConstraints(
                  minWidth: 32,
                  minHeight: 32,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visibleEpisodes.length,
              gridDelegate: _episodeGrid(
                context,
                constraints.maxWidth,
                widget.maxColumns,
              ),
              itemBuilder: (context, idx) {
                final ep = visibleEpisodes[idx];
                final isCurrent = widget.currentEpisodeNumber == ep.number;
                final isWatched = widget.watchedEpisodes.contains(ep.number);

                final Color bg;
                final Color fg;
                final Color borderColor;
                if (isCurrent) {
                  bg = palette.accentHighlight;
                  fg = palette.accentInk;
                  borderColor = palette.accentStroke;
                } else if (isWatched) {
                  bg = palette.accentFill;
                  fg = palette.accentInk;
                  borderColor = palette.hairline;
                } else {
                  bg = scheme.surfaceContainerLow;
                  fg = scheme.onSurface;
                  borderColor = palette.hairline;
                }

                return PrismPress(
                  onTap: () => widget.onSelectEpisode(ep),
                  selected: isCurrent,
                  scaleDown: 0.94,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: borderColor,
                        width: isCurrent ? 1.2 : 1.0,
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isCurrent) ...[
                            PlayingWaveBars(color: fg, size: 11),
                            const SizedBox(width: 5),
                          ],
                          Text(
                            ep.displayLabel,
                            textAlign: TextAlign.center,
                            style: textTheme.labelMedium?.copyWith(
                              color: fg,
                              fontWeight: isCurrent
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

SliverGridDelegateWithFixedCrossAxisCount _episodeGrid(
  BuildContext context,
  double width,
  int maxColumns,
) {
  final columns = width >= 860 ? 12 : (width >= 520 ? 6 : 4);
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: columns > maxColumns ? maxColumns : columns,
    crossAxisSpacing: 10,
    mainAxisSpacing: 10,
    mainAxisExtent: (MediaQuery.textScalerOf(context).scale(14) * 1.4 + 18)
        .clamp(42.0, double.infinity),
  );
}

class NouveauEpisodeGridSkeleton extends StatelessWidget {
  const NouveauEpisodeGridSkeleton({super.key, this.maxColumns = 12});

  final int maxColumns;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final grid = _episodeGrid(context, constraints.maxWidth, maxColumns);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PrismSectionHeader(
            title: context.nouveauText('选集列表', 'Episodes'),
            icon: Icons.view_module_rounded,
            trailing: const NouveauStreamingShimmer(
              width: 72,
              height: 32,
              radius: 16,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            primary: false,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: grid,
            itemCount: grid.crossAxisCount * 2,
            itemBuilder: (_, _) => const NouveauStreamingShimmer(radius: 14),
          ),
        ],
      );
    },
  );
}
