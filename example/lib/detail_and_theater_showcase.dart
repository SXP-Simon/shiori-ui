import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shiori_ui/shiori_ui.dart';

import 'sample_data.dart';

/// Showcase screen exercising NouveauDetailHeroHeader, NouveauSeasonStrip,
/// NouveauExpandableText, NouveauEpisodePillGrid, and NouveauTheaterWorkbench.
class ShowcaseDetailScreen extends StatefulWidget {
  const ShowcaseDetailScreen({
    super.key,
    required this.show,
    required this.useJapanese,
    required this.onToggleJapanese,
  });

  final SampleShow show;
  final bool useJapanese;
  final ValueChanged<bool> onToggleJapanese;

  @override
  State<ShowcaseDetailScreen> createState() => _ShowcaseDetailScreenState();
}

class _ShowcaseDetailScreenState extends State<ShowcaseDetailScreen> {
  late bool _useJapanese = widget.useJapanese;
  bool _bookmarked = true;
  int _season = 0;
  final _current = [4, 1, 1];
  final _watchedBySeason = <Set<int>>[
    {1, 2, 3, 4},
    {},
    {},
  ];
  final _seasons = [
    for (final length in [64, 12, 1])
      List<NouveauEpisodeItem>.generate(
        length,
        (index) => NouveauEpisodeItem(
          number: index + 1,
          title: 'Chapter ${index + 1}',
        ),
      ),
  ];
  int get _currentEpisode => _current[_season];
  Set<int> get _watched => _watchedBySeason[_season];
  List<NouveauEpisodeItem> get _episodes => _seasons[_season];
  String get _suffix => const ['', ' S2', ' · OVA'][_season];

  void _remember(int number) {
    setState(() {
      _current[_season] = number;
      _watched.add(number);
    });
  }

  void _openTheater(int episodeNumber) {
    _remember(episodeNumber);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShowcaseTheaterScreen(
          show: widget.show,
          seasonSuffix: _suffix,
          onEpisodeChanged: _remember,
          useJapanese: _useJapanese,
          initialEpisode: episodeNumber,
          episodes: _episodes,
          watchedEpisodes: Set<int>.from(_watched),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final show = widget.show;
    final palette = context.nouveau;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final hPad = constraints.maxWidth >= 820 ? 28.0 : 16.0;
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NouveauDetailHeroHeader(
                  title: show.titleFor(_useJapanese) + _suffix,
                  backdropPlaceholder: BotanicalPosterArt(
                    show: show,
                    landscape: true,
                  ),
                  posterPlaceholder: BotanicalPosterArt(show: show),
                  horizontalPadding: hPad,
                  factChips: [
                    show.year,
                    '★ ${show.score}',
                    if (show.subCount > 0) 'SUB ${show.subCount}',
                    if (show.dubCount > 0) 'DUB ${show.dubCount}',
                    show.status,
                  ],
                  primaryActionLabel: '继续观看 · EP $_currentEpisode',
                  onPrimaryAction: () => _openTheater(_currentEpisode),
                  onBack: () => Navigator.of(context).maybePop(),
                  actionTrailing: PrismSegmentedPill<bool>(
                    compact: true,
                    selected: _useJapanese,
                    onChanged: (value) {
                      setState(() => _useJapanese = value);
                      widget.onToggleJapanese(value);
                    },
                    options: const [
                      PillOption(value: false, label: 'EN'),
                      PillOption(value: true, label: '日本語'),
                    ],
                  ),
                  isBookmarked: _bookmarked,
                  onToggleBookmark: () =>
                      setState(() => _bookmarked = !_bookmarked),
                ),
                const SizedBox(height: 24),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: const PrismSectionHeader(
                            title: '观看顺序',
                            icon: Icons.layers_rounded,
                          ),
                        ),
                        const SizedBox(height: 12),
                        NouveauSeasonStrip(
                          horizontalPadding: hPad,
                          items: [
                            NouveauSeasonItem(
                              order: 1,
                              title: show.enTitle,
                              caption: show.year,
                              isCurrent: _season == 0,
                              placeholder: BotanicalPosterArt(show: show),
                            ),
                            NouveauSeasonItem(
                              order: 2,
                              isCurrent: _season == 1,
                              title: '${show.enTitle} S2',
                              caption: '2026',
                              placeholder: BotanicalPosterArt(
                                show:
                                    kSampleShows[(kSampleShows.indexOf(show) +
                                            1) %
                                        kSampleShows.length],
                              ),
                            ),
                            NouveauSeasonItem(
                              order: 3,
                              isCurrent: _season == 2,
                              title: 'OVA Special',
                              caption: 'OVA',
                              placeholder: BotanicalPosterArt(
                                show:
                                    kSampleShows[(kSampleShows.indexOf(show) +
                                            2) %
                                        kSampleShows.length],
                              ),
                            ),
                          ],
                          onSelect: (index) => setState(() => _season = index),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: hPad,
                            vertical: 20,
                          ),
                          child: const NouveauWaveDivider(blossom: true),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: const PrismSectionHeader(
                            title: '剧情简介',
                            icon: Icons.menu_book_rounded,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: NouveauExpandableText(text: show.synopsis),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: hPad,
                            vertical: 20,
                          ),
                          child: const NouveauWaveDivider(blossom: false),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: NouveauEpisodePillGrid(
                            key: ValueKey(_season),
                            episodes: _episodes,
                            currentEpisodeNumber: _currentEpisode,
                            watchedEpisodes: _watched,
                            onSelectEpisode: (ep) => _openTheater(ep.number),
                          ),
                        ),
                        const SizedBox(height: 48),
                      ],
                    ),
                  ),
                ),
                Divider(height: 1, color: palette.goldStroke),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Interactive theater chrome showcase (pure UI, zero media_kit plugin dependency).
