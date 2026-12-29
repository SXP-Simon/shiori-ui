import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  testWidgets(
    'short headings use the available pane and preserve full semantics',
    (tester) async {
      Widget strip(double width) => MaterialApp(
        theme: buildNouveauTheme(BotanicalPalette.coralRose, Brightness.light),
        home: Scaffold(
          body: SizedBox(
            width: width,
            child: NouveauTabs<int>.headings(
              selected: 2,
              options: const {
                0: 'This season',
                1: 'This week',
                2: 'Latest updates',
              },
              shortLabels: const {0: 'Season', 1: 'Weekly', 2: 'Latest'},
              adaptToWidth: true,
              onSelect: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpWidget(strip(195));
      await tester.pumpAndSettle();
      expect(find.text('Latest').hitTestable(), findsOneWidget);
      expect(tester.getSemantics(find.text('Latest')).label, 'Latest updates');
      await tester.pumpWidget(strip(680));
      await tester.pumpAndSettle();
      expect(find.text('Latest updates'), findsOneWidget);
      expect(find.text('Latest'), findsNothing);
    },
  );

  testWidgets('heading tabs reveal selections and announce the full titles', (
    tester,
  ) async {
    var selected = 3;
    var calls = 0;
    var shortcuts = 0;
    Widget tabs(double width) => MaterialApp(
      theme: buildNouveauTheme(BotanicalPalette.coralRose, Brightness.dark),
      home: Scaffold(
        body: SizedBox(
          width: width,
          child: NouveauTabs<int>.headings(
            selected: selected,
            options: const {
              0: 'This season',
              1: 'This week',
              2: 'Latest updates',
              3: 'All time',
            },
            shortLabels: const {0: 'Season', 1: 'Weekly', 2: 'Latest'},
            onSelect: (value) {
              selected = value;
              calls++;
            },
            trailing: [
              IconButton(
                onPressed: () => shortcuts++,
                icon: const Icon(Icons.search),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(tabs(125));
    await tester.pumpAndSettle();
    expect(find.text('All time').hitTestable(), findsOneWidget);
    expect(find.text('Season').hitTestable(), findsNothing);
    await tester.tap(find.text('All time'));
    expect(calls, 0);
    await tester.pumpWidget(tabs(650));
    await tester.pumpAndSettle();
    expect(tester.getSemantics(find.text('Weekly')).label, 'This week');
    await tester.tap(find.text('Weekly'));
    await tester.tap(find.byIcon(Icons.search));
    expect(selected, 1);
    expect(calls, 1);
    expect(shortcuts, 1);
    expect(tester.takeException(), isNull);
  });
}
