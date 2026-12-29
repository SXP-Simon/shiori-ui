import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _page(Widget child, {double scale = 1}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.coralRose, Brightness.dark),
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(
        disableAnimations: true,
        textScaler: TextScaler.linear(scale),
      ),
      child: child,
    ),
  ),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'caption controls update one preference at a time and show the live style',
    (tester) async {
      var style = const NouveauCaptionStyle();
      await tester.pumpWidget(
        _page(
          SizedBox(
            width: 264,
            child: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, rebuild) => NouveauCinemaCaptionEditor(
                  value: style,
                  sample: 'Sample caption',
                  font: (title: 'Font', system: 'System', bundled: 'Bundled'),
                  sizeTitle: 'Size',
                  sizeLabels: const {
                    NouveauCaptionSize.small: 'Small',
                    NouveauCaptionSize.standard: 'Regular',
                    NouveauCaptionSize.large: 'Large',
                  },
                  background: (
                    title: 'Background',
                    backing: 'Dark',
                    outline: 'Outline',
                  ),
                  resetLabel: 'Restore',
                  onReset: () =>
                      rebuild(() => style = const NouveauCaptionStyle()),
                  onChanged: (value) => rebuild(() => style = value),
                ),
              ),
            ),
          ),
          scale: 1.8,
        ),
      );
      for (final label in ['System', 'Outline', 'Large']) {
        await _tap(tester, find.widgetWithText(ChoiceChip, label));
      }
      final preview = tester.widget<NouveauCinemaCaption>(
        find.byType(NouveauCinemaCaption),
      );
      expect(preview.style, same(style));
      expect(preview.style.size, NouveauCaptionSize.large);
      expect(preview.style.systemFont, isTrue);
      expect(preview.style.backdrop, isFalse);
      await _tap(tester, find.text('Restore'));
      expect(style, same(const NouveauCaptionStyle()));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'frame dialog switches from loading to failure and successful preview',
    (tester) async {
      final events = <String>[];
      Widget dialog({bool busy = false, bool ready = false, String? error}) =>
          _page(
            NouveauCinemaFrameDialog(
              title: 'Frame',
              onClose: () => events.add('close'),
              loadError: error,
              busy: busy,
              frame: !ready
                  ? null
                  : NouveauCinemaFrame(
                      preview: const ColoredBox(color: Colors.indigo),
                      size: const Size(1920, 1080),
                      details: '1920 × 1080',
                      semanticLabel: 'Frame preview',
                      saveLabel: 'Save',
                      onSave: () => events.add('save'),
                      captions: (
                        value: true,
                        originalLabel: 'Original',
                        captionedLabel: 'Captions',
                        onChanged: (v) => events.add('$v'),
                      ),
                      share: (
                        label: 'Share',
                        onPressed: () => events.add('share'),
                      ),
                    ),
            ),
          );
      await tester.pumpWidget(dialog());
      expect(find.byType(NouveauStreamingShimmer), findsOneWidget);
      await tester.pumpWidget(dialog(error: 'No frame'));
      expect(find.text('No frame'), findsOneWidget);
      await tester.pumpWidget(dialog(ready: true, busy: true));
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(
        tester.widget<IconButton>(find.byType(IconButton)).onPressed,
        isNull,
      );
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Original'))
            .onSelected,
        isNull,
      );
      expect(
        tester
            .widget<FilledButton>(
              find.byWidgetPredicate((w) => w is FilledButton),
            )
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<OutlinedButton>(
              find.byWidgetPredicate((w) => w is OutlinedButton),
            )
            .onPressed,
        isNull,
      );
      await tester.pumpWidget(dialog(ready: true));
      await _tap(tester, find.widgetWithText(ChoiceChip, 'Original'));
      await _tap(tester, find.text('Save'));
      await _tap(tester, find.text('Share'));
      await _tap(tester, find.byIcon(Icons.close_rounded));
      expect(events, ['false', 'save', 'share', 'close']);
    },
  );

  testWidgets('input tabs retain the active pane while bindings change', (
    tester,
  ) async {
    int taps = 0;
    Widget page(String value) => _page(
      SizedBox(
        width: 275,
        child: SingleChildScrollView(
          child: NouveauCinemaInputSettings(
            shortcutsLabel: 'Shortcuts',
            gesturesLabel: 'Gestures',
            instructions: 'Use keyboard',
            shortcutGroups: const [Text('Key bindings')],
            gestures: NouveauCinemaInputRow(
              icon: Icons.touch_app,
              title: 'Double tap',
              subtitle: value,
              onTap: () => taps++,
            ),
            resetLabel: 'Reset all',
            onReset: () => taps++,
          ),
        ),
      ),
      scale: 1.8,
    );
    await tester.pumpWidget(page('Initial'));
    expect(find.text('Key bindings'), findsOneWidget);
    await _tap(tester, find.text('Gestures'));
    await tester.pumpWidget(page('New value'));
    expect(find.text('Key bindings'), findsNothing);
    await _tap(tester, find.text('New value'));
    await _tap(tester, find.text('Reset all'));
    expect(taps, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'shortcut editor returns focus after edits and delegates conflict resolution',
    (tester) async {
      final keys = <LogicalKeyboardKey>{};
      final events = <String>[];
      await tester.pumpWidget(
        _page(
          SizedBox(
            width: 300,
            child: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, rebuild) =>
                    NouveauCinemaShortcutEditor<LogicalKeyboardKey>(
                      bindings: {for (final key in keys) key: key.keyLabel},
                      onKeyEvent: (_, event) {
                        if (event.logicalKey == LogicalKeyboardKey.tab) {
                          return KeyEventResult.ignored;
                        }
                        if (event is KeyDownEvent) {
                          rebuild(() => keys.add(event.logicalKey));
                        }
                        return KeyEventResult.handled;
                      },
                      onDelete: (key) => rebuild(() => keys.remove(key)),
                      listeningLabel: 'Listening',
                      idleLabel: 'Record',
                      emptyLabel: 'Empty',
                      clearLabel: 'Clear',
                      onClear: () => rebuild(keys.clear),
                      resetLabel: 'Restore',
                      onReset: () =>
                          rebuild(() => keys.add(LogicalKeyboardKey.keyP)),
                      conflictMessage: keys.contains(LogicalKeyboardKey.keyP)
                          ? 'Conflict'
                          : null,
                      saveLabel: 'Save',
                      onSave: () => events.add('save'),
                      cancelLabel: 'Cancel',
                      onCancel: () => events.add('cancel'),
                    ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Listening'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(InputChip, 'A'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text('Record'), findsOneWidget);
      await _tap(tester, find.text('Clear'));
      expect(find.text('Empty'), findsOneWidget);
      expect(find.text('Listening'), findsOneWidget);
      await _tap(tester, find.text('Restore'));
      expect(find.text('Conflict'), findsOneWidget);
      tester.widget<InputChip>(find.byType(InputChip)).onDeleted!();
      await tester.pumpAndSettle();
      expect(find.text('Conflict'), findsNothing);
      expect(keys, isEmpty);
      await _tap(tester, find.text('Save'));
      await _tap(tester, find.text('Cancel'));
      expect(events, ['save', 'cancel']);
    },
  );
}