class ShowcaseTheaterScreen extends StatefulWidget {
  const ShowcaseTheaterScreen({
    super.key,
    required this.show,
    required this.useJapanese,
    required this.initialEpisode,
    required this.episodes,
    required this.watchedEpisodes,
    this.seasonSuffix = '',
    this.onEpisodeChanged,
  });

  final SampleShow show;
  final bool useJapanese;
  final int initialEpisode;
  final List<NouveauEpisodeItem> episodes;
  final Set<int> watchedEpisodes;
  final String seasonSuffix;
  final ValueChanged<int>? onEpisodeChanged;

  @override
  State<ShowcaseTheaterScreen> createState() => _ShowcaseTheaterScreenState();
}

class _ShowcaseTheaterScreenState extends State<ShowcaseTheaterScreen> {
  late int _episode = widget.initialEpisode;
  late final Set<int> _watched = Set<int>.from(widget.watchedEpisodes);
  String _audio = 'SUB';
  String _route = '线路 A · HD';
  double _rate = 1.0;
  int _subtitleIndex = 0;
  bool _loading = false;
  bool _error = false;
  bool _sidebarOpen = true;
  bool _fullscreen = false;
  Timer? _playback;
  static const _duration = Duration(minutes: 24, seconds: 10);
  Duration _position = const Duration(minutes: 8, seconds: 42);

  static const List<NouveauCinemaSubtitleTrack> _subtitles = [
    NouveauCinemaSubtitleTrack(label: 'English [CC]', lang: 'en'),
    NouveauCinemaSubtitleTrack(label: '简体中文', lang: 'zh'),
    NouveauCinemaSubtitleTrack(label: '日本語', lang: 'ja'),
  ];

  Future<void> _openRouteSheet() async {
    final chosen = await showNouveauSelectOptionSheet<String>(
      context: context,
      title: '选择播放线路',
      selectedValue: _route,
      options: const [
        NouveauSelectOption(
          value: '线路 A · HD',
          label: 'Aurora Primary',
          tag: '原生 HLS',
          icon: Icons.hd_rounded,
        ),
        NouveauSelectOption(
          value: '线路 B · 嗅探',
          label: 'Prism Stream',
          tag: '智能嗅探',
          icon: Icons.radar_rounded,
        ),
        NouveauSelectOption(
          value: '线路 C · 网页',
          label: 'Fallback Embed',
          tag: '网页模式',
          icon: Icons.public_rounded,
        ),
      ],
    );
    if (chosen != null && mounted) {
      setState(() => _route = chosen);
    }
  }

  bool get _hasNext => _episode < widget.episodes.length;

  bool get _playing => _playback?.isActive ?? false;

  // Drive the offline preview with a clock instead of a media dependency.
  void _togglePlayback() => setState(() {
    if (_playing) {
      _playback!.cancel();
      return;
    }
    if (_position == _duration) _position = Duration.zero;
    const tick = Duration(seconds: 1);
    _playback = Timer.periodic(tick, (_) {
      if (!_loading && !_error) _seek(_position + tick * _rate);
    });
  });

  void _toggleFullscreen() => setState(() => _fullscreen = !_fullscreen);

  @override
  void dispose() {
    _playback?.cancel();
    super.dispose();
  }

  void _nextEpisode() {
    if (_hasNext) _selectEpisode(_episode + 1);
  }

  void _selectEpisode(int number) {
    if (number == _episode) return;
    setState(() {
      _episode = number;
      _watched.add(number);
      _position = Duration.zero;
    });
    widget.onEpisodeChanged?.call(number);
  }

