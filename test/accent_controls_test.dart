import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  testWidgets('A segmented control fits a narrow settings pane on desktop', (
    tester,
  ) async {
    int? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildNouveauTheme(BotanicalPalette.iris, Brightness.dark),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              child: PrismListRow(
                title: '明暗模式',
                leading: const PrismGlyphBadge(icon: Icons.contrast_rounded),
                trailing: PrismSegmentedPill<int>(
                  selected: 0,
                  onChanged: (value) => selected = value,
                  options: const [
                    PillOption(value: 0, label: '跟随系统', icon: Icons.settings),
                    PillOption(value: 1, label: '浅色', icon: Icons.light_mode),
                    PillOption(value: 2, label: '深色', icon: Icons.dark_mode),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.byTooltip('浅色')).dy,
      greaterThan(tester.getBottomLeft(find.text('明暗模式')).dy),
    );
    await tester.tap(find.byTooltip('深色'));
    expect(selected, 2);
  });

  testWidgets('Open filters resize when text scales with motion disabled', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'Shiori');
    addTearDown(controller.dispose);
    var reset = false;
    for (final scale in [1.0, 2.2]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(
            BotanicalPalette.coralRose,
            Brightness.light,
          ),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: true,
                textScaler: TextScaler.linear(scale),
              ),
              child: Material(
                child: Center(
                  child: SizedBox(
                    width: 224,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NouveauSearchBar(
                          controller: controller,
                          showFilterButton: true,
                          filtersHighlighted: true,
                          activeFilterCount: 12,
                          onToggleFilters: () {},
                          trailingAction: NouveauGoldSpinActionButton(
                            icon: Icons.casino,
                            tooltip: '随机',
                            onTap: () {},
                          ),
                        ),
                        NouveauFilterPanel(
                          isOpen: true,
                          onReset: () => reset = true,
                          groups: [
                            NouveauFilterGroupData(
                              label: '题材',
                              options: const [
                                NouveauFilterOption(
                                  value: 'music',
                                  label: '音乐',
                                ),
                              ],
                              selectedValues: const {'music'},
                              onToggle: (_) {},
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Filters'), findsOneWidget);
    }
    await tester.tap(find.text('Reset filters'));
    expect(reset, isTrue);
  });

  testWidgets('Dock selection follows keyboard input in both directions', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      var index = 1;
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(direction),
          theme: buildNouveauTheme(BotanicalPalette.azure, Brightness.light),
          home: Scaffold(
            body: Directionality(
              textDirection: direction,
              child: Center(
                child: StatefulBuilder(
                  builder: (context, update) => PrismGlassDock(
                    selectedIndex: index,
                    onSelect: (i) => update(() => index = i),
                    labels: const ['首页', '探索'],
                    icons: const [Icons.home, Icons.explore],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(index, 0);
      final active = find.byTooltip('首页');
      final palette = tester.element(active).nouveau;
      expect(
        tester.widget<Icon>(find.byIcon(Icons.home)).color,
        palette.accentInk,
      );
      final backdrop = find.byWidgetPredicate((widget) {
        if (widget is! DecoratedBox) return false;
        final box = widget.decoration;
        return box is BoxDecoration &&
            box.gradient?.colors.contains(palette.accentFill) == true;
      });
      expect(tester.getCenter(backdrop), tester.getCenter(active));
      expect(tester.takeException(), isNull);
    }
  });
}
