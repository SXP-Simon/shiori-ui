import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shiori_ui/shiori_ui.dart';

import 'component_showcase.dart';
import 'detail_and_theater_showcase.dart';
import 'sample_data.dart';

void main() {
  runApp(const ShioriShowcaseApp());
}

class ShioriShowcaseApp extends StatefulWidget {
  const ShioriShowcaseApp({super.key});

  @override
  State<ShioriShowcaseApp> createState() => _ShioriShowcaseAppState();
}

class _ShioriShowcaseAppState extends State<ShioriShowcaseApp> {
  BotanicalPalette _palette = BotanicalPalette.defaultPalette;
  ThemeMode _themeMode = ThemeMode.light;
  bool _useJapanese = false;
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shiori UI Showcase',
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
      theme: buildNouveauTheme(_palette, Brightness.light),
      darkTheme: buildNouveauTheme(_palette, Brightness.dark),
      themeMode: _themeMode,
      themeAnimationDuration: NouveauMotion.organic,
      themeAnimationCurve: NouveauMotion.ease,
      home: _ShowcaseHomeShell(
        palette: _palette,
        themeMode: _themeMode,
        useJapanese: _useJapanese,
        tabIndex: _tabIndex,
        onSelectTab: (index) => setState(() => _tabIndex = index),
        onPaletteChanged: (p) => setState(() => _palette = p),
        onThemeModeChanged: (m) => setState(() => _themeMode = m),
        onJapaneseChanged: (jp) => setState(() => _useJapanese = jp),
      ),
    );
  }
}

class _ShowcaseHomeShell extends StatelessWidget {
  const _ShowcaseHomeShell({
    required this.palette,
    required this.themeMode,
    required this.useJapanese,
    required this.tabIndex,
    required this.onSelectTab,
    required this.onPaletteChanged,
    required this.onThemeModeChanged,
    required this.onJapaneseChanged,
  });

  final BotanicalPalette palette;
  final ThemeMode themeMode;
  final bool useJapanese;
  final int tabIndex;
  final ValueChanged<int> onSelectTab;
  final ValueChanged<BotanicalPalette> onPaletteChanged;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<bool> onJapaneseChanged;

  void _openDetail(BuildContext context, SampleShow show) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShowcaseDetailScreen(
          show: show,
          useJapanese: useJapanese,
          onToggleJapanese: onJapaneseChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return NouveauAdaptiveShell(
      railHeader: const ShioriWordmark(),
      railDecoration: const NouveauSprig(),
      selectedIndex: tabIndex,
      onSelect: onSelectTab,
      icons: const [
        Icons.auto_stories_rounded,
        Icons.schedule_rounded,
        Icons.explore_rounded,
        Icons.bookmark_rounded,
      ],
      labels: const ['首页', '放送表', '探索', '书签匣'],
      pages: [
        _HomeShowcaseTab(
          useJapanese: useJapanese,
          onOpenDetail: (show) => _openDetail(context, show),
          onOpenAllResume: () => onSelectTab(3),
        ),
        _ScheduleShowcaseTab(
          useJapanese: useJapanese,
          onOpenDetail: (show) => _openDetail(context, show),
        ),
        _DiscoverShowcaseTab(
          useJapanese: useJapanese,
          onOpenDetail: (show) => _openDetail(context, show),
        ),
        _ShelfShowcaseTab(
          onDiscover: () => onSelectTab(2),
          palette: palette,
          themeMode: themeMode,
          useJapanese: useJapanese,
          onPaletteChanged: onPaletteChanged,
          onThemeModeChanged: onThemeModeChanged,
          onJapaneseChanged: onJapaneseChanged,
          onOpenDetail: (show) => _openDetail(context, show),
        ),
      ],
    );
  }
}

class _HomeShowcaseTab extends StatefulWidget {
  const _HomeShowcaseTab({
    required this.useJapanese,
    required this.onOpenDetail,
    required this.onOpenAllResume,
  });

  final bool useJapanese;
  final ValueChanged<SampleShow> onOpenDetail;
  final VoidCallback onOpenAllResume;

  @override
  State<_HomeShowcaseTab> createState() => _HomeShowcaseTabState();
}

class _HomeShowcaseTabState extends State<_HomeShowcaseTab> {
  String _freshFilter = 'ALL';
  bool _topWeek = true;
  final List<SampleShow> _resumeShows = [
    kSampleShows[0],
    kSampleShows[1],
    kSampleShows[2],
  ];

