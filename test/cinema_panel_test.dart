import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _page(Widget child, {double scale = 1}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.azure, Brightness.dark),
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: child,
    ),
  ),
);

void main() {
  for (final size in [const Size(320, 680), const Size(800, 350)]) {
    testWidgets(
      'panel preserves the accent, uses dark controls and returns a result at $size',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        int? selected;
        await tester.pumpWidget(
          MaterialApp(
            theme: buildNouveauTheme(BotanicalPalette.iris, Brightness.light),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: Scaffold(
              body: Builder(
                builder: (host) => TextButton(
                  child: const Text('Open'),
                  onPressed: () async {
                    selected = await showNouveauCinemaPanel<int>(
                      context: host,
                      builder: (context) => NouveauCinemaSettingsPanel(
                        title: 'Playback',
                        icon: Icons.play_arrow,
                        onClose: () => Navigator.of(context).pop(),
                        children: [
                          NouveauCinemaChoices<int>(
                            options: const {1: 'One', 2: 'Two'},
                            value: 2,
                            onChanged: (n) => Navigator.pop(context, n),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        final option = tester.element(find.text('Two'));
        expect(Theme.of(option).brightness, Brightness.dark);
        expect(option.nouveauKind, BotanicalPalette.iris);
        expect(Theme.of(option).canvasColor, NouveauColors.cinemaPopup);
        expect(
          find.byType(BottomSheet),
          size.width < 560 ? findsOneWidget : findsNothing,
        );
        expect(
          tester.getSize(find.byType(NouveauCinemaSettingsPanel)).width,
          lessThanOrEqualTo(360),
        );
        await tester.tap(find.text('One'));
        await tester.pumpAndSettle();
        expect(selected, 1);
        expect(
          Theme.of(tester.element(find.text('Open'))).brightness,
          Brightness.light,
        );
      },
    );
  }

  testWidgets('setting callbacks fire once from the switch and its label', (
    tester,
  ) async {
    final toggles = <bool>[];
    final choices = <int>[];
    var expanded = false;
    var links = 0;
    await tester.pumpWidget(
      _page(
        SizedBox(
          width: 270,
          child: StatefulBuilder(
            builder: (context, rebuild) => NouveauCinemaSettingsPanel(
              title: 'Playback',
              icon: Icons.tune,
              onClose: () {},
              children: [
                NouveauCinemaSetting.toggle(
                  title: 'Toggle',
                  value: toggles.lastOrNull ?? false,
                  onChanged: (value) => rebuild(() => toggles.add(value)),
                ),
                const NouveauCinemaDivider(),
                NouveauCinemaSetting.expandable(
                  title: 'Options',
                  expanded: expanded,
                  onTap: () => rebuild(() => expanded = !expanded),
                  child: NouveauCinemaChoices<int>(
                    options: const {1: 'One', 2: 'Two'},
                    value: 2,
                    onChanged: choices.add,
                  ),
                ),
                NouveauCinemaSetting.link(title: 'More', onTap: () => links++),
              ],
            ),
          ),
        ),
        scale: 1.7,
      ),
    );
    await tester.tap(find.text('Toggle'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(toggles, [true, false]);
    expect(find.text('Two'), findsNothing);
    await tester.tap(find.text('Options'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Two'));
    expect(choices, [2]);
    await tester.ensureVisible(find.text('More'));
    await tester.tap(find.text('More'));
    expect(links, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'stepper only commits on release, clamps buttons and supports reset',
    (tester) async {
      final values = <int>[];
      await tester.pumpWidget(
        _page(
          SizedBox(
            width: 280,
            child: StatefulBuilder(
              builder: (context, rebuild) => NouveauCinemaStepper(
                min: 1,
                max: 10,
                value: values.lastOrNull ?? 1,
                resetValue: 5,
                labelBuilder: (n) => 'Step · $n',
                decreaseTooltip: 'Decrease',
                increaseTooltip: 'Increase',
                resetLabel: 'Reset',
                onChanged: (n) => rebuild(() => values.add(n)),
              ),
            ),
          ),
          scale: 1.8,
        ),
      );
      await tester.tap(find.byTooltip('Decrease'));
      expect(values, isEmpty);
      await tester.tap(find.byTooltip('Increase'));
      await tester.pumpAndSettle();
      expect(values, [2]);
      final slider = find.byType(Slider);
      final drag = await tester.startGesture(tester.getCenter(slider));
      await drag.moveBy(const Offset(120, 0));
      await tester.pump();
      expect(values, [2]);
      expect(find.text('Step · 10'), findsOneWidget);
      await drag.up();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Increase'));
      expect(values, [2, 10]);
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(values, [2, 10, 5]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'integer dialog validates IME input, removes invalid presets and returns a number',
    (tester) async {
      int? result;
      await tester.pumpWidget(
        _page(
          Builder(
            builder: (host) => TextButton(
              child: const Text('Open'),
              onPressed: () async {
                result = await showDialog<int>(
                  context: host,
                  builder: (_) => const NouveauCinemaNumberDialog(
                    title: 'Duration',
                    fieldLabel: 'Number',
                    errorMessage: 'Invalid',
                    confirmLabel: 'Apply',
                    cancelLabel: 'Cancel',
                    min: 1,
                    max: 60,
                    initialValue: 10,
                    presets: {0: 'Outside', 60: 'Hour'},
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Outside'), findsNothing);
      final field = find.byType(TextField);
      for (final raw in ['61', '', '10.5', '1e2', '-1', '0x10']) {
        await tester.enterText(field, raw);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(find.text('Invalid'), findsOneWidget);
        expect(result, isNull);
      }
      await tester.tap(find.text('Hour'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(field).controller!.text, '60');
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(result, 60);
    },
  );

  testWidgets(
    'episode list follows selection and data changes in a short viewport',
    (tester) async {
      int? selected;
      Widget page(int count, int current) => _page(
        SizedBox(
          width: 275,
          height: 216,
          child: NouveauCinemaEpisodeList(
            title: 'Episodes · $count',
            pageSize: 10,
            episodes: [
              for (int i = 1; i <= count; i++)
                NouveauEpisodeItem(number: i * 2, title: 'Title $i'),
            ],
            currentEpisodeNumber: current,
            watchedEpisodes: const {2},
            watchedLabel: 'Seen',
            onClose: () {},
            onSelectIndex: (n) => selected = n,
          ),
        ),
        scale: 1.8,
      );
      await tester.pumpWidget(page(60, 118));
      await tester.pumpAndSettle();
      expect(find.text('102–120').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Title 59'));
      expect(selected, 58);
      await tester.pumpWidget(page(60, 24));
      await tester.pumpAndSettle();
      expect(find.text('22–40').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Title 12'));
      expect(selected, 11);
      await tester.pumpWidget(page(4, 99));
      await tester.pumpAndSettle();
      expect(find.text('Title 1').hitTestable(), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNothing);
      await tester.pumpWidget(page(0, 99));
      await tester.pumpAndSettle();
      expect(find.textContaining('Title'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
