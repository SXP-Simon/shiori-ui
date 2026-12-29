import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  testWidgets(
    'image search yields space to the clear button without remounting the field',
    (tester) async {
      final text = TextEditingController();
      addTearDown(text.dispose);
      final photo = find.byIcon(Icons.image_search_rounded);
      var opened = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(
            BotanicalPalette.coralRose,
            Brightness.light,
          ),
          home: Scaffold(
            body: SizedBox(
              width: 215,
              child: NouveauSearchBar(
                controller: text,
                leadingAction: IconButton(
                  icon: const Icon(Icons.image_search_rounded),
                  onPressed: () => opened = true,
                ),
                showFilterButton: true,
                onToggleFilters: () {},
                trailingAction: const NouveauGoldSpinActionButton(
                  icon: Icons.casino_rounded,
                  tooltip: 'Random',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(photo);
      expect(opened, isTrue);
      final input = find.byType(EditableText);
      final before = tester.state(input);
      await tester.enterText(input, 'Episode 6');
      await tester.pump();
      expect(photo, findsNothing);
      expect(tester.state(input), same(before));
      expect(tester.widget<EditableText>(input).focusNode.hasFocus, isTrue);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(photo, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Option keys anchor the whole slot through a selection change', (
    tester,
  ) async {
    final key = GlobalKey();
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, update) => PrismSegmentedPill<int>(
              compact: true,
              selected: selected,
              onChanged: (value) => update(() => selected = value),
              options: [
                const PillOption(value: 0, label: 'First'),
                PillOption(value: 1, key: key, icon: Icons.next_plan),
              ],
            ),
          ),
        ),
      ),
    );
    final slot = find.byKey(key);
    final before = tester.getRect(slot);
    expect(before.width, greaterThanOrEqualTo(kMinInteractiveDimension));
    expect(before.center, tester.getCenter(find.byIcon(Icons.next_plan)));
    await tester.tap(slot);
    await tester.pumpAndSettle();
    expect(selected, 1);
    expect(tester.getRect(slot), before);
  });

  testWidgets('Compact rows keep navigation icons inline and stack controls', (
    tester,
  ) async {
    for (final scale in [1.0, 1.5]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: const SizedBox(
                width: 280,
                child: Column(
                  children: [
                    PrismListRow(
                      title: 'Settings',
                      trailing: Icon(Icons.chevron_right_rounded),
                    ),
                    PrismListRow(title: 'Language', trailing: Text('English')),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final arrow = tester.getCenter(find.byIcon(Icons.chevron_right_rounded));
      expect(arrow.dy, closeTo(tester.getCenter(find.text('Settings')).dy, 1));
      expect(
        arrow.dx,
        greaterThan(tester.getTopRight(find.text('Settings')).dx),
      );
      expect(
        tester.getTopLeft(find.text('English')).dy,
        greaterThan(tester.getBottomLeft(find.text('Language')).dy),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('PrismListRow wraps both labels only when requested', (
    tester,
  ) async {
    const title = 'BOOK☆WALKER';
    const subtitle = 'Find editions and previews in the Japanese store';
    var taps = 0;
    for (final wrap in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
              child: SizedBox(
                width: 260,
                child: wrap
                    ? PrismListRow(
                        titleMaxLines: null,
                        subtitleMaxLines: null,
                        leading: const PrismGlyphBadge(
                          icon: Icons.storefront_outlined,
                        ),
                        title: title,
                        subtitle: subtitle,
                        trailing: const Icon(Icons.open_in_new_rounded),
                        onTap: () => taps++,
                      )
                    : const PrismListRow(
                        title: title,
                        subtitle: subtitle,
                        leading: PrismGlyphBadge(
                          icon: Icons.storefront_outlined,
                        ),
                        trailing: Icon(Icons.open_in_new_rounded),
                      ),
              ),
            ),
          ),
        ),
      );
      for (final label in [title, subtitle]) {
        final text = tester.renderObject<RenderParagraph>(find.text(label));
        expect(text.didExceedMaxLines, !wrap);
      }
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.text(subtitle));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('PrismListRow keepTrailingInline stays on the same line', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            child: PrismListRow(
              leading: PrismGlyphBadge(icon: Icons.star_rounded),
              title: 'AniList',
              subtitle: 'Connected',
              keepTrailingInline: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [Text('Active'), Icon(Icons.chevron_right_rounded)],
              ),
            ),
          ),
        ),
      ),
    );
    final arrow = tester.getCenter(find.byIcon(Icons.chevron_right_rounded));
    final title = tester.getCenter(find.text('AniList'));
    expect(arrow.dy, closeTo(title.dy, 12));
    expect(arrow.dx, greaterThan(tester.getTopRight(find.text('AniList')).dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'NouveauNoticeBanner keeps icon, wrapping message, and right action on one horizontal axis',
    (tester) async {
      var tapped = 0;
      for (final width in [360.0, 320.0, 280.0]) {
        for (final scale in [1.0, 1.6]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: buildNouveauTheme(
                BotanicalPalette.coralRose,
                Brightness.light,
              ),
              home: Scaffold(
                body: MediaQuery(
                  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                  child: Center(
                    child: SizedBox(
                      width: width,
                      child: NouveauNoticeBanner(
                        message: '无法连接 Bangumi，请检查网络后重试',
                        actionLabel: '查看',
                        onTap: () => tapped++,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          final iconCenter = tester.getCenter(
            find.byIcon(Icons.info_outline_rounded),
          );
          final actionCenter = tester.getCenter(find.text('查看'));
          final textRect = tester.getRect(find.text('无法连接 Bangumi，请检查网络后重试'));
          expect(actionCenter.dy, closeTo(iconCenter.dy, 2));
          expect(actionCenter.dx, greaterThan(textRect.right));
          expect(tester.takeException(), isNull);
        }
      }
      await tester.tap(find.text('查看'));
      expect(tapped, 1);
    },
  );

  testWidgets('PrismListRow keeps Switch inline on compact mobile widths', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.light),
        home: Scaffold(
          body: SizedBox(
            width: 320,
            child: PrismListRow(
              leading: const PrismGlyphBadge(icon: Icons.content_paste_rounded),
              title: '剪贴板链接直达',
              subtitle: '打开或切回 Shiori 时自动识别链接',
              trailing: Switch(value: true, onChanged: (_) {}),
            ),
          ),
        ),
      ),
    );
    final switchCenter = tester.getCenter(find.byType(Switch));
    final titleRect = tester.getRect(find.text('剪贴板链接直达'));
    expect(switchCenter.dx, greaterThan(titleRect.right));
    expect(
      switchCenter.dy,
      closeTo(tester.getCenter(find.byType(PrismGlyphBadge)).dy, 4),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Section toolbars wrap as a unit and keep every tab reachable', (
    tester,
  ) async {
    for (final (width, scale, chinese) in [
      (288.0, 1.3, false),
      (328.0, 1.3, true),
      (260.0, 2.0, true),
      (720.0, 1.0, false),
    ]) {
      final labels = chinese
          ? ['我的追番', '观看历史', '离线缓存']
          : ['Saved', 'History', 'Offline'];
      final title = chinese ? '书签匣' : 'Library';
      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(
            BotanicalPalette.coralRose,
            Brightness.light,
          ),
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: SizedBox(
                width: width,
                child: PrismSectionHeader(
                  title: title,
                  large: true,
                  trailing: PrismSegmentedPill<int>(
                    compact: true,
                    selected: selected,
                    onChanged: (i) => selected = i,
                    options: [
                      for (final (i, label) in labels.indexed)
                        PillOption(
                          value: i,
                          label: label,
                          icon: Icons.bookmark_rounded,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final heading = tester.getRect(find.text(title));
      final tabs = tester.getRect(find.byType(PrismSegmentedPill<int>));
      if (width < 400) {
        expect(tabs.top, greaterThan(heading.bottom));
      } else {
        expect(tabs.center.dy, closeTo(heading.center.dy, 1));
      }
      expect(tabs.right, lessThanOrEqualTo(width));
      for (final (i, label) in labels.indexed) {
        await tester.tap(find.text(label));
        expect(selected, i);
      }
    }
  });

  testWidgets(
    'PrismSectionHeader keeps compact trailing right-aligned inline',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.light),
          home: Scaffold(
            body: SizedBox(
              width: 320,
              child: PrismSectionHeader(
                icon: Icons.auto_stories_rounded,
                title: '正在热播的精选动画推荐',
                trailing: NouveauSectionLinkPill(label: '全部 →', onTap: () {}),
              ),
            ),
          ),
        ),
      );
      final iconCenter = tester.getCenter(
        find.byIcon(Icons.auto_stories_rounded),
      );
      final pillCenter = tester.getCenter(find.text('全部 →'));
      expect(pillCenter.dy, closeTo(iconCenter.dy, 16));
      expect(pillCenter.dx, greaterThan(220));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'NouveauAdaptiveShell switches between bottom horizontal and left vertical dock',
    (WidgetTester tester) async {
      var selected = 0;

      Widget buildApp() => MaterialApp(
        theme: buildNouveauTheme(BotanicalPalette.azure, Brightness.light),
        home: StatefulBuilder(
          builder: (context, setState) {
            return NouveauAdaptiveShell(
              selectedIndex: selected,
              onSelect: (index) => setState(() => selected = index),
              icons: const [
                Icons.auto_stories_rounded,
                Icons.schedule_rounded,
                Icons.explore_rounded,
                Icons.bookmark_rounded,
              ],
              labels: const ['首页', '放送表', '探索', '书签匣'],
              pages: const [
                Center(child: Text('PAGE_0')),
                Center(child: Text('PAGE_1')),
                Center(child: Text('PAGE_2')),
                Center(child: Text('PAGE_3')),
              ],
            );
          },
        ),
      );

      // Narrow mobile viewport
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildApp());
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        tester.widget<PrismGlassDock>(find.byType(PrismGlassDock)).vertical,
        isFalse,
      );

      await tester.tap(find.text('探索'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(selected, 2);

      // Wide desktop viewport
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpWidget(buildApp());
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        tester.widget<PrismGlassDock>(find.byType(PrismGlassDock)).vertical,
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'PrismSegmentedPill, PrismGroupedCard, PrismListRow, PlayingWaveBars work',
    (WidgetTester tester) async {
      var value = 'A';
      var rowTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(BotanicalPalette.iris, Brightness.dark),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  PrismGroupedCard(
                    header: PrismSectionHeader(
                      title: '设置分组',
                      icon: Icons.tune_rounded,
                      badge: '2',
                      trailing: NouveauSectionLinkPill(
                        label: '全部 →',
                        onTap: () {},
                      ),
                    ),
                    children: [
                      PrismListRow(
                        leading: const PrismGlyphBadge(
                          icon: Icons.palette_rounded,
                        ),
                        title: '切换选项',
                        subtitle: '分段胶囊控件',
                        trailing: PrismSegmentedPill<String>(
                          compact: true,
                          selected: value,
                          onChanged: (v) => value = v,
                          options: const [
                            PillOption(value: 'A', label: '全部'),
                            PillOption(value: 'B', label: '字幕'),
                          ],
                        ),
                        onTap: () => rowTapped = true,
                      ),
                      const PrismListRow(
                        leading: PlayingWaveBars(size: 14),
                        title: '正在播放指示器',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('字幕'));
      await tester.tap(find.text('切换选项'));
      await tester.pump(const Duration(milliseconds: 250));

      expect(value, 'B');
      expect(rowTapped, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'NouveauSearchBar, NouveauFilterPanel & NouveauDayPillStrip interact properly',
    (WidgetTester tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      var filtersOpen = true;
      var toggled = '';
      var resetCalled = false;
      var daySelected = 1;

      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(
            BotanicalPalette.coralRose,
            Brightness.light,
          ),
          home: StatefulBuilder(
            builder: (context, setState) {
              return Scaffold(
                body: Column(
                  children: [
                    NouveauSearchBar(
                      controller: controller,
                      showFilterButton: true,
                      filtersHighlighted: filtersOpen,
                      activeFilterCount: 1,
                      onToggleFilters: () =>
                          setState(() => filtersOpen = !filtersOpen),
                      trailingAction: NouveauGoldSpinActionButton(
                        icon: Icons.casino_rounded,
                        tooltip: '随机',
                        onTap: () {},
                      ),
                    ),
                    NouveauFilterPanel(
                      isOpen: filtersOpen,
                      groups: [
                        NouveauFilterGroupData(
                          label: '题材',
                          options: const [
                            NouveauFilterOption(
                              value: 'Fantasy',
                              label: 'Fantasy',
                            ),
                            NouveauFilterOption(value: 'Drama', label: 'Drama'),
                          ],
                          selectedValues: const {'Fantasy'},
                          onToggle: (v) => toggled = v,
                        ),
                      ],
                      onReset: () => resetCalled = true,
                    ),
                    NouveauDayPillStrip(
                      items: const [
                        NouveauDayPillItem(label: '昨天'),
                        NouveauDayPillItem(label: '今天', isToday: true),
                        NouveauDayPillItem(label: '明天'),
                      ],
                      selectedIndex: daySelected,
                      onSelect: (index) => setState(() => daySelected = index),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Drama'));
      await tester.tap(find.text('Reset filters'));
      await tester.tap(find.text('明天'));
      await tester.enterText(find.byType(TextField), 'Frieren');
      await tester.pump(const Duration(milliseconds: 200));

      expect(toggled, 'Drama');
      expect(resetCalled, isTrue);
      expect(daySelected, 2);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('5-tab NouveauAdaptiveShell fits 360x780 without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildNouveauTheme(BotanicalPalette.azure, Brightness.light),
        home: NouveauAdaptiveShell(
          selectedIndex: 0,
          onSelect: (_) {},
          icons: const [
            Icons.home_rounded,
            Icons.schedule_rounded,
            Icons.explore_rounded,
            Icons.bookmark_rounded,
            Icons.tune_rounded,
          ],
          labels: const ['首页', '放送表', '探索', '书签匣', '设置'],
          pages: const [
            SizedBox(),
            SizedBox(),
            SizedBox(),
            SizedBox(),
            SizedBox(),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(PrismGlassDock), findsOneWidget);
    expect(find.text('设置'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'NouveauSearchBar onClear does not fire onChanged and empty NouveauNetworkImage uses NouveauEmptyImageFrame',
    (WidgetTester tester) async {
      final controller = TextEditingController(text: 'frieren');
      addTearDown(controller.dispose);
      var clearCount = 0;
      var changeCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.dark),
          home: Scaffold(
            body: Column(
              children: [
                NouveauSearchBar(
                  controller: controller,
                  onClear: () => clearCount++,
                  onChanged: (_) => changeCount++,
                ),
                const SizedBox(
                  width: 80,
                  height: 120,
                  child: NouveauNetworkImage(url: ''),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(NouveauEmptyImageFrame), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(clearCount, 1);
      expect(changeCount, 0);
      expect(tester.takeException(), isNull);
    },
  );
}