  @override
  Widget build(BuildContext context) {
    final filteredFresh = kSampleShows.where((show) {
      if (_freshFilter == 'SUB') return show.subCount > 0;
      if (_freshFilter == 'DUB') return show.dubCount > 0;
      return true;
    }).toList();

    final rankedShows = _topWeek
        ? kSampleShows
        : kSampleShows.reversed.toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportWidth = constraints.maxWidth;
        final hPad = viewportWidth > 1208
            ? (viewportWidth - 1160) / 2
            : (viewportWidth >= 820 ? 24.0 : 16.0);
        final gridWidth = math.max(200.0, viewportWidth - hPad * 2);
        final cols = gridWidth < 520
            ? 2
            : gridWidth < 820
            ? 3
            : gridWidth < 1120
            ? 4
            : 5;
        const spacing = 14.0;
        final tileWidth = (gridWidth - (cols - 1) * spacing) / cols;
        final tileHeight = (tileWidth / 0.67) + 52.0;

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  hPad,
                  MediaQuery.paddingOf(context).top + 8,
                  hPad,
                  12,
                ),
                child: Row(
                  children: [
                    if (MediaQuery.sizeOf(context).width <
                        NouveauAdaptiveShell.railBreakpoint)
                      const Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: ShioriWordmark(),
                        ),
                      )
                    else
                      const Spacer(),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: NouveauButton(
                          size: NouveauControlSize.compact,
                          variant: NouveauButtonVariant.tonal,
                          label: const Text('组件体验'),
                          icon: const Icon(Icons.widgets_outlined),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ComponentShowcase(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: NouveauHeroSpotlightCarousel(
                  height: viewportWidth >= 820 ? 360 : 348,
                  slides: kSampleShows
                      .take(3)
                      .map(
                        (s) => NouveauHeroSlide(
                          title: s.titleFor(widget.useJapanese),
                          badgeText: s.badgeText,
                          placeholder: BotanicalPosterArt(
                            show: s,
                            landscape: true,
                          ),
                        ),
                      )
                      .toList(),
                  onWatch: (index) => widget.onOpenDetail(kSampleShows[index]),
                  onDetail: (index) => widget.onOpenDetail(kSampleShows[index]),
                ),
              ),
            ),
            if (_resumeShows.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 12),
                  child: PrismSectionHeader(
                    title: '继续观看',
                    icon: Icons.play_circle_outline_rounded,
                    badge: '${_resumeShows.length}',
                    trailing: NouveauSectionLinkPill(
                      label: '全部 →',
                      onTap: widget.onOpenAllResume,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 182,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    itemCount: _resumeShows.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final show = _resumeShows[index];
                      return ResumeBackdropCard(
                        title: show.titleFor(widget.useJapanese),
                        statusLabel: '续播 · EP ${index + 4} · 14:22',
                        progressRatio: 0.35 + index * 0.22,
                        placeholder: BotanicalPosterArt(
                          show: show,
                          landscape: true,
                        ),
                        onTap: () => widget.onOpenDetail(show),
                        onDismiss: () =>
                            setState(() => _resumeShows.removeAt(index)),
                      );
                    },
                  ),
                ),
              ),
            ],
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 16),
                child: const NouveauWaveDivider(blossom: true),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 14),
                child: PrismSectionHeader(
                  title: '最新更新',
                  icon: Icons.bolt_rounded,
                  trailing: PrismSegmentedPill<String>(
                    compact: true,
                    selected: _freshFilter,
                    onChanged: (value) => setState(() => _freshFilter = value),
                    options: const [
                      PillOption(value: 'ALL', label: '全部'),
                      PillOption(value: 'SUB', label: '字幕'),
                      PillOption(value: 'DUB', label: '配音'),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final show = filteredFresh[index];
                  return NouveauPosterCard(
                    title: show.titleFor(widget.useJapanese),
                    subCount: show.subCount,
                    dubCount: show.dubCount,
                    placeholder: BotanicalPosterArt(show: show),
                    onTap: () => widget.onOpenDetail(show),
                  );
                }, childCount: filteredFresh.length),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: 16,
                  mainAxisExtent: tileHeight,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 20),
                child: const NouveauWaveDivider(blossom: false),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 14),
                child: PrismSectionHeader(
                  title: '热度榜单',
                  icon: Icons.local_fire_department_rounded,
                  iconColor: NouveauColors.gold,
                  trailing: PrismSegmentedPill<bool>(
                    compact: true,
                    selected: _topWeek,
                    onChanged: (value) => setState(() => _topWeek = value),
                    options: const [
                      PillOption(value: true, label: '本周'),
                      PillOption(value: false, label: '总榜'),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              sliver: SliverList.separated(
                itemCount: rankedShows.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final show = rankedShows[index];
                  return NouveauRankingRowCard(
                    rank: index + 1,
                    title: show.titleFor(widget.useJapanese),
                    placeholder: BotanicalPosterArt(show: show),
                    tokens: [
                      if (show.subCount > 0) 'SUB ${show.subCount}',
                      if (show.dubCount > 0) 'DUB ${show.dubCount}',
                    ],
                    onTap: () => widget.onOpenDetail(show),
                  );
                },
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: NouveauAdaptiveShell.scrollPaddingOf(context),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ScheduleShowcaseTab extends StatefulWidget {
  const _ScheduleShowcaseTab({
    required this.useJapanese,
    required this.onOpenDetail,
  });

  final bool useJapanese;
  final ValueChanged<SampleShow> onOpenDetail;

  @override
  State<_ScheduleShowcaseTab> createState() => _ScheduleShowcaseTabState();
}

class _ScheduleShowcaseTabState extends State<_ScheduleShowcaseTab> {
  int _selectedDay = 1;
  bool _useJst = true;

  static const List<NouveauDayPillItem> _days = [
    NouveauDayPillItem(label: '昨天'),
    NouveauDayPillItem(label: '今天', isToday: true),
    NouveauDayPillItem(label: '明天'),
    NouveauDayPillItem(label: '周日'),
    NouveauDayPillItem(label: '周一'),
    NouveauDayPillItem(label: '周二'),
  ];

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, topInset + 14, 16, 10),
          child: PrismSectionHeader(
            title: '每日放送表',
            icon: Icons.schedule_rounded,
            trailing: PrismSegmentedPill<bool>(
              compact: true,
              selected: _useJst,
              onChanged: (value) => setState(() => _useJst = value),
              options: const [
                PillOption(value: true, label: '东京 JST'),
                PillOption(value: false, label: '本地'),
              ],
            ),
          ),
        ),
        NouveauDayPillStrip(
          items: _days,
          selectedIndex: _selectedDay,
          onSelect: (index) => setState(() => _selectedDay = index),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  NouveauAdaptiveShell.scrollPaddingOf(context),
                ),
                itemCount: kSampleShows.length,
                itemBuilder: (context, index) {
                  final show =
                      kSampleShows[(index + _selectedDay) %
                          kSampleShows.length];
                  final baseHour = (_useJst ? 20 : 19) + index;
                  final time =
                      '${(baseHour % 24).toString().padLeft(2, '0')}:30';
                  return NouveauVineTimelineRow(
                    timeLabel: time,
                    title: show.titleFor(widget.useJapanese),
                    episodeLabel: 'EP ${show.subCount}',
                    isCurrentSlot: index == 2,
                    isAired: index < 2,
                    isFirst: index == 0,
                    isLast: index == kSampleShows.length - 1,
                    placeholder: BotanicalPosterArt(show: show),
                    onTap: () => widget.onOpenDetail(show),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DiscoverShowcaseTab extends StatefulWidget {
  const _DiscoverShowcaseTab({
    required this.useJapanese,
    required this.onOpenDetail,
  });

  final bool useJapanese;
  final ValueChanged<SampleShow> onOpenDetail;

  @override
  State<_DiscoverShowcaseTab> createState() => _DiscoverShowcaseTabState();
}

class _DiscoverShowcaseTabState extends State<_DiscoverShowcaseTab>
    with SingleTickerProviderStateMixin {
  final TextEditingController _queryController = TextEditingController();
  late final AnimationController _diceController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  bool _filtersOpen = false;
  final Set<String> _selectedAudio = <String>{};
  final Set<String> _selectedGenres = <String>{};

  @override
  void dispose() {
    _queryController.dispose();
    _diceController.dispose();
    super.dispose();
  }

  int get _activeCount => _selectedAudio.length + _selectedGenres.length;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final query = _queryController.text.trim().toLowerCase();

    final matches = kSampleShows.where((show) {
      if (query.isNotEmpty) {
        final hit =
            show.enTitle.toLowerCase().contains(query) ||
            show.jpTitle.toLowerCase().contains(query) ||
            show.genres.any((g) => g.toLowerCase().contains(query));
        if (!hit) return false;
      }
      if (_selectedAudio.contains('DUB') && show.dubCount == 0) return false;
      if (_selectedGenres.isNotEmpty &&
          !_selectedGenres.every(show.genres.contains)) {
        return false;
      }
      return true;
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final hPad = constraints.maxWidth >= 820 ? 24.0 : 16.0;
        final cols = constraints.maxWidth < 520
            ? 2
            : constraints.maxWidth < 820
            ? 3
            : constraints.maxWidth < 1120
            ? 4
            : 5;

        return Column(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(hPad, topInset + 12, hPad, 10),
                  child: NouveauSearchBar(
                    controller: _queryController,
                    onChanged: (_) => setState(() {}),
                    showFilterButton: true,
                    filtersHighlighted: _filtersOpen || _activeCount > 0,
                    activeFilterCount: _activeCount,
                    onToggleFilters: () =>
                        setState(() => _filtersOpen = !_filtersOpen),
                    trailingAction: NouveauGoldSpinActionButton(
                      icon: Icons.casino_rounded,
                      tooltip: '随机漫游',
                      turns: _diceController,
                      onTap: () {
                        _diceController.forward(from: 0);
                        widget.onOpenDetail(kSampleShows.first);
                      },
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: NouveauFilterPanel(
                  isOpen: _filtersOpen,
                  horizontalPadding: hPad,
                  groups: [
                    NouveauFilterGroupData(
                      label: '音轨',
                      options: const [
                        NouveauFilterOption(value: 'SUB', label: 'SUB 字幕'),
                        NouveauFilterOption(value: 'DUB', label: 'DUB 配音'),
                      ],
                      selectedValues: _selectedAudio,
                      onToggle: (val) => setState(() {
                        if (!_selectedAudio.add(val)) {
                          _selectedAudio.remove(val);
                        }
                      }),
                    ),
                    NouveauFilterGroupData(
                      label: '题材',
                      options: const [
                        NouveauFilterOption(value: 'Fantasy', label: 'Fantasy'),
                        NouveauFilterOption(value: 'Drama', label: 'Drama'),
                        NouveauFilterOption(value: 'Mystery', label: 'Mystery'),
                        NouveauFilterOption(
                          value: 'Slice of Life',
                          label: 'Slice of Life',
                        ),
                      ],
                      selectedValues: _selectedGenres,
                      onToggle: (val) => setState(() {
                        if (!_selectedGenres.add(val)) {
                          _selectedGenres.remove(val);
                        }
                      }),
                    ),
                  ],
                  onReset: _activeCount > 0
                      ? () => setState(() {
                          _selectedAudio.clear();
                          _selectedGenres.clear();
                        })
                      : null,
                ),
              ),
            ),
            Expanded(
              child: matches.isEmpty
                  ? NouveauCrestEmptyState(
                      title: '没有匹配的番剧',
                      bottomPadding: NouveauAdaptiveShell.bottomInsetOf(
                        context,
                      ),
                      subtitle: '尝试清除搜索词或减少筛选条件',
                      actionLabel: '重置筛选',
                      actionIcon: Icons.restart_alt_rounded,
                      onAction: () => setState(() {
                        _queryController.clear();
                        _selectedAudio.clear();
                        _selectedGenres.clear();
                      }),
                    )
                  : Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: GridView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            hPad,
                            8,
                            hPad,
                            NouveauAdaptiveShell.scrollPaddingOf(context),
                          ),
                          itemCount: matches.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 16,
                                childAspectRatio: 0.56,
                              ),
                          itemBuilder: (context, index) {
                            final show = matches[index];
                            return NouveauPosterCard(
                              title: show.titleFor(widget.useJapanese),
                              subCount: show.subCount,
                              dubCount: show.dubCount,
                              placeholder: BotanicalPosterArt(show: show),
                              onTap: () => widget.onOpenDetail(show),
                            );
                          },
                        ),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _ShelfShowcaseTab extends StatefulWidget {
  const _ShelfShowcaseTab({
    required this.onDiscover,
    required this.palette,
    required this.themeMode,
    required this.useJapanese,
    required this.onPaletteChanged,
    required this.onThemeModeChanged,
    required this.onJapaneseChanged,
    required this.onOpenDetail,
  });

  final VoidCallback onDiscover;
  final BotanicalPalette palette;
  final ThemeMode themeMode;
  final bool useJapanese;
  final ValueChanged<BotanicalPalette> onPaletteChanged;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<bool> onJapaneseChanged;
  final ValueChanged<SampleShow> onOpenDetail;

  @override
  State<_ShelfShowcaseTab> createState() => _ShelfShowcaseTabState();
}

class _ShelfShowcaseTabState extends State<_ShelfShowcaseTab> {
  int _pane = 2;
  int _statePreview = 0;
  bool _offlinePreview = false;
  String _selectedRule = '内置源';
  final TextEditingController _editorController = TextEditingController(
    text: '{\n  "name": "Example Rule",\n  "baseURL": "https://example.org"\n}',
  );

  @override
  void dispose() {
    _editorController.dispose();
    super.dispose();
  }

  Future<void> _openEditorSheet() {
    return showNouveauGlassBottomSheet<void>(
      context: context,
      title: '规则编辑弹层 · 玻璃样式',
      titleIcon: Icons.extension_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          NouveauEditorSurface(
            height: 140,
            child: NouveauTextField(
              variant: NouveauFieldStyle.embedded,
              controller: _editorController,
              maxLines: null,
              expands: true,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontFamily: 'monospace',
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const NouveauPillFieldSurface(
            child: Row(
              children: [
                Icon(
                  Icons.science_rounded,
                  size: 18,
                  color: NouveauColors.gold,
                ),
                SizedBox(width: 8),
                Text('测试关键词 · Frieren'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: NouveauVineButton(
                  onPressed: () => Navigator.of(context).pop(),
                  label: '关闭',
                  secondary: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NouveauVineButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icons.check_rounded,
                  label: '保存规则',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openRouteSheet() async {
    final chosen = await showNouveauSelectOptionSheet<String>(
      context: context,
      title: '选择数据源',
      selectedValue: _selectedRule,
      options: const [
        NouveauSelectOption(
          value: '内置源',
          label: 'Aurora Built-in',
          tag: '默认',
          icon: Icons.auto_awesome_rounded,
        ),
        NouveauSelectOption(
          value: '自定义源 A',
          label: 'Community Rule A',
          tag: 'XPath',
          icon: Icons.extension_rounded,
        ),
      ],
    );
    if (chosen != null && mounted) {
      setState(() => _selectedRule = chosen);
    }
  }

  Widget _stateExamples() {
    final inset = NouveauAdaptiveShell.bottomInsetOf(context);
    Future<void> retry() async => setState(() => _offlinePreview = false);
    return NouveauRefreshIndicator(
      onRefresh: _statePreview == 0 ? retry : null,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Center(
                child: PrismSegmentedPill<int>(
                  compact: true,
                  selected: _statePreview,
                  onChanged: (value) => setState(() {
                    _statePreview = value;
                    _offlinePreview = false;
                  }),
                  options: const [
                    PillOption(value: 0, label: '空状态'),
                    PillOption(value: 1, label: '首页骨架'),
                    PillOption(value: 2, label: '网格骨架'),
                    PillOption(value: 3, label: '时间轴骨架'),
                  ],
                ),
              ),
            ),
          ),
          if (_statePreview == 0 && _offlinePreview)
            NouveauSliverRemainingSpace(
              horizontalPadding: 16,
              bottomPadding: inset,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: NouveauNoticeBanner(
                  icon: Icons.cloud_off_rounded,
                  message: '模拟加载失败，点按重试或下拉可返回空状态。',
                  actionLabel: '重试',
                  onTap: retry,
                ),
              ),
            )
          else if (_statePreview == 0)
            NouveauCrestEmptyState.sliver(
              title: '暂无追番收藏',
              subtitle: '在番剧详情页点击书签按钮即可加入',
              actionLabel: '前往探索',
              actionIcon: Icons.explore_rounded,
              bottomPadding: inset,
              onAction: widget.onDiscover,
              footer: NouveauButton(
                variant: NouveauButtonVariant.text,
                label: const Text('预览加载失败'),
                onPressed: () => setState(() => _offlinePreview = true),
              ),
            )
          else
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 20, 16, inset),
                child: switch (_statePreview) {
                  1 => const NouveauHomeSkeleton(shrinkWrap: true),
                  2 => const NouveauPosterGridSkeleton(shrinkWrap: true),
                  _ => const NouveauTimelineSkeleton(
                    itemCount: 4,
                    shrinkWrap: true,
                  ),
                },
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, topInset + 14, 16, 12),
          child: Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: PrismSegmentedPill<int>(
                selected: _pane,
                onChanged: (value) => setState(() => _pane = value),
                options: const [
                  PillOption(
                    value: 0,
                    icon: Icons.bookmark_rounded,
                    label: '我的追番',
                  ),
                  PillOption(
                    value: 1,
                    icon: Icons.layers_rounded,
                    label: '空态与骨架',
                  ),
                  PillOption(
                    value: 2,
                    icon: Icons.tune_rounded,
                    label: '偏好与弹层',
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _pane,
            children: [
              // Pane 0: Bookmarks / Ornament card preview
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      NouveauAdaptiveShell.scrollPaddingOf(context),
                    ),
                    children: [
                      NouveauVineCard(
                        child: Row(
                          children: [
                            const ShioriCrest(size: 64),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Shiori UI 组件库',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '本地体验书签、详情与剧场，支持切换主题和配色。',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      NouveauVineButton(
                                        onPressed: () => widget.onOpenDetail(
                                          kSampleShows.first,
                                        ),
                                        icon: Icons.play_arrow_rounded,
                                        label: '打开详情与剧场',
                                      ),
                                      NouveauVineButton(
                                        onPressed: _openEditorSheet,
                                        label: '预览玻璃弹层',
                                        secondary: true,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Pane 1: Empty states & skeletons
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: _stateExamples(),
                ),
              ),
              // Pane 2: Theme orbs, settings rows & modal sheet triggers
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      NouveauAdaptiveShell.scrollPaddingOf(context),
                    ),
                    children: [
                      PrismGroupedCard(
                        header: const PrismSectionHeader(
                          title: '外观与主题',
                          icon: Icons.palette_rounded,
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final kind in BotanicalPalette.values)
                                  Expanded(
                                    child: NouveauBotanicalOrb(
                                      label: kind.displayLabelZh,
                                      color: NouveauPalette.of(
                                        kind,
                                        Theme.of(context).brightness,
                                      ).swatchColor,
                                      selected: widget.palette == kind,
                                      onTap: () =>
                                          widget.onPaletteChanged(kind),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          PrismListRow(
                            leading: const PrismGlyphBadge(
                              icon: Icons.contrast_rounded,
                            ),
                            title: '明暗模式',
                            trailing: PrismSegmentedPill<ThemeMode>(
                              compact: true,
                              selected: widget.themeMode,
                              onChanged: widget.onThemeModeChanged,
                              options: const [
                                PillOption(
                                  value: ThemeMode.system,
                                  label: '跟随',
                                ),
                                PillOption(value: ThemeMode.light, label: '浅色'),
                                PillOption(value: ThemeMode.dark, label: '深色'),
                              ],
                            ),
                          ),
                          PrismListRow(
                            leading: const PrismGlyphBadge(
                              icon: Icons.translate_rounded,
                            ),
                            title: '番剧标题语言',
                            trailing: PrismSegmentedPill<bool>(
                              compact: true,
                              selected: widget.useJapanese,
                              onChanged: widget.onJapaneseChanged,
                              options: const [
                                PillOption(value: false, label: 'EN'),
                                PillOption(value: true, label: '日本語'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      PrismGroupedCard(
                        header: const PrismSectionHeader(
                          title: '玻璃弹层与列表行',
                          icon: Icons.extension_rounded,
                          iconColor: NouveauColors.gold,
                        ),
                        children: [
                          PrismListRow(
                            leading: const PrismGlyphBadge(
                              icon: Icons.edit_note_rounded,
                              color: NouveauColors.gold,
                            ),
                            title: '玻璃底部编辑弹层',
                            subtitle:
                                'NouveauGlassBottomSheet + NouveauEditorSurface',
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: _openEditorSheet,
                          ),
                          PrismListRow(
                            leading: const PrismGlyphBadge(
                              icon: Icons.dns_rounded,
                            ),
                            title: '玻璃选项选择弹层',
                            subtitle: '当前选中：$_selectedRule',
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: _openRouteSheet,
                          ),
                          PrismListRow(
                            leading: const PrismGlyphBadge(
                              icon: Icons.movie_outlined,
                            ),
                            title: '详情与剧场工作台',
                            subtitle: '慕夏拱门详情头、选集网格与响应式剧场壳层',
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () =>
                                widget.onOpenDetail(kSampleShows.first),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
