import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _host(
  Widget child, {
  double scale = 1,
  Brightness brightness = Brightness.light,
}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.coralRose, brightness),
  themeAnimationDuration: Duration.zero,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(disableAnimations: true, textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: Scaffold(
    appBar: const NouveauAppBar(
      solid: true,
      title: Text('A screen title with a long prefix and a long suffix'),
    ),
    body: SingleChildScrollView(child: SizedBox(width: 264, child: child)),
  ),
);

void main() {
  testWidgets(
    'A busy tiled action is inert, then responds once to keyboard activation',
    (t) async {
      var taps = 0;
      Widget menu(bool busy) => _host(
        NouveauCard(
          child: NouveauListTile(
            leading: const Icon(Icons.archive_outlined),
            title: const Text('Show downloads'),
            subtitle: const Text('Open this series on the device'),
            busy: busy,
            showChevron: true,
            onTap: () => taps++,
          ),
        ),
        scale: 1.8,
      );
      await t.pumpWidget(menu(true));
      await t.pumpAndSettle();
      expect(find.byType(NouveauSpinner), findsOneWidget);
      await t.tap(find.text('Show downloads'));
      expect(taps, 0);
      await t.pumpWidget(menu(false));
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(taps, 1);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('The full row toggles once, disabled checkboxes stay unchanged', (
    t,
  ) async {
    final changes = <bool?>[];
    await t.pumpWidget(
      _host(
        Column(
          children: [
            NouveauSwitchTile(
              title: const Text('Recommendations'),
              subtitle: const Text('Use local activity'),
              value: false,
              onChanged: changes.add,
            ),
            const NouveauDivider(subtle: true, height: 10),
            NouveauCheckboxTile(
              title: const Text('Watchlist'),
              value: true,
              leading: true,
              onChanged: changes.add,
            ),
            const NouveauCheckboxTile(
              title: Text('Private'),
              value: false,
              onChanged: null,
            ),
          ],
        ),
        brightness: Brightness.dark,
      ),
    );
    await t.tap(find.text('Recommendations'));
    await t.tap(find.text('Watchlist'));
    await t.tap(find.text('Private'));
    await t.pumpAndSettle();
    expect(changes, [true, false]);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'An expanded card honors reduced motion and leaves child actions independent',
    (t) async {
      var expanded = false;
      var opens = 0;
      await t.pumpWidget(
        _host(
          NouveauCard(
            child: NouveauExpansionTile(
              title: const Text('More details'),
              onExpansionChanged: (v) => expanded = v,
              children: [
                NouveauChip.action(
                  label: const Text('Open'),
                  onPressed: () => opens++,
                ),
              ],
            ),
          ),
        ),
      );
      await t.tap(find.text('More details'));
      await t.pump();
      expect(expanded, isTrue);
      expect(find.text('Open').hitTestable(), findsOneWidget);
      await t.tap(find.text('Open'));
      expect(opens, 1);
      expect(expanded, isTrue);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'Selections and deletion have different callbacks at a large scale',
    (t) async {
      final events = <String>[];
      await t.pumpWidget(
        _host(
          Wrap(
            children: [
              const NouveauChip(
                label: Text('Long non-interactive metadata label'),
              ),
              NouveauChip.choice(
                label: const Text('Series'),
                selected: false,
                onSelected: (v) => events.add('choice $v'),
              ),
              NouveauChip.input(
                label: const Text('Seen'),
                deleteTooltip: 'Remove filter',
                onDeleted: () => events.add('remove'),
                onPressed: () => events.add('open'),
              ),
            ],
          ),
          scale: 1.55,
        ),
      );
      await t.tap(find.text('Series'));
      await t.tap(find.text('Seen'));
      await t.tap(find.byTooltip('Remove filter'));
      await t.pumpAndSettle();
      expect(events, ['choice true', 'open', 'remove']);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'A popup cannot deliver a command disabled while the menu is open',
    (t) async {
      final events = <int>[];
      final enabled = ValueNotifier(true);
      addTearDown(enabled.dispose);
      await t.pumpWidget(
        _host(
          ValueListenableBuilder(
            valueListenable: enabled,
            builder: (_, allowed, _) => NouveauMenu<int>(
              tooltip: 'Manage',
              items: [
                const NouveauMenuItem(value: 0, label: 'Edit'),
                NouveauMenuItem(
                  value: 1,
                  label: 'Remove',
                  destructive: true,
                  enabled: allowed,
                ),
              ],
              onSelect: events.add,
            ),
          ),
        ),
      );
      await t.tap(find.byTooltip('Manage'));
      await t.pumpAndSettle();
      enabled.value = false;
      await t.pump();
      await t.tap(find.text('Remove'));
      await t.pumpAndSettle();
      expect(events, isEmpty);
      await t.tap(find.byTooltip('Manage'));
      await t.pumpAndSettle();
      await t.tap(find.text('Edit'));
      await t.pumpAndSettle();
      expect(events, [0]);
    },
  );

  testWidgets('Badges cap visible counts but keep a full spoken label', (
    t,
  ) async {
    await t.pumpWidget(
      _host(
        const Column(
          children: [
            NouveauBadge(count: 0, child: Icon(Icons.mark_email_read)),
            NouveauBadge(
              count: 135,
              maximum: 99,
              semanticLabel: '135 unread',
              child: Icon(Icons.notifications),
            ),
          ],
        ),
      ),
    );
    expect(find.text('0'), findsNothing);
    expect(t.getSemantics(find.text('99+')).label, contains('135 unread'));
  });

  testWidgets('A slider clamps a stale value without writing to the host', (
    t,
  ) async {
    final steps = <double>[];
    await t.pumpWidget(
      _host(
        NouveauSlider(value: 9, max: 5, divisions: 5, onChanged: steps.add),
      ),
    );
    expect(t.widget<Slider>(find.byType(Slider)).value, 5);
    expect(steps, isEmpty);
    await t.tapAt(t.getCenter(find.byType(NouveauSlider)));
    await t.pumpAndSettle();
    expect(steps.last, inInclusiveRange(2, 3));
  });
}
