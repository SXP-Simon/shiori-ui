import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

const _palette = BotanicalPalette.coralRose;

Future<void> _show(
  WidgetTester tester,
  Widget body,
  Brightness brightness, {
  BotanicalPalette palette = _palette,
}) => tester.pumpWidget(
  MaterialApp(
    theme: buildNouveauTheme(palette, Brightness.light),
    darkTheme: buildNouveauTheme(palette, Brightness.dark),
    themeMode: brightness == Brightness.light
        ? ThemeMode.light
        : ThemeMode.dark,
    themeAnimationDuration: Duration.zero,
    home: Scaffold(body: body),
  ),
);

// Read the decoration painted this frame, not AnimatedContainer's target.
Color _fill(WidgetTester tester, Finder content) {
  final boxes = find.ancestor(of: content, matching: find.byType(DecoratedBox));
  return tester
      .widgetList<DecoratedBox>(boxes)
      .where((box) => box.position == DecorationPosition.background)
      .map((box) => box.decoration)
      .whereType<BoxDecoration>()
      .map((box) => box.color)
      .nonNulls
      .first;
}

void main() {
  for (final field in ['search', 'editor', 'keyword']) {
    testWidgets(
      '$field changes fill immediately without replacing the editor',
      (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        final input = TextField(
          controller: controller,
          decoration: const InputDecoration.collapsed(hintText: ''),
        );
        final body = switch (field) {
          'search' => NouveauSearchBar(controller: controller),
          'editor' => NouveauEditorSurface(child: input),
          _ => NouveauPillFieldSurface(child: input),
        };
        await _show(tester, body, Brightness.light);
        final editable = find.byType(EditableText);
        await tester.enterText(editable, '栞 Shiori');
        controller.selection = const TextSelection(
          baseOffset: 2,
          extentOffset: 5,
        );
        await tester.pumpAndSettle();
        final state = tester.state<EditableTextState>(editable);
        final value = controller.value;

        for (final mode in [Brightness.dark, Brightness.light]) {
          await _show(tester, body, mode);
          final scheme = NouveauPalette.of(_palette, mode).scheme;
          final fill = switch (field) {
            'search' => scheme.surfaceContainerLow,
            'editor' when mode == Brightness.dark =>
              scheme.surfaceContainerLowest.withValues(alpha: .70),
            _ => scheme.surfaceContainer,
          };
          expect(_fill(tester, editable), fill);
          expect(state.widget.style.color, scheme.onSurface);
          expect(tester.state(editable), same(state));
          expect(state.widget.focusNode.hasFocus, isTrue);
          expect(controller.value, value);
          await tester.pumpAndSettle();
        }
      },
    );
  }

  testWidgets('same-brightness accent changes still animate', (tester) async {
    final body = NouveauSelectablePill(
      label: 'Comedy',
      selected: true,
      onTap: () {},
    );
    await _show(tester, body, Brightness.light);
    final pill = find.text('Comedy');
    final initial = _fill(tester, pill);
    await _show(tester, body, Brightness.light, palette: BotanicalPalette.iris);
    await tester.pump(const Duration(milliseconds: 80));
    final intermediate = _fill(tester, pill);
    await tester.pumpAndSettle();
    expect(intermediate, isNot(initial));
    expect(intermediate, isNot(_fill(tester, pill)));
  });

  testWidgets(
    'pill surfaces follow text on the first frame of each forced mode',
    (tester) async {
      final body = Column(
        children: [
          NouveauFilterCapsuleButton(
            label: 'Filters',
            highlighted: false,
            activeCount: 0,
            onTap: () {},
          ),
          NouveauSelectablePill(label: 'Comedy', selected: false, onTap: () {}),
          NouveauDayPillStrip(
            items: const [
              NouveauDayPillItem(label: 'Mon'),
              NouveauDayPillItem(label: 'Tue'),
            ],
            selectedIndex: 0,
            onSelect: (_) {},
          ),
          NouveauEpisodePillGrid(
            episodes: List.generate(
              4,
              (i) => NouveauEpisodeItem(number: i + 1),
            ),
            rangeChunkSize: 2,
            onSelectEpisode: (_) {},
          ),
        ],
      );
      await _show(tester, body, Brightness.light);
      final initial = _fill(tester, find.text('3–4'));
      await tester.tap(find.text('3–4'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final intermediate = _fill(tester, find.text('3–4'));
      await tester.pumpAndSettle();
      expect(intermediate, isNot(initial));
      expect(intermediate, isNot(_fill(tester, find.text('3–4'))));

      for (final mode in [Brightness.dark, Brightness.light]) {
        await _show(tester, body, mode);
        final palette = NouveauPalette.of(_palette, mode);
        expect(
          _fill(tester, find.text('Filters')),
          palette.scheme.surfaceContainer,
        );
        expect(
          _fill(tester, find.text('Comedy')),
          palette.scheme.surfaceContainer,
        );
        expect(
          _fill(tester, find.text('Tue')),
          palette.scheme.surfaceContainerLow,
        );
        expect(_fill(tester, find.text('Mon')), palette.accentFill);
        expect(
          _fill(tester, find.text('1–2')),
          palette.scheme.surfaceContainerLow,
        );
        expect(_fill(tester, find.text('3–4')), palette.accentFill);
        expect(find.text('4'), findsOneWidget);
        await tester.pumpAndSettle();
      }
    },
  );
}