  void _seek(Duration target) => setState(() {
    _position = target > _duration ? _duration : target;
    if (_position == _duration) _playback?.cancel();
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final title =
        widget.show.titleFor(widget.useJapanese) + widget.seasonSuffix;
    final style = NouveauCinemaControlsStyle.of(context);
    const breakpoint = 860.0;
    final viewport = MediaQuery.sizeOf(context);
    final hasSidebar =
        viewport.width >= breakpoint && viewport.width > viewport.height * .95;

    final stage = LayoutBuilder(
      builder: (context, box) {
        final layout = NouveauCinemaLayout(
          size: box.biggest,
          desktop: hasSidebar,
          safeArea: _fullscreen
              ? MediaQuery.paddingOf(context)
              : EdgeInsets.zero,
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            BotanicalPosterArt(show: widget.show, landscape: true),
            NouveauCinemaBars(
              visible: true,
              layout: layout,
              top: NouveauCinemaTopBar(
                title: '$title · EP $_episode',
                onBack: _fullscreen
                    ? _toggleFullscreen
                    : () => Navigator.of(context).maybePop(),
                trailing: [
                  if (_position < _duration)
                    NouveauCinemaSkipButton(
                      onTap: () =>
                          _seek(_position + const Duration(seconds: 85)),
                    ),
                  if (hasSidebar && !_fullscreen)
                    NouveauCinemaIconButton(
                      tooltip: _sidebarOpen ? '收起侧栏' : '展开侧栏',
                      icon: _sidebarOpen
                          ? Icons.view_sidebar_rounded
                          : Icons.view_sidebar_outlined,
                      iconSize: 20,
                      onPressed: () =>
                          setState(() => _sidebarOpen = !_sidebarOpen),
                    ),
                ],
              ),
              timeline: NouveauCinemaSeekBar(
                key: ValueKey(_episode),
                position: _position,
                duration: _duration,
                buffered: _position + const Duration(seconds: 45),
                onSeek: _seek,
                desktop: layout.desktop,
                height: layout.seekHeight,
              ),
              bottom: NouveauCinemaTransport(
                playPause: NouveauCinemaPlayPauseButton(
                  playing: _playing,
                  onPressed: _togglePlayback,
                ),
                next: _hasNext
                    ? NouveauCinemaNextButton(onPressed: _nextEpisode)
                    : null,
                position: NouveauCinemaPositionIndicator(
                  position: _position,
                  duration: _duration,
                  style: style,
                ),
                speed: NouveauCinemaSpeedPopupButton(
                  currentRate: _rate,
                  onSelected: (rate) => setState(() => _rate = rate),
                ),
                subtitles: NouveauCinemaSubtitlePopupButton(
                  tracks: _subtitles,
                  activeIndex: _subtitleIndex,
                  onSelected: (idx) => setState(() => _subtitleIndex = idx),
                ),
                fullscreen: NouveauCinemaFullscreenButton(
                  fullscreen: _fullscreen,
                  onPressed: _toggleFullscreen,
                ),
              ),
            ),
            if (_loading)
              const NouveauCinemaLoadingOverlay()
            else if (_error)
              NouveauCinemaRetryPill(
                onTap: () => setState(() => _error = false),
              ),
          ],
        );
      },
    );

    if (_fullscreen) {
      return PopScope<void>(
        canPop: false,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) _toggleFullscreen();
        },
        child: Scaffold(
          backgroundColor: NouveauColors.cinemaBackground,
          body: stage,
        ),
      );
    }

    final sidebar = SingleChildScrollView(
      key: const PageStorageKey('theater-console'),
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.paddingOf(context).bottom + 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleLarge?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 4),
          Text(
            '第 $_episode 集 · UI 剧场壳层预览',
            style: textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          NouveauTheaterConsoleCard(
            children: [
              NouveauTheaterConsoleRow(
                icon: Icons.graphic_eq_rounded,
                label: '音轨',
                trailing: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: PrismSegmentedPill<String>(
                    compact: true,
                    selected: _audio,
                    onChanged: (value) => setState(() => _audio = value),
                    options: const [
                      PillOption(value: 'SUB', label: 'SUB 原声'),
                      PillOption(value: 'DUB', label: 'DUB 配音'),
                    ],
                  ),
                ),
              ),
              NouveauTheaterConsoleRow(
                icon: Icons.dns_rounded,
                label: '播放线路',
                trailing: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.end,
                  children: [
                    NouveauTheaterRoutePill(
                      label: '$_route ▾',
                      onTap: _openRouteSheet,
                    ),
                    if (_hasNext)
                      NouveauTheaterPrimaryPill(
                        label: '下一集',
                        onTap: _nextEpisode,
                      ),
                  ],
                ),
              ),
              NouveauTheaterConsoleRow(
                icon: Icons.tune_rounded,
                label: '浮层状态',
                trailing: Wrap(
                  spacing: 6,
                  children: [
                    NouveauSelectablePill(
                      label: '加载中',
                      selected: _loading,
                      onTap: () => setState(() {
                        _loading = !_loading;
                        if (_loading) _error = false;
                      }),
                    ),
                    NouveauSelectablePill(
                      label: '重试态',
                      selected: _error,
                      onTap: () => setState(() {
                        _error = !_error;
                        if (_error) _loading = false;
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          NouveauEpisodePillGrid(
            episodes: widget.episodes,
            currentEpisodeNumber: _episode,
            watchedEpisodes: _watched,
            onSelectEpisode: (ep) => _selectEpisode(ep.number),
          ),
        ],
      ),
    );

    return NouveauTheaterWorkbench(
      landscapeBreakpoint: breakpoint,
      stage: stage,
      consoleSidebar: sidebar,
      sidebarOpen: _sidebarOpen,
      desktopBottomBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 16, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '第 $_episode 集',
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (_hasNext)
              NouveauTheaterPrimaryPill(label: '下一集', onTap: _nextEpisode),
          ],
        ),
      ),
    );
  }
}
