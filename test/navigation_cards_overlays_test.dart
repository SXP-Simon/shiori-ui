import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _appShell(Widget child, {Size size = const Size(1024, 768)}) {
  return ShioriApp(
    themeMode: ShioriThemeMode.light,
    theme: ShioriThemeData(
      colorScheme: ShioriColorScheme.muchaGarden(),
      enableShaders: false,
    ),
    home: MediaQuery(
      data: MediaQueryData(size: size, disableAnimations: true),
      child: child,
    ),
  );
}

void main() {
  group('Navigation & Responsive Shell', () {
    testWidgets(
      'ShioriScaffold docks sidebar at >= 840px and shows bottom dock below 840px',
      (WidgetTester tester) async {
        Widget buildResponsive(double width) {
          return ShioriApp(
            themeMode: ShioriThemeMode.light,
            theme: ShioriThemeData(
              colorScheme: ShioriColorScheme.muchaGarden(),
              enableShaders: false,
            ),
            home: ShioriScaffold(
              appBar: const ShioriAppBar(
                titleText: 'Conservatory',
                ornateCartouche: true,
                frosted: false,
              ),
              sidebar: const ShioriSidebar(
                items: <ShioriSidebarItem>[
                  ShioriSidebarItem(
                    label: 'Gallery',
                    glyph: ShioriGlyphs.lily,
                    section: 'Index',
                  ),
                  ShioriSidebarItem(
                    label: 'Archive',
                    glyph: ShioriGlyphs.manuscriptScroll,
                  ),
                ],
              ),
              bottomDock: ShioriNavigationDock(
                currentIndex: 0,
                onChanged: (_) {},
                items: const <ShioriNavItem>[
                  ShioriNavItem(
                    label: 'Home',
                    glyph: ShioriGlyphs.conservatoryHome,
                  ),
                  ShioriNavItem(
                    label: 'Flora',
                    glyph: ShioriGlyphs.blossomRosette,
                  ),
                ],
              ),
              body: const Center(child: Text('Body Content')),
            ),
          );
        }

        // Desktop viewport >= 840px
        tester.view.physicalSize = const Size(1000, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(buildResponsive(1000));
        await tester.pumpAndSettle();

        expect(find.byType(ShioriSidebar), findsOneWidget);
        expect(find.byType(ShioriNavigationDock), findsNothing);
        expect(find.text('Body Content'), findsOneWidget);

        // Mobile viewport < 840px
        tester.view.physicalSize = const Size(520, 760);
        await tester.pumpWidget(buildResponsive(520));
        await tester.pumpAndSettle();

        expect(find.byType(ShioriSidebar), findsNothing);
        expect(find.byType(ShioriNavigationDock), findsOneWidget);
      },
    );

    testWidgets('ShioriTabs, ShioriTabView, and ShioriBreadcrumb handle taps', (
      WidgetTester tester,
    ) async {
      int tabIndex = 0;
      int breadcrumbTaps = 0;

      await tester.pumpWidget(
        _appShell(
          Padding(
            padding: const EdgeInsets.all(24),
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ShioriBreadcrumb(
                      items: <ShioriBreadcrumbItem>[
                        ShioriBreadcrumbItem(
                          label: 'Garden',
                          glyph: ShioriGlyphs.conservatoryHome,
                          onTap: () => breadcrumbTaps++,
                        ),
                        const ShioriBreadcrumbItem(label: 'Iris'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ShioriTabView(
                      selectedIndex: tabIndex,
                      onChanged: (int idx) => setState(() => tabIndex = idx),
                      tabs: const <ShioriTabItem>[
                        ShioriTabItem(label: 'Overview', glyph: ShioriGlyphs.lily),
                        ShioriTabItem(
                          label: 'Specimens',
                          glyph: ShioriGlyphs.ivyLeaf,
                        ),
                      ],
                      children: const <Widget>[
                        Text('Overview Pane'),
                        Text('Specimens Pane'),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Overview Pane'), findsOneWidget);
      await tester.tap(find.text('Garden'));
      await tester.pumpAndSettle();
      expect(breadcrumbTaps, equals(1));

      await tester.tap(find.text('Specimens'));
      await tester.pumpAndSettle();
      expect(tabIndex, equals(1));
      expect(find.text('Specimens Pane'), findsOneWidget);
    });
  });

  group('Cards, Data & Disclosure Widgets', () {
    testWidgets(
      'ShioriCard, ShioriExhibitionCard, ShioriCollapsibleSection, and ShioriAccordion interact cleanly',
      (WidgetTester tester) async {
        int cardTaps = 0;
        bool sectionOpen = false;
        int? lastAccordionIndex;

        await tester.pumpWidget(
          _appShell(
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ShioriCard(
                    hoverable: true,
                    cornerOrnaments: true,
                    onTap: () => cardTaps++,
                    header: const Text('Vine Card Header'),
                    footer: const Text('Vine Card Footer'),
                    child: const Text('Vine Card Body'),
                  ),
                  const SizedBox(height: 16),
                  const ShioriExhibitionCard(
                    title: 'Salon des Roses',
                    subtitle: 'Paris · 1900',
                    badgeText: 'Featured',
                    artworkHeight: 120,
                    body: Text('Poster exhibition description'),
                  ),
                  const SizedBox(height: 16),
                  ShioriCollapsibleSection(
                    title: 'Botanical Notes',
                    glyph: ShioriGlyphs.manuscriptScroll,
                    onExpansionChanged: (bool open) => sectionOpen = open,
                    child: const Text('Hidden Petal Text'),
                  ),
                  const SizedBox(height: 16),
                  ShioriAccordion(
                    onExpansionChanged: (int index, bool expanded) {
                      if (expanded) lastAccordionIndex = index;
                    },
                    items: const <ShioriAccordionItem>[
                      ShioriAccordionItem(
                        title: 'First Plate',
                        initiallyExpanded: true,
                        child: Text('Plate One Body'),
                      ),
                      ShioriAccordionItem(
                        title: 'Second Plate',
                        child: Text('Plate Two Body'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final TestGesture mouse = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.text('Vine Card Body')));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Vine Card Body'));
        await tester.pumpAndSettle();
        expect(cardTaps, equals(1));

        expect(find.text('Salon des Roses'), findsOneWidget);
        expect(find.text('Hidden Petal Text'), findsNothing);

        await tester.ensureVisible(find.text('Botanical Notes'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Botanical Notes'));
        await tester.pumpAndSettle();
        expect(sectionOpen, isTrue);
        expect(find.text('Hidden Petal Text'), findsOneWidget);

        expect(find.text('Plate One Body'), findsOneWidget);
        await tester.ensureVisible(find.text('Second Plate'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Second Plate'));
        await tester.pumpAndSettle();
        expect(lastAccordionIndex, equals(1));
        expect(find.text('Plate Two Body'), findsOneWidget);
      },
    );

    testWidgets(
      'ShioriGroupedList, ShioriListTile, ShioriChip, ShioriBadge, ShioriAvatar, Timeline, Chart, ProportionBar, and EmptyState render cleanly',
      (WidgetTester tester) async {
        bool chipSelected = false;
        int chipDeletes = 0;
        int tileTaps = 0;

        await tester.pumpWidget(
          _appShell(
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      ShioriGroupedList(
                        header: const Text('SPECIMEN LEDGER'),
                        footer: const Text('Pressed in summer'),
                        children: <Widget>[
                          ShioriListTile(
                            leadingGlyph: ShioriGlyphs.lily,
                            title: const Text('Iris Germanica'),
                            subtitle: const Text('Fleur-de-lis study'),
                            trailing: const ShioriBadge(
                              label: 'New',
                              variant: ShioriBadgeVariant.springBud,
                              leadingGlyph: ShioriGlyphs.sprout,
                            ),
                            onTap: () => tileTaps++,
                          ),
                          const ShioriListTile(
                            leading: ShioriAvatar(
                              initials: 'AM',
                              size: 42,
                              statusColor: ShioriGardenTokens.springShoot,
                            ),
                            title: Text('Alphonse Mucha'),
                            subtitle: Text('Pavilion curator'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        children: <Widget>[
                          ShioriChip(
                            label: 'Botanical',
                            leadingGlyph: ShioriGlyphs.ivyLeaf,
                            selected: chipSelected,
                            onSelected: (bool next) =>
                                setState(() => chipSelected = next),
                            onDeleted: () => chipDeletes++,
                          ),
                          const ShioriBadge(
                            label: '新芽初绽',
                            variant: ShioriBadgeVariant.springBud,
                            showDot: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const ShioriTimeline(
                        entries: <ShioriTimelineEntry>[
                          ShioriTimelineEntry(
                            timestamp: '1895',
                            title: 'Gismonda Poster',
                            status: ShioriTimelineStatus.completed,
                          ),
                          ShioriTimelineEntry(
                            timestamp: '1900',
                            title: 'Exposition Universelle',
                            status: ShioriTimelineStatus.active,
                          ),
                          ShioriTimelineEntry(
                            timestamp: '1910',
                            title: 'Slav Epic',
                            status: ShioriTimelineStatus.upcoming,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const ShioriBotanicalChart(
                        height: 180,
                        primaryLabel: 'Bloom Index',
                        secondaryLabel: 'Dewfall',
                        data: <ShioriChartPoint>[
                          ShioriChartPoint(label: 'Apr', value: 24),
                          ShioriChartPoint(label: 'May', value: 58),
                          ShioriChartPoint(label: 'Jun', value: 46),
                        ],
                        secondaryData: <ShioriChartPoint>[
                          ShioriChartPoint(label: 'Apr', value: 18),
                          ShioriChartPoint(label: 'May', value: 34),
                          ShioriChartPoint(label: 'Jun', value: 40),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const ShioriProportionBar(
                        segments: <ShioriProportionSegment>[
                          ShioriProportionSegment(label: 'Sage', value: 40),
                          ShioriProportionSegment(label: 'Gold', value: 35),
                          ShioriProportionSegment(label: 'Wisteria', value: 25),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const ShioriEmptyState(illustrationSize: 96),
                    ],
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Iris Germanica'));
        await tester.pumpAndSettle();
        expect(tileTaps, equals(1));

        await tester.tap(find.text('Botanical'));
        await tester.pumpAndSettle();
        expect(chipSelected, isTrue);

        await tester.tap(find.bySemanticsLabel('Close Botanical'));
        await tester.pumpAndSettle();
        expect(chipDeletes, equals(1));

        expect(find.text('Exposition Universelle'), findsOneWidget);
        expect(find.text('Nothing Pressed Here Yet'), findsOneWidget);
      },
    );
  });

  group('ShioriGlyphs catalog', () {
    test('contains 44 glyphs with non-empty finite combined paths', () {
      expect(ShioriGlyphs.all, hasLength(44));
      final Set<String> names = <String>{};

      for (final ShioriGlyph glyph in ShioriGlyphs.all) {
        expect(names.add(glyph.name), isTrue, reason: 'Duplicate ${glyph.name}');
        final Path path = glyph.buildCombinedPath();
        final Rect bounds = path.getBounds();
        expect(bounds.isEmpty, isFalse, reason: '${glyph.name} path is empty');
        expect(bounds.left.isFinite, isTrue);
        expect(bounds.top.isFinite, isTrue);
        expect(bounds.right.isFinite, isTrue);
        expect(bounds.bottom.isFinite, isTrue);
      }
    });

    testWidgets('all 44 glyphs render in ShioriGlyphIcon and ShioriAnimatedGlyph', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _appShell(
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final ShioriGlyph glyph in ShioriGlyphs.all)
                  ShioriGlyphIcon(glyph, size: 22),
                const ShioriAnimatedGlyph(ShioriGlyphs.lily, size: 32),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ShioriGlyphIcon), findsNWidgets(45));
      expect(find.byType(ShioriAnimatedGlyph), findsOneWidget);
    });
  });

  group('Overlays, Toast, Banner & Progress', () {
    testWidgets(
      'showShioriDialog, showShioriSideSheet, and showShioriPopover open and close',
      (WidgetTester tester) async {
        late BuildContext capturedContext;
        String? popoverResult;

        await tester.pumpWidget(
          _appShell(
            Builder(
              builder: (BuildContext context) {
                capturedContext = context;
                return const Center(child: Text('Overlay Host'));
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Dialog
        showShioriDialog<void>(
          context: capturedContext,
          builder: (BuildContext context) => ShioriDialog(
            title: 'Garden Notice',
            glyph: ShioriGlyphs.bellflower,
            content: const Text('Dialog Body'),
            actions: <Widget>[
              ShioriButton(
                label: 'Close Dialog',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Dialog Body'), findsOneWidget);
        await tester.tap(find.text('Close Dialog'));
        await tester.pumpAndSettle();
        expect(find.text('Dialog Body'), findsNothing);

        // Side Sheet
        showShioriSideSheet<void>(
          context: capturedContext,
          builder: (BuildContext context) => Padding(
            padding: const EdgeInsets.all(24),
            child: ShioriButton(
              label: 'Close Side',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Close Side'), findsOneWidget);
        await tester.tap(find.text('Close Side'));
        await tester.pumpAndSettle();
        expect(find.text('Close Side'), findsNothing);

        // Popover
        final Future<String?> future = showShioriPopover<String>(
          context: capturedContext,
          anchor: const Offset(200, 200),
          items: const <ShioriMenuItem<String>>[
            ShioriMenuItem<String>(label: 'Press Leaf', value: 'press'),
            ShioriMenuItem<String>.divider(),
            ShioriMenuItem<String>(label: 'Archive', value: 'archive'),
          ],
        );
        future.then((String? val) => popoverResult = val);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Press Leaf'));
        await tester.pumpAndSettle();
        expect(popoverResult, equals('press'));
      },
    );

    testWidgets(
      'showShioriSheet opens and closes',
      (WidgetTester tester) async {
        late BuildContext capturedContext;

        await tester.pumpWidget(
          _appShell(
            Builder(
              builder: (BuildContext context) {
                capturedContext = context;
                return const Center(child: Text('Sheet Host'));
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        showShioriSheet<void>(
          context: capturedContext,
          builder: (BuildContext context) => ShioriSheet(
            title: 'Pressed Leaf Sheet',
            child: ShioriButton(
              label: 'Dismiss Sheet',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Pressed Leaf Sheet'), findsOneWidget);
        await tester.tap(find.text('Dismiss Sheet'));
        await tester.pumpAndSettle();
        expect(find.text('Pressed Leaf Sheet'), findsNothing);
      },
    );

    testWidgets(
      'ShioriToast.show disposes cleanly and Banner/Progress/Spinner/Skeleton render without active timers',
      (WidgetTester tester) async {
        late BuildContext hostContext;

        await tester.pumpWidget(
          _appShell(
            Padding(
              padding: const EdgeInsets.all(24),
              child: Builder(
                builder: (BuildContext context) {
                  hostContext = context;
                  return const Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      ShioriBanner(
                        title: 'Vernal Equinox',
                        message: 'New specimens cataloged.',
                        variant: ShioriFeedbackVariant.success,
                      ),
                      SizedBox(height: 16),
                      ShioriVineProgress(
                        value: 0.64,
                        showPercent: true,
                        label: 'Herbarium Progress',
                      ),
                      SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          ShioriRosetteSpinner(animating: false),
                          SizedBox(width: 16),
                          ShioriSkeleton(
                            width: 180,
                            height: 24,
                            animating: false,
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Vernal Equinox'), findsOneWidget);
        expect(find.text('64%'), findsOneWidget);

        ShioriToast.show(
          hostContext,
          title: 'Specimen Saved',
          message: 'Filed in the iris folio.',
          variant: ShioriFeedbackVariant.gilded,
          duration: const Duration(milliseconds: 500),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Specimen Saved'), findsOneWidget);

        // Advance past duration + exit animation and confirm clean disposal.
        await tester.pumpAndSettle();
        expect(find.text('Specimen Saved'), findsNothing);
      },
    );
  });
}
