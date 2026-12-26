import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _app(Widget child, {bool reduceMotion = false, double scale = 1}) =>
    MaterialApp(
      theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.light),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reduceMotion,
            textScaler: TextScaler.linear(scale),
          ),
          child: Material(child: child),
        ),
      ),
    );

const _slides = [
  NouveauHeroSlide(title: '第一张', badgeText: '精选推荐'),
  NouveauHeroSlide(title: '第二张'),
  NouveauHeroSlide(title: '第三张'),
  NouveauHeroSlide(title: '第四张'),
];

void main() {
  testWidgets('Signature scales as a unit and keeps one accessible name', (
    tester,
  ) async {
    for (final width in [96.0, 155.0, 220.0]) {
      await tester.pumpWidget(
        _app(
          Center(
            child: SizedBox(
              width: width,
              child: const Align(
                alignment: Alignment.centerLeft,
                child: ShioriWordmark(),
              ),
            ),
          ),
          scale: 2.0,
        ),
      );
      await tester.pumpAndSettle();
      final size = tester.getSize(find.byType(ShioriWordmark));
      expect(size.width, lessThanOrEqualTo(width));
      expect(size.aspectRatio, closeTo(155 / 40, .01));
      expect(find.bySemanticsLabel('Shiori 栞'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets(
    'A press target accepts keyboard activation and skips disabled siblings',
    (tester) async {
      var count = 0;
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              const PrismPress(child: Text('Unavailable')),
              PrismPress(
                onTap: () => count++,
                selected: true,
                child: const Text('Activate'),
              ),
            ],
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(count, 2);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Desktop carousel respects external initial page and wraps in one jump',
    (tester) async {
      final controller = PageController(initialPage: 3);
      addTearDown(controller.dispose);
      final visited = <int>[];
      int? watched;
      int? opened;
      await tester.pumpWidget(
        _app(
          Align(
            child: NouveauHeroSpotlightCarousel(
              controller: controller,
              slides: _slides,
              onWatch: (i) => watched = i,
              onDetail: (i) => opened = i,
              onPageChanged: visited.add,
            ),
          ),
        ),
      );
      expect(find.text('4 / 4'), findsOneWidget);
      await tester.tap(find.byTooltip('Next slide'));
      await tester.pumpAndSettle();
      expect(visited, [0]);
      await tester.tap(find.text('Watch now'));
      expect(watched, 0);
      expect(opened, isNull);
      await tester.tap(find.byTooltip('Previous slide'));
      await tester.pumpAndSettle();
      expect(visited, [0, 3]);
      await tester.tap(find.text('Details'));
      expect(opened, 3);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(controller.hasClients, isFalse);
    },
  );

  testWidgets(
    'Arrow keys, reduced motion and changing slide counts stay in sync',
    (tester) async {
      final controller = PageController();
      addTearDown(controller.dispose);
      Widget hero(int length) => _app(
        Align(
          child: NouveauHeroSpotlightCarousel(
            controller: controller,
            slides: _slides.take(length).toList(),
            onWatch: (_) {},
            onDetail: (_) {},
          ),
        ),
        reduceMotion: true,
      );
      await tester.pumpWidget(hero(4));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(controller.page, 1);
      expect(find.text('2 / 4'), findsOneWidget);
      await tester.pumpWidget(hero(1));
      await tester.pumpAndSettle();
      expect(controller.page, 0);
      expect(find.byTooltip('Next slide'), findsNothing);
      await tester.pumpWidget(hero(0));
      expect(find.byType(PageView), findsNothing);
    },
  );

  testWidgets(
    'Compact hero shows a portrait and keeps long bilingual actions reachable',
    (tester) async {
      var watched = false;
      await tester.pumpWidget(
        _app(
          Center(
            child: SizedBox(
              width: 288,
              child: NouveauHeroSpotlightCarousel(
                slides: const [
                  NouveauHeroSlide(
                    title: '春天的旅程 · The Long Journey Through Time and Space',
                    badgeText: '精选推荐 · SUB 1,111 / DUB 1,100',
                    subtitle: '沿着山路继续前行',
                    posterUrl: 'https://example.invalid/portrait',
                    backdropUrl: 'https://example.invalid/wide',
                  ),
                ],
                onWatch: (_) => watched = true,
                onDetail: (_) {},
              ),
            ),
          ),
          scale: 1.8,
        ),
      );
      final image = tester.widget<NouveauNetworkImage>(
        find.byType(NouveauNetworkImage),
      );
      expect(image.url, endsWith('/portrait'));
      expect(image.fallbackUrl, endsWith('/wide'));
      await tester.tap(find.text('Watch now'));
      expect(watched, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Drag long rows with a mouse without activating options', (
    tester,
  ) async {
    int? selected;
    await tester.pumpWidget(
      _app(
        Center(
          child: SizedBox(
            width: 320,
            child: NouveauLabeledFilterRow(
              label: '类型',
              children: List.generate(
                15,
                (i) => NouveauSelectablePill(
                  label: 'Option $i',
                  selected: false,
                  onTap: () => selected = i,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.drag(
      find.text('Option 1'),
      const Offset(-200, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.position.pixels, greaterThan(0));
    expect(selected, isNull);
  });

  testWidgets(
    'Switching layout keeps state, excludes focus and mutes hidden tabs',
    (tester) async {
      final field = FocusNode();
      addTearDown(field.dispose);
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      int index = 0;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => NouveauAdaptiveShell(
              selectedIndex: index,
              onSelect: (i) => setState(() => index = i),
              labels: const ['首页', '探索'],
              icons: const [Icons.home, Icons.search],
              railHeader: const ShioriWordmark(),
              railDecoration: const NouveauSprig(),
              pages: [
                TextField(focusNode: field),
                const Text('Explore'),
              ],
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'Keep this text');
      await tester.tap(find.text('探索'));
      await tester.pumpAndSettle();
      expect(field.hasFocus, isFalse);
      expect(field.canRequestFocus, isFalse);
      expect(
        TickerMode.getNotifier(
          tester.element(find.byType(TextField, skipOffstage: false)),
        ).value,
        isFalse,
      );
      for (final width in [900.0, 1200.0]) {
        tester.view.physicalSize = Size(width, 800);
        await tester.pumpAndSettle();
        final dock = tester.widget<PrismGlassDock>(find.byType(PrismGlassDock));
        expect(dock.vertical, isTrue);
        expect(dock.expanded, width >= 1100);
      }
      expect(find.byType(ShioriWordmark), findsOneWidget);
      expect(find.byType(NouveauSprig), findsOneWidget);
      await tester.tap(find.text('首页'));
      await tester.pumpAndSettle();
      expect(find.text('Keep this text'), findsOneWidget);
      expect(field.canRequestFocus, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Poster grids and long episode badges fit small displays with large text',
    (tester) async {
      const width = 280.0;
      await tester.pumpWidget(
        _app(
          Center(
            child: SizedBox(
              width: width,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Builder(
                      builder: (context) {
                        final layout = NouveauPosterLayout.of(context, width);
                        expect(layout.grid.crossAxisCount, 2);
                        return GridView.builder(
                          padding: EdgeInsets.symmetric(
                            horizontal: layout.padding,
                          ),
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: layout.grid,
                          itemCount: 2,
                          itemBuilder: (_, index) => NouveauPosterCard(
                            title: 'Long example title for card number $index',
                            subCount: 1000,
                            dubCount: 1000,
                            onTap: () {},
                          ),
                        );
                      },
                    ),
                    NouveauEpisodePillGrid(
                      episodes: List.generate(
                        1200,
                        (i) => NouveauEpisodeItem(number: i + 1),
                      ),
                      watchedEpisodes: List.generate(
                        1100,
                        (i) => i + 1,
                      ).toSet(),
                      currentEpisodeNumber: 1101,
                      onSelectEpisode: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          ),
          scale: 2,
          reduceMotion: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('1100 / 1200 watched'), findsOneWidget);
      expect(find.text('1101'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Loading content stops animating with reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const NouveauHomeSkeleton(header: ShioriWordmark()),
        reduceMotion: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ShioriWordmark), findsOneWidget);
    expect(find.byType(NouveauStreamingShimmer), findsWidgets);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
