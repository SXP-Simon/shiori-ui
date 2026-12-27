import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  testWidgets('sheet footer stays reachable while scrolling a long list', (
    tester,
  ) async {
    const action = Key('primary');
    Future<void> show(double height) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 320,
              height: height,
              child: NouveauGlassBottomSheet(
                title: 'Episodes',
                footer: FilledButton(
                  key: action,
                  onPressed: () {},
                  child: const Text('Save'),
                ),
                child: const SizedBox(
                  height: 800,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text('First'),
                  ),
                ),
              ),
            ),
          ),
          theme: buildNouveauTheme(
            BotanicalPalette.coralRose,
            Brightness.light,
          ),
        ),
      );
    }

    await show(360);
    final button = find.byKey(action);
    final origin = tester.getCenter(button);
    expect(button.hitTestable(), findsOneWidget);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -320),
    );
    await tester.pumpAndSettle();
    expect(tester.getCenter(button), origin);
    expect(find.text('First').hitTestable(), findsNothing);
    await show(138);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    expect(button.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Detail backdrop and poster have independent crops', (
    tester,
  ) async {
    Future<void> check(NouveauDetailHeroHeader hero, Alignment focal) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: hero)),
          theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.light),
        ),
      );
      final art = tester
          .widgetList<NouveauNetworkImage>(
            find.descendant(
              of: find.byType(NouveauDetailHeroHeader),
              matching: find.byType(NouveauNetworkImage),
            ),
          )
          .toList();
      expect(art.first.alignment, focal);
      expect(art.last.alignment, Alignment.center);
    }

    await check(
      const NouveauDetailHeroHeader(title: 'Wide'),
      const Alignment(.34, 0),
    );
    await check(
      const NouveauDetailHeroHeader(
        title: 'Vertical',
        backdropAlignment: Alignment.topCenter,
      ),
      Alignment.topCenter,
    );
  });

  testWidgets(
    'Media cards, hero carousel, ranking rows, and vine timeline render cleanly',
    (WidgetTester tester) async {
      var dismissed = false;
      var watchedSlide = -1;
      var rankingTapped = false;
      var timelineTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.light),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  NouveauHeroSpotlightCarousel(
                    height: 280,
                    slides: const [
                      NouveauHeroSlide(
                        title: "Frieren: Beyond Journey's End",
                        badgeText: '精选推荐 · SUB 28 / DUB 28',
                        metaTokens: ['2023', '★ 9.1'],
                      ),
                      NouveauHeroSlide(
                        title: 'The Apothecary Diaries',
                        badgeText: '精选推荐 · SUB 24',
                      ),
                    ],
                    onWatch: (i) => watchedSlide = i,
                    onDetail: (_) {},
                  ),
                  const SizedBox(height: 16),
                  ResumeBackdropCard(
                    title: 'Frieren',
                    statusLabel: '续播 · EP 4 · 14:22',
                    progressRatio: 0.55,
                    onTap: () {},
                    onDismiss: () => dismissed = true,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 160,
                    child: NouveauPosterCard(
                      title: 'Mushishi',
                      subCount: 26,
                      dubCount: 12,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(height: 16),
                  NouveauRankingRowCard(
                    rank: 1,
                    title: 'Top Ranked Show',
                    tokens: const ['SUB 28', 'DUB 28'],
                    onTap: () => rankingTapped = true,
                  ),
                  const SizedBox(height: 8),
                  NouveauRankingRowCard(
                    rank: 4,
                    title: 'Fourth Ranked Show',
                    onTap: () {},
                  ),
                  const SizedBox(height: 16),
                  NouveauVineTimelineRow(
                    timeLabel: '22:30',
                    title: 'Now Airing Show',
                    episodeLabel: 'EP 12',
                    isCurrentSlot: true,
                    isFirst: true,
                    onTap: () => timelineTapped = true,
                  ),
                  NouveauVineTimelineRow(
                    timeLabel: '23:00',
                    title: 'Aired Show',
                    episodeLabel: 'EP 8',
                    isAired: true,
                    isLast: true,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('SUB 26'), findsOneWidget);
      expect(find.text('DUB 12'), findsOneWidget);
      expect(find.text('Up next'), findsOneWidget);
      expect(find.text('Aired'), findsOneWidget);
      expect(find.byIcon(Icons.workspace_premium_rounded), findsOneWidget);

      await tester.ensureVisible(find.text('Watch now'));
      await tester.tap(find.text('Watch now'));
      await tester.ensureVisible(find.byIcon(Icons.close_rounded));
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.ensureVisible(find.text('Top Ranked Show'));
      await tester.tap(find.text('Top Ranked Show'));
      await tester.ensureVisible(find.text('Now Airing Show'));
      await tester.tap(find.text('Now Airing Show'));
      await tester.pump(const Duration(milliseconds: 200));

      expect(watchedSlide, 0);
      expect(dismissed, isTrue);
      expect(rankingTapped, isTrue);
      expect(timelineTapped, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Detail widgets support arch header, season strip, expandable text & episode chunking',
    (WidgetTester tester) async {
      int? pickedEp;
      final episodes = List<NouveauEpisodeItem>.generate(
        60,
        (i) => NouveauEpisodeItem(number: i + 1, title: 'Episode ${i + 1}'),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(BotanicalPalette.iris, Brightness.light),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NouveauDetailHeroHeader(
                    title: "Frieren: Beyond Journey's End",
                    factChips: const ['2023', '★ 9.1'],
                    primaryActionLabel: '继续观看 · EP 4',
                    onPrimaryAction: () {},
                    onBack: () {},
                    isBookmarked: true,
                    onToggleBookmark: () {},
                  ),
                  const NouveauSeasonStrip(
                    items: [
                      NouveauSeasonItem(
                        order: 1,
                        title: 'S1',
                        caption: '2023',
                        isCurrent: true,
                      ),
                      NouveauSeasonItem(order: 2, title: 'S2', caption: '2026'),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: NouveauExpandableText(
                      text:
                          'Line one synopsis. Line two synopsis. Line three synopsis. Line four extra details.',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: NouveauEpisodePillGrid(
                      episodes: episodes,
                      currentEpisodeNumber: 4,
                      watchedEpisodes: const {1, 2, 3, 4},
                      onSelectEpisode: (ep) => pickedEp = ep.number,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.byType(NouveauArchFrame), findsOneWidget);
      expect(find.text('1–50'), findsOneWidget);
      expect(find.text('51–60'), findsOneWidget);
      expect(find.text('4 / 60 watched'), findsOneWidget);

      await tester.ensureVisible(find.text('Read more'));
      await tester.tap(find.text('Read more'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Show less'), findsOneWidget);

      await tester.ensureVisible(find.text('51–60'));
      await tester.tap(find.text('51–60'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.ensureVisible(find.text('55'));
      await tester.tap(find.text('55'));
      expect(pickedEp, 55);

      // Search episodes
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Episode 12');
      await tester.pump();
      expect(find.text('12'), findsOneWidget);
      expect(find.text('55'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Glass sheets, empty/skeleton states, and Theater workbench/HUD render cleanly',
    (WidgetTester tester) async {
      String? chosenRoute;
      double? chosenRate;
      int? chosenSub;

      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(BotanicalPalette.azure, Brightness.dark),
          home: Builder(
            builder: (context) => NouveauTheaterWorkbench(
              stage: Stack(
                fit: StackFit.expand,
                children: [
                  NouveauCinemaTopBar(title: 'EP 1', onBack: () {}),
                  const NouveauCinemaLoadingOverlay(),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 8,
                    child: Row(
                      children: [
                        const Spacer(),
                        NouveauCinemaSkipButton(onTap: () {}),
                        NouveauCinemaSpeedPopupButton(
                          currentRate: 1.0,
                          onSelected: (r) => chosenRate = r,
                        ),
                        NouveauCinemaSubtitlePopupButton(
                          tracks: const [
                            NouveauCinemaSubtitleTrack(
                              label: 'English',
                              lang: 'en',
                            ),
                          ],
                          activeIndex: -1,
                          onSelected: (i) => chosenSub = i,
                        ),
                        NouveauCinemaNextButton(onPressed: () {}),
                      ],
                    ),
                  ),
                ],
              ),
              consoleSidebar: ListView(
                children: [
                  NouveauTheaterConsoleCard(
                    children: [
                      NouveauTheaterConsoleRow(
                        icon: Icons.dns_rounded,
                        label: '线路',
                        trailing: NouveauTheaterRoutePill(
                          label: '选择线路',
                          onTap: () async {
                            chosenRoute =
                                await showNouveauSelectOptionSheet<String>(
                                  context: context,
                                  title: '选择播放线路',
                                  selectedValue: 'A',
                                  options: const [
                                    NouveauSelectOption(
                                      value: 'A',
                                      label: 'Primary',
                                      tag: 'HLS',
                                    ),
                                    NouveauSelectOption(
                                      value: 'B',
                                      label: 'Backup',
                                      tag: 'Web',
                                    ),
                                  ],
                                );
                          },
                        ),
                      ),
                      NouveauTheaterConsoleRow(
                        icon: Icons.edit_rounded,
                        label: '编辑',
                        trailing: NouveauTheaterPrimaryPill(
                          label: '打开弹层',
                          onTap: () {
                            showNouveauGlassBottomSheet<void>(
                              context: context,
                              title: '规则编辑',
                              child: const NouveauEditorSurface(
                                height: 80,
                                child: NouveauPillFieldSurface(
                                  child: SizedBox(),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const NouveauCrestEmptyState(
                    title: '暂无内容',
                    bottomPadding: 12,
                  ),
                  const NouveauHomeSkeleton(shrinkWrap: true),
                  const NouveauPosterGridSkeleton(shrinkWrap: true),
                  const NouveauTimelineSkeleton(itemCount: 2, shrinkWrap: true),
                ],
              ),
            ),
          ),
        ),
      );

      Future<void> pumpTransition() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
      }

      // Open speed popup and select 1.5x
      await tester.tap(find.text('1.0×'));
      await pumpTransition();
      await tester.tap(find.text('1.5×'));
      await pumpTransition();
      expect(chosenRate, 1.5);

      // Open subtitle popup and select English
      await tester.tap(find.byIcon(Icons.closed_caption_off_rounded));
      await pumpTransition();
      await tester.tap(find.text('English'));
      await pumpTransition();
      expect(chosenSub, 0);

      // Open select option sheet and pick Backup
      await tester.tap(find.text('选择线路'));
      await pumpTransition();
      await tester.tap(find.text('Backup'));
      await pumpTransition();
      expect(chosenRoute, 'B');

      // Open glass bottom sheet
      await tester.tap(find.text('打开弹层'));
      await pumpTransition();
      expect(find.text('规则编辑'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Detail actionTrailing, episode range auto-sync & 4/6/12 grid, and Theater desktop/portrait extras work',
    (WidgetTester tester) async {
      final episodes = List<NouveauEpisodeItem>.generate(
        60,
        (i) => NouveauEpisodeItem(number: i + 1, title: 'EP ${i + 1}'),
      );

      // Verify 4 / 6 / 12 columns and auto-sync to range 51-60 when currentEpisodeNumber is 55
      for (final (width, expectedCols) in const [
        (360.0, 4),
        (600.0, 6),
        (920.0, 12),
      ]) {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          MaterialApp(
            theme: buildNouveauTheme(
              BotanicalPalette.celadon,
              Brightness.light,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    NouveauDetailHeroHeader(
                      title: 'Frieren',
                      factChips: const ['2023'],
                      primaryActionLabel: '播放',
                      onPrimaryAction: () {},
                      actionTrailing: const Text('LANG_TOGGLE'),
                      onBack: () {},
                      onToggleBookmark: () {},
                    ),
                    NouveauEpisodePillGrid(
                      episodes: episodes,
                      currentEpisodeNumber: 55,
                      watchedEpisodes: const {55},
                      onSelectEpisode: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.text('LANG_TOGGLE'), findsOneWidget);
        expect(find.text('55'), findsOneWidget);
        final grid = tester.widget<GridView>(find.byType(GridView));
        final delegate =
            grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
        expect(delegate.crossAxisCount, expectedCols);
        expect(tester.takeException(), isNull);
      }

      // Verify portraitConsole on narrow viewport and desktop bar + route pill variants on wide
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(BotanicalPalette.azure, Brightness.dark),
          home: NouveauTheaterWorkbench(
            stage: const Text('VIDEO_STAGE'),
            consoleSidebar: const Text('DESKTOP_SIDEBAR'),
            portraitConsole: const Text('PORTRAIT_CONSOLE'),
            desktopBottomBar: const NouveauTheaterDesktopBar(
              title: 'Frieren',
              subtitle: '第 1 集',
              actions: [
                NouveauTheaterRoutePill(label: '线路', icon: Icons.dns_rounded),
                NouveauTheaterRoutePill(label: '切回原生 HLS', goldAccent: true),
                NouveauTheaterRoutePill(
                  label: '收起选集',
                  icon: Icons.view_sidebar_rounded,
                  highlighted: true,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('PORTRAIT_CONSOLE'), findsOneWidget);
      expect(find.text('DESKTOP_SIDEBAR'), findsNothing);
      expect(find.text('VIDEO_STAGE'), findsOneWidget);

      tester.view.physicalSize = const Size(1280, 800);
      await tester.pump();
      expect(find.text('DESKTOP_SIDEBAR'), findsOneWidget);
      expect(find.text('PORTRAIT_CONSOLE'), findsNothing);
      expect(find.text('切回原生 HLS'), findsOneWidget);
      expect(find.text('收起选集'), findsOneWidget);
      expect(tester.takeException(), isNull);

      addTearDown(tester.view.reset);
    },
  );

  testWidgets(
    'Cinema HUD follows active palette accent and renders upgraded Animeko widgets',
    (WidgetTester tester) async {
      final azureAccent = NouveauPalette.of(
        BotanicalPalette.azure,
        Brightness.light,
      ).cinemaAccent;
      final celadonAccent = NouveauPalette.of(
        BotanicalPalette.celadon,
        Brightness.dark,
      ).cinemaAccent;
      expect(azureAccent, isNot(equals(celadonAccent)));
      expect(azureAccent, isNot(equals(NouveauColors.cinemaGold)));
      expect(celadonAccent, isNot(equals(NouveauColors.cinemaGold)));

      var skipTapped = false;
      var episodesTapped = false;
      var moreTapped = false;
      var infoClosed = false;

      tester.view.physicalSize = const Size(800, 450);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.dark),
          home: Builder(
            builder: (context) => Localizations.override(
              context: context,
              locale: const Locale('zh'),
              child: MediaQuery(
                data: const MediaQueryData(disableAnimations: true),
                child: Scaffold(
                  body: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 52,
                        child: NouveauCinemaTopBar(
                          title: '迷糊餐厅 第二季',
                          subtitle: '08 呜呼，妹妹',
                          clockText: '17:27',
                          onBack: () {},
                          trailing: [
                            NouveauCinemaSkipButton(
                              onTap: () => skipTapped = true,
                            ),
                            NouveauCinemaMoreButton(
                              active: true,
                              onTap: () => moreTapped = true,
                            ),
                          ],
                        ),
                      ),
                      const Center(
                        child: NouveauCinemaLoadingOverlay(label: '正在缓冲'),
                      ),
                      Positioned(
                        top: 60,
                        left: 12,
                        child: NouveauCinemaInfoOverlay(
                          title: '播放信息',
                          hint: '按 I 隐藏',
                          rows: const [
                            ('分辨率', '1920×1080'),
                            ('帧率', '23.98 fps'),
                          ],
                          onClose: () => infoClosed = true,
                        ),
                      ),
                      const Positioned(
                        bottom: 64,
                        left: 0,
                        right: 0,
                        child: NouveauCinemaGestureHud(
                          icon: Icons.volume_up_rounded,
                          value: 0.65,
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        right: 12,
                        child: NouveauCinemaEpisodesButton(
                          onTap: () => episodesTapped = true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('迷糊餐厅 第二季'), findsOneWidget);
      expect(find.text('08 呜呼，妹妹'), findsOneWidget);
      expect(find.text('17:27'), findsOneWidget);
      expect(find.text('85'), findsOneWidget);
      expect(find.text('正在缓冲'), findsOneWidget);
      expect(find.byType(NouveauCinemaSpinner), findsOneWidget);
      expect(find.text('播放信息'), findsOneWidget);
      expect(find.text('1920×1080'), findsOneWidget);
      expect(find.text('65%'), findsOneWidget);
      expect(find.text('选集'), findsOneWidget);

      await tester.tap(find.text('85'));
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.tap(find.text('选集'));
      await tester.tap(find.byIcon(Icons.close_rounded));
      expect(
        (skipTapped, moreTapped, episodesTapped, infoClosed),
        (true, true, true, true),
      );

      final spinnerIcon = tester.widget<Icon>(
        find.byIcon(Icons.movie_filter_rounded),
      );
      expect(spinnerIcon.color, celadonAccent);
      expect(tester.takeException(), isNull);
    },
  );
}
