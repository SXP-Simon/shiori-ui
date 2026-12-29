import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  testWidgets(
    'Only a fresh, changed and still present selection is delivered',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(300, 490);
      addTearDown(t.view.reset);
      const choices = {1: 'All', 2: 'Movies', 3: 'Series'};
      final selections = <int>[];
      final options = ValueNotifier(choices);
      final selected = ValueNotifier(1);
      addTearDown(options.dispose);
      addTearDown(selected.dispose);
      await t.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(BotanicalPalette.coralRose, Brightness.dark),
          home: Scaffold(
            body: Center(
              child: ListenableBuilder(
                listenable: Listenable.merge([options, selected]),
                builder: (context, _) => NouveauOptionPicker<int>(
                  title: 'Categories',
                  options: options.value,
                  selected: selected.value,
                  onSelect: selections.add,
                ),
              ),
            ),
          ),
        ),
      );
      Future<void> pick(String name, {VoidCallback? change}) async {
        await t.tap(find.byType(NouveauOptionPicker<int>));
        await t.pumpAndSettle();
        expect(find.text('Categories'), findsOneWidget);
        change?.call();
        await t.pump();
        final entry = find.descendant(
          of: find.byType(NouveauSelectOptionTile<int>),
          matching: find.text(name),
        );
        await t.ensureVisible(entry);
        await t.pumpAndSettle();
        await t.tap(entry);
        await t.pumpAndSettle();
      }

      await pick('All');
      await pick('Movies', change: () => options.value = {1: 'All'});
      options.value = choices;
      await t.pumpAndSettle();
      await pick('Series', change: () => selected.value = 2);
      expect(selections, isEmpty);
      await pick('Series');
      expect(selections, [3]);

      options.value = {};
      await t.pumpAndSettle();
      expect(find.text('Categories'), findsOneWidget);
      await t.tap(find.byType(NouveauOptionPicker<int>));
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(t.takeException(), isNull);
    },
  );
}
