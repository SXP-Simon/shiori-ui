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

  testWidgets('popup menu hides underlying rows in the forced app mode', (
    tester,
  ) async {
    final dispatcher = tester.platformDispatcher;
    addTearDown(dispatcher.clearPlatformBrightnessTestValue);
    final menu = PopupMenuButton<int>(
      itemBuilder: (_) => const [
        CheckedPopupMenuItem(value: 1, checked: true, child: Text('Watched')),
      ],
    );
    for (final mode in Brightness.values) {
      dispatcher.platformBrightnessTestValue = mode == Brightness.dark
          ? Brightness.light
          : Brightness.dark;
      await _show(tester, menu, mode);
      await tester.tap(find.byType(PopupMenuButton<int>));
      await tester.pumpAndSettle();
      final row = find.text('Watched');
      final surface = tester
          .widgetList<Material>(
            find.ancestor(of: row, matching: find.byType(Material)),
          )
          .map((m) => m.color)
          .nonNulls
          .first;
      expect(Theme.of(tester.element(row)).brightness, mode);
      expect(surface.a, 1);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(row, findsNothing);
    }
  });

  testWidgets('resume controls match their fill on the first frame', (
    tester,
  ) async {
    final card = ResumeBackdropCard(
      title: 'History',
      onTap: () {},
      onDismiss: () {},
    );
    await _show(tester, card, Brightness.light);
    final state = tester.state(find.byType(ResumeBackdropCard));
    for (final mode in [Brightness.dark, Brightness.light]) {
      await _show(tester, card, mode);
      final scheme = NouveauPalette.of(_palette, mode).scheme;
      expect(tester.state(find.byType(ResumeBackdropCard)), same(state));
      expect(
        _fill(tester, find.byIcon(Icons.play_arrow_rounded)),
        scheme.surface,
      );
      for (final icon in [Icons.play_arrow_rounded, Icons.close_rounded]) {
        final glyph = find.descendant(
          of: find.byIcon(icon),
          matching: find.byType(RichText),
        );
        expect(
          tester.widget<RichText>(glyph).text.style?.color,
          scheme.onSurface,
        );
      }
      await tester.pumpAndSettle();
    }
  });

  testWidgets('disabled download action changes paper and ink together', (
    tester,
  ) async {
    const action = NouveauVineButton(label: 'Select episodes', onPressed: null);
    await _show(tester, action, Brightness.light);
    final label = find.text('Select episodes');
    for (final mode in [Brightness.dark, Brightness.light]) {
      await _show(tester, action, mode);
      final scheme = NouveauPalette.of(_palette, mode).scheme;
      expect(_fill(tester, label), scheme.surfaceContainerHigh);
      expect(tester.widget<Text>(label).style?.color, scheme.onSurfaceVariant);
      await tester.pumpAndSettle();
    }
  });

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
