import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _app(Widget child, {double width = 520, double scale = 1}) =>
    MaterialApp(
      theme: buildNouveauTheme(BotanicalPalette.iris, Brightness.dark),
      home: Scaffold(
        body: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: true,
            ),
            child: SingleChildScrollView(
              child: SizedBox(width: width, child: child),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets(
    'the cast rail keeps its height, keyboard order and distinct targets',
    (t) async {
      final opened = <String>[];
      const loading = NouveauCastRail.loading(
        header: Text('Cast'),
        itemCount: 2,
      );
      await t.pumpWidget(_app(loading, width: 350, scale: 1.9));
      final placeholder = t.getSize(find.byType(NouveauCastRail));
      expect(find.byType(PrismPress), findsNothing);
      final rail = NouveauCastRail(
        header: const Text('Cast'),
        itemCount: 2,
        itemBuilder: (context, i) => NouveauCastTile(
          primary: NouveauCredit(
            name: 'Role $i',
            caption: 'Director',
            onTap: () => opened.add('primary $i'),
          ),
          secondary: i == 0
              ? NouveauCredit(name: 'Actor', onTap: () => opened.add('actor'))
              : null,
        ),
      );
      await t.pumpWidget(_app(rail, width: 350, scale: 1.9));
      expect(t.getSize(find.byType(NouveauCastRail)), placeholder);
      await t.tap(find.text('Director'));
      await t.pumpAndSettle();
      expect(opened, ['primary 1']);
      for (var i = 0; i < 2; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
      }
      expect(opened, ['primary 1', 'primary 0', 'actor']);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'related credits reflow together and expose only available entries',
    (t) async {
      var choice = '';
      Widget card(bool empty) => NouveauCreditCard(
        primary: NouveauCredit(
          name: 'Work',
          caption: '2025',
          onTap: () => choice = 'work',
        ),
        secondary: empty
            ? const []
            : [
                NouveauCredit(
                  name: 'Character',
                  nativeName: '角色',
                  onTap: () => choice = 'character',
                ),
                NouveauCredit(name: 'Actor', onTap: () => choice = 'actor'),
              ],
        emptyLabel: 'No credits',
      );
      await t.pumpWidget(_app(card(false)));
      expect(find.byIcon(Icons.link_rounded), findsOneWidget);
      await t.tap(find.text('角色'));
      expect(choice, 'character');
      await t.tap(find.text('Actor'));
      expect(choice, 'actor');
      await t.pumpWidget(_app(card(false), width: 240, scale: 2));
      expect(find.byIcon(Icons.link_rounded), findsNothing);
      expect(
        t.getTopLeft(find.text('Character')).dy,
        greaterThan(t.getTopLeft(find.text('Work')).dy),
      );
      await t.pumpWidget(_app(card(true)));
      expect(find.text('No credits'), findsOneWidget);
      expect(find.text('Actor'), findsNothing);
      await t.tap(find.text('Work'));
      expect(choice, 'work');
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'distribution bars clamp invalid fractions without announcing invented percentages',
    (t) async {
      var opened = false;
      await t.pumpWidget(
        _app(
          Column(
            children: [
              NouveauDistributionRow(
                label: 'Adventure',
                secondaryLabel: '冒险',
                value: '415555',
                leading: const NouveauAvatar(name: 'A', size: 32),
                fraction: double.nan,
                onTap: () => opened = true,
              ),
              const NouveauDistributionRow(
                label: 'Drama',
                value: '10',
                fraction: -3,
              ),
              const NouveauDistributionRow(
                label: 'Mystery',
                value: '8',
                fraction: 3,
                dense: true,
              ),
            ],
          ),
          width: 210,
          scale: 2,
        ),
      );
      expect(
        t
            .widgetList<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .map((p) => p.value),
        [0.0, 0.0, 1.0],
      );
      expect(find.bySemanticsLabel('100%'), findsNothing);
      await t.tap(find.text('415555'));
      expect(opened, isTrue);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('legend entries without active items never consume bar width', (
    t,
  ) async {
    var chosen = false;
    await t.pumpWidget(
      _app(
        NouveauStatusLegend(
          segments: [
            NouveauStatusSegment(
              label: 'Paused · 0',
              value: 0,
              color: Colors.orange,
              onTap: () => chosen = true,
            ),
            const NouveauStatusSegment(
              label: 'Watching · 3',
              value: 3,
              color: Colors.green,
            ),
            const NouveauStatusSegment(
              label: 'Dropped · 1',
              value: 1,
              color: Colors.red,
            ),
          ],
        ),
        width: 240,
        scale: 2,
      ),
    );
    final bars = find.descendant(
      of: find.byType(ClipRRect),
      matching: find.byType(Expanded),
    );
    expect(bars, findsNWidgets(2));
    expect(t.getSize(bars.first).width, 180);
    expect(t.getSize(bars.last).width, 60);
    await t.tap(find.text('Paused · 0'));
    expect(chosen, isTrue);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'calendar groups civil dates while preserving original UTC and local keys',
    (t) async {
      final leap = DateTime.utc(2024, 2, 29, 0, 30);
      final active = DateTime(2024, 5, 6, 22);
      final next = DateTime(2024, 5, 28, 17);
      DateTime? cursor = DateTime.utc(2024, 3, 7);
      DateTime? opened;
      await t.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, update) => NouveauActivityCalendar(
              days: {
                leap: 2,
                DateTime.utc(2024, 2, 29, 18): 5,
                DateTime(2024, 3, 2): 0,
                DateTime.utc(2024, 4, 18): -1,
                active: 1,
                next: 4,
              },
              selected: cursor,
              onSelected: (d) => update(() => cursor = d),
              actionBuilder: (context, date) => TextButton(
                onPressed: () => opened = date,
                child: const Text('Open day'),
              ),
            ),
          ),
          width: 260,
        ),
      );
      expect(find.text('May 2024'), findsOneWidget);
      expect(find.text('2 active days · 5 activities'), findsOneWidget);
      await t.tap(find.text('Open day'));
      expect(opened, same(next));
      await t.tap(find.text('6'));
      await t.pumpAndSettle();
      expect(cursor, same(active));
      expect(find.textContaining(' · 1 activity'), findsOneWidget);
      await t.tap(find.byTooltip('Previous active month'));
      await t.pumpAndSettle();
      expect(find.text('February 2024'), findsOneWidget);
      expect(find.text('1 active day · 7 activities'), findsOneWidget);
      expect(cursor, same(leap));
      expect(find.bySemanticsLabel(RegExp('29.*7 activities')), findsWidgets);
      await t.tap(find.text('Open day'));
      expect(opened, same(leap));
      await t.tap(find.byTooltip('Next active month'));
      await t.pumpAndSettle();
      expect(cursor, same(active));
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('empty calendar omits actions and inactive controls', (t) async {
    await t.pumpWidget(
      _app(
        NouveauActivityCalendar(
          days: {DateTime.utc(2024): 0},
          onSelected: (date) => fail('no date to select'),
          empty: const Text('Empty'),
          actionBuilder: (context, date) =>
              throw StateError('no action for an empty calendar'),
        ),
      ),
    );
    expect(find.text('Empty'), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
    expect(t.takeException(), isNull);
  });
}
