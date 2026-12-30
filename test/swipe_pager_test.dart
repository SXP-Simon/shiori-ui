import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

class _StatefulCounterPage extends StatefulWidget {
  const _StatefulCounterPage({required this.label});
  final String label;

  @override
  State<_StatefulCounterPage> createState() => _StatefulCounterPageState();
}

class _StatefulCounterPageState extends State<_StatefulCounterPage> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${widget.label}:$_count'),
        NouveauButton(
          onPressed: () => setState(() => _count++),
          label: Text('Inc ${widget.label}'),
        ),
      ],
    ),
  );
}

void main() {
  testWidgets(
    'NouveauSwipePager swipes between pages, syncs programmatic index, and preserves page state',
    (tester) async {
      var active = 0;
      late StateSetter outerSetState;

      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(
            BotanicalPalette.values.first,
            Brightness.light,
          ),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                outerSetState = setState;
                return NouveauSwipePager(
                  count: 3,
                  index: active,
                  haptics: false,
                  onIndexChanged: (next) => setState(() => active = next),
                  itemBuilder: (_, index) =>
                      _StatefulCounterPage(label: 'Page$index'),
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('Page0:0'), findsOneWidget);
      await tester.tap(find.text('Inc Page0'));
      await tester.pump();
      expect(find.text('Page0:1'), findsOneWidget);

      // Swipe left to page 1.
      await tester.fling(
        find.byType(NouveauSwipePager),
        const Offset(-400, 0),
        1200,
      );
      await tester.pumpAndSettle();
      expect(active, 1);
      expect(find.text('Page1:0'), findsOneWidget);

      // Programmatic jump to page 2 does not double-fire or lose page 0 state.
      outerSetState(() => active = 2);
      await tester.pumpAndSettle();
      expect(find.text('Page2:0'), findsOneWidget);

      // Jump back to page 0 -> state kept alive.
      outerSetState(() => active = 0);
      await tester.pumpAndSettle();
      expect(find.text('Page0:1'), findsOneWidget);
    },
  );

  testWidgets('NouveauSwipePager respects enabled: false', (tester) async {
    var active = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildNouveauTheme(
          BotanicalPalette.values.first,
          Brightness.dark,
        ),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => NouveauSwipePager(
              count: 2,
              index: active,
              enabled: false,
              haptics: false,
              onIndexChanged: (next) => setState(() => active = next),
              itemBuilder: (_, i) => Center(child: Text('Locked $i')),
            ),
          ),
        ),
      ),
    );
    await tester.fling(
      find.byType(NouveauSwipePager),
      const Offset(-400, 0),
      1200,
    );
    await tester.pumpAndSettle();
    expect(active, 0);
    expect(find.text('Locked 0'), findsOneWidget);
  });

  testWidgets(
    'NouveauAdaptiveShell invokes onReselect when active tab is tapped',
    (tester) async {
      var selected = 0;
      var reselected = -1;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(
            BotanicalPalette.values.first,
            Brightness.light,
          ),
          home: StatefulBuilder(
            builder: (context, setState) => NouveauAdaptiveShell(
              selectedIndex: selected,
              onSelect: (i) => setState(() => selected = i),
              onReselect: (i) => reselected = i,
              icons: const [Icons.home_rounded, Icons.schedule_rounded],
              labels: const ['Home', 'Schedule'],
              pages: const [
                Center(child: Text('Home body')),
                Center(child: Text('Schedule body')),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Home'));
      await tester.pump();
      expect(reselected, 0);

      await tester.tap(find.text('Schedule'));
      await tester.pump();
      expect(selected, 1);
      expect(reselected, 0);

      await tester.tap(find.text('Schedule'));
      await tester.pump();
      expect(reselected, 1);
    },
  );
}
