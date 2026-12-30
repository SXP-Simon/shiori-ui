import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _app(Widget child, {bool disableAnimations = false}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.coralRose, Brightness.light),
  builder: (context, w) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: disableAnimations),
    child: w!,
  ),
  home: Scaffold(body: child),
);

void main() {
  testWidgets(
    'NouveauSwipePager publishes continuous progress and syncs tabs & day strip',
    (tester) async {
      final controller = NouveauPagerController();
      addTearDown(controller.dispose);
      var current = 0;

      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                NouveauTabs<int>.underlined(
                  options: const {0: 'First', 1: 'Second', 2: 'Third'},
                  selected: current,
                  progress: controller,
                  onSelect: (v) => setState(() => current = v),
                ),
                NouveauDayPillStrip(
                  items: const [
                    NouveauDayPillItem(label: 'Mon', dateLabel: '1'),
                    NouveauDayPillItem(label: 'Tue', dateLabel: '2'),
                    NouveauDayPillItem(label: 'Wed', dateLabel: '3'),
                  ],
                  selectedIndex: current,
                  progress: controller,
                  onSelect: (v) => setState(() => current = v),
                ),
                Expanded(
                  child: NouveauSwipePager(
                    controller: controller,
                    count: 3,
                    index: current,
                    onIndexChanged: (v) => setState(() => current = v),
                    itemBuilder: (context, index) => Center(
                      child: Text('Page $index', key: ValueKey('p$index')),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Page 0'), findsOneWidget);
      expect(controller.value, closeTo(0.0, 0.01));

      // Drag halfway without releasing -> live continuous progress updates 1:1
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(NouveauSwipePager)),
        kind: PointerDeviceKind.touch,
      );
      await gesture.moveBy(const Offset(-160, 0));
      await tester.pump();
      expect(controller.value, greaterThan(0.15));
      expect(controller.value, lessThan(0.85));

      // Finish swipe to page 1
      await gesture.moveBy(const Offset(-260, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(current, 1);
      expect(controller.value, closeTo(1.0, 0.01));
      expect(find.text('Page 1'), findsOneWidget);

      // Programmatic distant jump (1 -> 0, then 0 -> 2) settles cleanly
      await tester.tap(find.text('Third'));
      await tester.pumpAndSettle();
      expect(current, 2);
      expect(controller.value, closeTo(2.0, 0.01));
      expect(find.text('Page 2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Nested NouveauSwipePager hands off edge drags to outer pager cleanly',
    (tester) async {
      var outer = 0;
      var inner = 0;
      final outerCtrl = NouveauPagerController();
      final innerCtrl = NouveauPagerController();
      addTearDown(outerCtrl.dispose);
      addTearDown(innerCtrl.dispose);

      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                PrismSegmentedPill<int>(
                  options: const [
                    PillOption(value: 0, label: 'Outer 0'),
                    PillOption(value: 1, label: 'Outer 1'),
                  ],
                  selected: outer,
                  progress: outerCtrl,
                  onChanged: (v) => setState(() => outer = v),
                ),
                Expanded(
                  child: NouveauSwipePager(
                    key: const ValueKey('outer-pager'),
                    controller: outerCtrl,
                    count: 2,
                    index: outer,
                    onIndexChanged: (v) => setState(() => outer = v),
                    itemBuilder: (context, outerIndex) {
                      if (outerIndex == 1) {
                        return const Center(child: Text('Outer Page 1'));
                      }
                      return NouveauSwipePager(
                        key: const ValueKey('inner-pager'),
                        controller: innerCtrl,
                        count: 2,
                        index: inner,
                        onIndexChanged: (v) => setState(() => inner = v),
                        itemBuilder: (context, innerIndex) =>
                            Center(child: Text('Inner $innerIndex')),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Swipe 1: inner 0 -> inner 1 (outer stays 0!)
      await tester.fling(
        find.byKey(const ValueKey('inner-pager')),
        const Offset(-280, 0),
        900,
      );
      await tester.pumpAndSettle();
      expect(inner, 1);
      expect(outer, 0);

      // Swipe 2 from inner's right edge (index 1 of 2): hands off to outer 0 -> 1!
      await tester.fling(
        find.byKey(const ValueKey('inner-pager')),
        const Offset(-280, 0),
        900,
      );
      await tester.pumpAndSettle();
      expect(outer, 1);
      expect(find.text('Outer Page 1'), findsOneWidget);

      // Swipe back right from outer 1 -> outer 0 (inner stays at 1!)
      await tester.fling(
        find.byKey(const ValueKey('outer-pager')),
        const Offset(280, 0),
        900,
      );
      await tester.pumpAndSettle();
      expect(outer, 0);
      expect(inner, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('NouveauSwipePager triggers onBoundarySwipe at outermost edges', (
    tester,
  ) async {
    final directions = <int>[];
    var current = 0;

    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => NouveauSwipePager(
            count: 2,
            index: current,
            onIndexChanged: (v) => setState(() => current = v),
            onBoundarySwipe: directions.add,
            itemBuilder: (_, i) => Center(child: Text('Day $i')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Drag right past left boundary (index 0)
    await tester.drag(find.byType(NouveauSwipePager), const Offset(140, 0));
    await tester.pumpAndSettle();
    expect(directions, [-1]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'NouveauAdaptiveShell invokes onReselect when active tab tapped',
    (tester) async {
      var selected = 0;
      final reselected = <int>[];

      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => NouveauAdaptiveShell(
              selectedIndex: selected,
              onSelect: (i) => setState(() => selected = i),
              onReselect: reselected.add,
              icons: const [Icons.home_rounded, Icons.bookmark_rounded],
              labels: const ['Home', 'Library'],
              pages: const [
                Center(child: Text('Home page')),
                Center(child: Text('Library page')),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.home_rounded));
      await tester.pump();
      expect(reselected, [0]);

      await tester.tap(find.byIcon(Icons.bookmark_rounded));
      await tester.pumpAndSettle();
      expect(selected, 1);
      expect(reselected, [0]);

      await tester.tap(find.byIcon(Icons.bookmark_rounded));
      await tester.pump();
      expect(reselected, [0, 1]);
    },
  );

  testWidgets('NouveauSensitiveMask veils content and reveals on tap', (
    tester,
  ) async {
    var masked = true;

    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => SizedBox(
            width: 140,
            height: 200,
            child: NouveauSensitiveMask(
              masked: masked,
              hint: 'Tap to reveal',
              onReveal: () => setState(() => masked = false),
              child: const ColoredBox(color: Colors.amber),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('R18'), findsOneWidget);
    expect(find.text('Tap to reveal'), findsOneWidget);

    await tester.tap(find.text('R18'));
    await tester.pumpAndSettle();

    expect(masked, isFalse);
    expect(find.text('R18'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
