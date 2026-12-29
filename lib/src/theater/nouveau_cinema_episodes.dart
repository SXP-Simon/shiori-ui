import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../detail/nouveau_episode_pill_grid.dart';
import '../primitives/nouveau_drag_scroll.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_cinema_panel.dart';

/// A paged episode list for [showNouveauCinemaPanel]. [currentEpisodeNumber]
/// and [watchedEpisodes] refer to actual episode numbers, including gaps.
/// [onSelectIndex] receives an index in the original list, preserving distinct
/// entries even when their episode numbers coincide. The caller owns dismissal.
class NouveauCinemaEpisodeList extends StatefulWidget {
  const NouveauCinemaEpisodeList({
    super.key,
    required this.title,
    required this.episodes,
    required this.onSelectIndex,
    required this.onClose,
    this.currentEpisodeNumber,
    this.watchedEpisodes = const {},
    this.closeTooltip,
    this.watchedLabel,
    this.pageSize = 30,
  }) : assert(pageSize > 0);

  static const double drawerWidth = 380;

  final String title;
  final List<NouveauEpisodeItem> episodes;
  final ValueChanged<int> onSelectIndex;
  final VoidCallback onClose;
  final int? currentEpisodeNumber;
  final Set<int> watchedEpisodes;
  final String? closeTooltip;
  final String? watchedLabel;
  final int pageSize;

  @override
  State<NouveauCinemaEpisodeList> createState() =>
      _NouveauCinemaEpisodeListState();
}

class _NouveauCinemaEpisodeListState extends State<NouveauCinemaEpisodeList> {
  final _ranges = ScrollController(keepScrollOffset: false);
  final _list = ScrollController(keepScrollOffset: false);
  int get _pageSize => widget.pageSize;
  int _indexOfCurrent() => widget.episodes.indexWhere(
    (e) => e.number == widget.currentEpisodeNumber,
  );
  late int _current = _indexOfCurrent();
  late int _pageIndex = _current ~/ _pageSize;
  late double _rangeExtent;
  late double _episodeExtent;

  @override
  void didUpdateWidget(NouveauCinemaEpisodeList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final index = _indexOfCurrent();
    if (index != _current ||
        widget.currentEpisodeNumber != oldWidget.currentEpisodeNumber ||
        widget.pageSize != oldWidget.pageSize ||
        _pageIndex * _pageSize >= widget.episodes.length) {
      _current = index;
      _pageIndex = index ~/ _pageSize;
      _revealSelection();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scale = MediaQuery.textScalerOf(context);
    _rangeExtent = 60 + scale.scale(12) * 5;
    _episodeExtent = 32 + scale.scale(14) * 1.5;
    _revealSelection();
  }

  void _revealSelection() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      void center(ScrollController controller, int index, double extent) {
        if (!controller.hasClients) return;
        final position = controller.position;
        final target = (index + 0.5) * extent - position.viewportDimension / 2;
        controller.jumpTo(target.clamp(0.0, position.maxScrollExtent));
      }

      center(_ranges, _pageIndex, _rangeExtent);
      final index = _current - _pageIndex * _pageSize;
      center(
        _list,
        index >= 0 && index < _pageSize ? index : 0,
        _episodeExtent,
      );
    });
  }

  @override
  void dispose() {
    _ranges.dispose();
    _list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.nouveau.cinemaAccent;
    final total = widget.episodes.length;
    final pageCount = (total / _pageSize).ceil();
    final start = (_pageIndex * _pageSize).clamp(0, total);
    final end = (start + _pageSize).clamp(start, total);
    final slice = widget.episodes.sublist(start, end);

    return LayoutBuilder(
      builder: (context, box) {
        // In a short landscape panel keep the range strip and at least one
        // row reachable. Only shrink the header when it cannot otherwise fit.
        final rangeHeight = pageCount > 1
            ? math.min(
                30 + MediaQuery.textScalerOf(context).scale(12) * 1.5,
                box.maxHeight * .32,
              )
            : 0.0;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * .34),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: box.maxWidth,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 10, 10),
                    child: NouveauCinemaPanelHeader(
                      title: widget.title,
                      icon: Icons.playlist_play_rounded,
                      closeTooltip: widget.closeTooltip,
                      onClose: widget.onClose,
                    ),
                  ),
                ),
              ),
            ),
            if (pageCount > 1)
              SizedBox(
                height: rangeHeight,
                child: NouveauDragScroll(
                  child: ListView.builder(
                    controller: _ranges,
                    itemExtent: _rangeExtent,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: pageCount,
                    itemBuilder: (_, i) {
                      final first = i * _pageSize;
                      final last = (first + _pageSize - 1).clamp(
                        first,
                        total - 1,
                      );
                      final lo = widget.episodes[first].number;
                      final hi = widget.episodes[last].number;
                      final selected = i == _pageIndex;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          selected: selected,
                          showCheckmark: false,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              lo == hi ? '$lo' : '$lo–$hi',
                              style: TextStyle(
                                color: selected
                                    ? NouveauColors.cinemaBackground
                                    : Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          selectedColor: accent,
                          backgroundColor: NouveauColors.cinemaForeground
                              .withValues(alpha: 0.08),
                          side: BorderSide(
                            color: selected
                                ? accent
                                : NouveauColors.cinemaForeground.withValues(
                                    alpha: 0.14,
                                  ),
                          ),
                          onSelected: (_) {
                            setState(() => _pageIndex = i);
                            _revealSelection();
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            const SizedBox(height: 6),
            Flexible(
              child: ListView.builder(
                controller: _list,
                itemExtent: _episodeExtent,
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                itemCount: slice.length,
                itemBuilder: (_, index) {
                  final ep = slice[index];
                  final active = ep.number == widget.currentEpisodeNumber;
                  final watched = widget.watchedEpisodes.contains(ep.number);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Material(
                      color: active
                          ? accent.withValues(alpha: 0.18)
                          : NouveauColors.cinemaForeground.withValues(
                              alpha: 0.05,
                            ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: active
                              ? accent
                              : NouveauColors.cinemaForeground.withValues(
                                  alpha: 0.08,
                                ),
                          width: active ? 1.2 : 0.8,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Semantics(
                        selected: active,
                        button: true,
                        child: InkWell(
                          onTap: () => widget.onSelectIndex(start + index),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: _episodeExtent - 14,
                                  child: FittedBox(
                                    alignment: AlignmentDirectional.centerStart,
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      ep.label ??
                                          ep.number.toString().padLeft(2, '0'),
                                      style: TextStyle(
                                        color: active
                                            ? accent
                                            : watched
                                            ? Colors.white60
                                            : NouveauColors.cinemaForeground,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    ep.title.trim().isEmpty
                                        ? ep.displayLabel
                                        : ep.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: active
                                          ? accent
                                          : watched
                                          ? Colors.white70
                                          : NouveauColors.cinemaForeground,
                                      fontSize: 13,
                                      fontWeight: active
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      fontFamilyFallback: kNouveauCjkFallback,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (active)
                                  Icon(
                                    Icons.graphic_eq_rounded,
                                    color: accent,
                                    size: 18,
                                  )
                                else if (watched)
                                  Icon(
                                    Icons.check_circle_outline_rounded,
                                    semanticLabel: widget.watchedLabel,
                                    color: Colors.white38,
                                    size: 16,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
