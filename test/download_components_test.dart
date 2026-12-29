import 'dart:ui' show CheckedState, SemanticsAction, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _app(
  Widget content, {
  double width = 320,
  double scale = 1,
  Brightness brightness = Brightness.light,
  bool reducedMotion = false,
}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.azure, brightness),
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: reducedMotion,
        ),
        child: SingleChildScrollView(
          child: SizedBox(width: width, child: content),
        ),
      ),
    ),
  ),
);

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'card artwork stays mounted while progress changes and play stays independent',
    (t) async {
      final progress = ValueNotifier(.25);
      addTearDown(progress.dispose);
      final calls = <String>[];
      await t.pumpWidget(
        _app(
          NouveauDownloadCard(
            title: 'The library',
            subtitle: '5 episodes · SUB / DUB',
            summary: ValueListenableBuilder<double>(
              valueListenable: progress,
              builder: (_, fraction, _) =>
                  NouveauDownloadStatus(label: 'Saving', progress: fraction),
            ),
            onOpen: () => calls.add('open'),
            onPlay: () => calls.add('play'),
            playTooltip: 'Play offline · The library',
          ),
          width: 450,
        ),
      );
      final poster = find.byType(NouveauPosterThumbnail);
      final before = t.widget<NouveauPosterThumbnail>(poster);
      progress.value = .75;
      await t.pump();
      expect(t.widget<NouveauPosterThumbnail>(poster), same(before));
      expect(
        t
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        .75,
      );
      final play = find.bySemanticsLabel('Play offline · The library');
      expect(play, findsOneWidget);
      expect(
        t.getSemantics(play).getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
      );
      await t.tap(find.byTooltip('Play offline · The library'));
      await t.tap(find.text('The library'));
      expect(calls, ['play', 'open']);
      await _press(t, LogicalKeyboardKey.tab);
      await _press(t, LogicalKeyboardKey.enter);
      await _press(t, LogicalKeyboardKey.tab);
      final playData = t.getSemantics(play).getSemanticsData();
      expect(playData.flagsCollection.isFocused, Tristate.isTrue);
      await _press(t, LogicalKeyboardKey.space);
      expect(calls, ['play', 'open', 'open', 'play']);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'narrow card keeps a visible title, track details and quick play',
    (t) async {
      var played = false;
      await t.pumpWidget(
        _app(
          NouveauDownloadCard(
            title: 'A very long title for an offline collection',
            subtitle: '24 episodes · SUB / DUB',
            summary: const NouveauDownloadStatus(
              label: '3 downloaded · 5.9 GB',
              details: ['1 paused', '2 failed'],
            ),
            onOpen: () {},
            onPlay: () => played = true,
            playTooltip: 'Play offline',
          ),
          width: 142,
          scale: 2,
          brightness: Brightness.dark,
        ),
      );
      expect(t.takeException(), isNull);
      expect(
        t.getSize(find.textContaining('A very long title')).width,
        greaterThan(35),
      );
      expect(find.text('2 failed'), findsOneWidget);
      await t.ensureVisible(find.byTooltip('Play offline'));
      await t.tap(find.byTooltip('Play offline'));
      expect(played, isTrue);
    },
  );

  testWidgets(
    'quick play defaults to a named action and disappears when unavailable',
    (t) async {
      var calls = 0;
      Widget card(VoidCallback? onPlay) => NouveauDownloadCard(
        title: 'Night train',
        subtitle: '1 episode',
        summary: const NouveauDownloadStatus(label: 'Cached'),
        onPlay: onPlay,
      );
      await t.pumpWidget(_app(card(() => calls++)));
      const label = 'Play offline · Night train';
      expect(find.bySemanticsLabel(label), findsOneWidget);
      await t.tap(find.byTooltip(label));
      expect(calls, 1);
      t.semantics.tap(find.semantics.byLabel(label));
      await t.pumpAndSettle();
      expect(calls, 2);
      await t.pumpWidget(_app(card(null)));
      expect(find.bySemanticsLabel(label), findsNothing);
      expect(find.byType(IconButton), findsNothing);
      expect(
        t
            .getSemantics(find.text('Night train'))
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isFalse,
      );
    },
  );

  testWidgets('selection is one keyboard stop for both the checkbox and row', (
    t,
  ) async {
    final calls = <String>[];
    var selected = false;
    await t.pumpWidget(
      _app(
        Column(
          children: [
            StatefulBuilder(
              builder: (_, update) => NouveauDownloadRow(
                episodeLabel: 'Episode 3',
                trackLabel: 'SUB',
                selected: selected,
                status: const NouveauDownloadStatus(
                  label: 'Saving',
                  progress: .6,
                ),
                onTap: () {
                  calls.add('selection');
                  update(() => selected = !selected);
                },
                actions: [
                  IconButton(onPressed: () {}, icon: const Icon(Icons.delete)),
                ],
              ),
            ),
            TextButton(
              onPressed: () => calls.add('next'),
              child: const Text('Next'),
            ),
          ],
        ),
      ),
    );
    expect(find.byIcon(Icons.delete), findsNothing);
    await _press(t, LogicalKeyboardKey.tab);
    await _press(t, LogicalKeyboardKey.space);
    expect(calls, ['selection']);
    expect(t.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    await _press(t, LogicalKeyboardKey.tab);
    await _press(t, LogicalKeyboardKey.enter);
    expect(calls, ['selection', 'next']);
    final data = t.getSemantics(find.text('Episode 3')).getSemanticsData();
    expect(data.flagsCollection.isChecked, CheckedState.isTrue);
    expect(data.label, contains('SUB'));
    expect(data.label, contains('Saving'));
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    await t.tap(find.byType(Checkbox));
    await t.pumpAndSettle();
    expect(selected, isFalse);
    await t.tap(find.text('Episode 3'));
    await t.pumpAndSettle();
    expect(selected, isTrue);
    expect(calls, ['selection', 'next', 'selection', 'selection']);
    t.semantics.tap(find.semantics.byLabel(RegExp('Episode 3')));
    await t.pumpAndSettle();
    expect(selected, isFalse);
    expect(calls.length, 5);
  });

  testWidgets(
    'read-only playing rows and suspended selection cannot change the task',
    (t) async {
      var calls = 0;
      void activate() => calls++;
      await t.pumpWidget(
        _app(
          Column(
            children: [
              NouveauDownloadRow(
                episodeLabel: 'Episode 1',
                trackLabel: 'SUB',
                playingLabel: 'Playing offline',
                selected: true,
                onTap: activate,
                onLongPress: activate,
                status: const Text('Saved'),
                actions: [
                  TextButton(onPressed: activate, child: const Text('Remove')),
                ],
              ),
              const NouveauDownloadRow(
                episodeLabel: 'Episode 2',
                trackLabel: 'DUB',
                selected: false,
                status: Text('Paused'),
              ),
            ],
          ),
        ),
      );
      expect(find.text('Remove'), findsNothing);
      expect(find.byType(Checkbox), findsOneWidget);
      expect(t.widget<Checkbox>(find.byType(Checkbox)).onChanged, isNull);
      await t.tap(find.text('Episode 1'));
      await t.longPress(find.text('Playing offline'));
      await t.tap(find.byType(Checkbox));
      await t.pumpAndSettle();
      expect(calls, 0);
      final disabled = t
          .getSemantics(find.text('Episode 2'))
          .getSemanticsData();
      expect(disabled.flagsCollection.isEnabled, Tristate.isFalse);
      expect(disabled.hasAction(SemanticsAction.tap), isFalse);
    },
  );

  testWidgets(
    'row actions wrap below large type without activating the episode',
    (t) async {
      final calls = <String>[];
      await t.pumpWidget(
        _app(
          NouveauDownloadRow(
            episodeLabel: 'Episode 300',
            trackLabel: 'DUB / SUB',
            title: 'A very long alternate episode title',
            status: const NouveauDownloadStatus(label: 'Paused', progress: .33),
            onTap: () => calls.add('open'),
            onLongPress: () => calls.add('select'),
            actions: [
              NouveauButton(
                label: const Text('Resume'),
                onPressed: () => calls.add('resume'),
              ),
              NouveauButton(
                label: const Text('Remove'),
                onPressed: () => calls.add('remove'),
              ),
            ],
          ),
          width: 224,
          scale: 2.1,
        ),
      );
      expect(
        t.getTopLeft(find.text('Resume')).dy,
        greaterThan(t.getBottomLeft(find.text('Paused')).dy),
      );
      await t.tap(find.text('Resume'));
      await t.longPress(find.text('Episode 300'));
      await t.pumpAndSettle();
      expect(calls, ['resume', 'select']);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'download status clamps fractions and never invents a total when motion is off',
    (t) async {
      for (final progress in [1.8, -.3]) {
        await t.pumpWidget(
          _app(NouveauDownloadStatus(label: 'Saving', progress: progress)),
        );
        expect(
          t
              .widget<LinearProgressIndicator>(
                find.byType(LinearProgressIndicator),
              )
              .value,
          progress.clamp(0.0, 1.0),
        );
      }
      for (final progress in [null, double.nan, double.infinity]) {
        await t.pumpWidget(
          _app(
            NouveauDownloadStatus(
              label: 'Resolving',
              indeterminate: progress == null,
              progress: progress,
            ),
            reducedMotion: true,
          ),
        );
        await t.pumpAndSettle();
        expect(t.getSemantics(find.byType(NouveauProgressBar)).value, isEmpty);
        expect(t.binding.hasScheduledFrame, isFalse);
      }
      await t.pumpWidget(_app(const NouveauDownloadStatus(label: 'Saved')));
      expect(find.byType(NouveauProgressBar), findsNothing);
    },
  );

  for (final brightness in Brightness.values) {
    testWidgets(
      'failed panel shows the error and a notice supersedes all actions ($brightness)',
      (t) async {
        var calls = 0;
        Widget panel({String? notice}) => NouveauDownloadPanel(
          title: 'Episode 12 · DUB',
          icon: Icons.error_outline,
          failed: true,
          status: const NouveauDownloadStatus(
            label: 'Failed',
            failed: true,
            details: ['Offline', '3 attempts'],
          ),
          notice: notice,
          actions: [
            NouveauButton(label: const Text('Retry'), onPressed: () => calls++),
          ],
        );
        await t.pumpWidget(
          _app(panel(), brightness: brightness, width: 195, scale: 1.9),
        );
        final error = Theme.of(
          t.element(find.text('Failed')),
        ).colorScheme.error;
        expect(t.widget<Icon>(find.byIcon(Icons.error_outline)).color, error);
        for (final label in ['Failed', 'Offline', '3 attempts']) {
          expect(t.widget<Text>(find.text(label)).style?.color, error);
        }
        expect(find.byType(NouveauProgressBar), findsNothing);
        await t.tap(find.text('Retry'));
        await t.pumpWidget(
          _app(
            panel(notice: 'Read only'),
            brightness: brightness,
            width: 195,
            scale: 1.9,
          ),
        );
        expect(find.text('Retry'), findsNothing);
        expect(find.text('Read only'), findsOneWidget);
        expect(calls, 1);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'picker announces enabled state and skips unavailable and busy tracks',
    (t) async {
      final presses = <int>[];
      await t.pumpWidget(
        _app(
          Builder(
            builder: (context) => GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: NouveauDownloadTile.gridDelegate(context),
              children: [
                NouveauDownloadTile(
                  label: '1',
                  semanticsLabel: 'Episode 1, unavailable',
                  available: false,
                  onTap: () => presses.add(1),
                ),
                const NouveauDownloadTile(
                  label: '2',
                  semanticsLabel: 'Episode 2, busy',
                  onTap: null,
                ),
                NouveauDownloadTile(
                  pressKey: const ValueKey('third'),
                  label: '3',
                  semanticsLabel: 'Episode 3, selected',
                  selected: true,
                  onTap: () => presses.add(3),
                ),
              ],
            ),
          ),
          width: 250,
          scale: 2,
        ),
      );
      for (final (index, state) in [
        (1, 'unavailable'),
        (2, 'busy'),
        (3, 'selected'),
      ]) {
        final target = find.bySemanticsLabel('Episode $index, $state');
        expect(target, findsOneWidget);
        final data = t.getSemantics(target).getSemanticsData();
        expect(
          data.flagsCollection.isEnabled,
          index == 3 ? Tristate.isTrue : Tristate.isFalse,
        );
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.hasAction(SemanticsAction.tap), index == 3);
        expect(
          data.flagsCollection.isSelected,
          index == 3 ? Tristate.isTrue : Tristate.isFalse,
        );
      }
      expect(
        t.widget<PrismPress>(find.byKey(const ValueKey('third'))).selected,
        isTrue,
      );
      expect(find.byIcon(Icons.remove_rounded), findsOneWidget);
      await t.tap(find.text('1'));
      await t.tap(find.text('2'));
      await _press(t, LogicalKeyboardKey.tab);
      await _press(t, LogicalKeyboardKey.enter);
      expect(presses, [3]);
      t.semantics.tap(find.semantics.byLabel('Episode 3, selected'));
      await t.pumpAndSettle();
      expect(presses, [3, 3]);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('standalone tiles reserve space for a readable progress track', (
    t,
  ) async {
    await t.pumpWidget(
      _app(
        Center(
          child: NouveauDownloadTile(
            label: '7',
            semanticsLabel: 'Episode 7, 40 percent',
            selected: true,
            progress: .4,
            onTap: () {},
          ),
        ),
      ),
    );
    final tile = find.byType(NouveauDownloadTile);
    final size = t.getSize(tile);
    expect(size.width, greaterThanOrEqualTo(kMinInteractiveDimension));
    expect(size.height, greaterThanOrEqualTo(kMinInteractiveDimension));
    final track = find.byType(NouveauProgressBar);
    expect(
      t.getTopLeft(track).dy,
      greaterThan(t.getBottomLeft(find.text('7')).dy),
    );
    final scheme = Theme.of(t.element(tile)).colorScheme;
    expect(
      t
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .color,
      scheme.onPrimary,
    );
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'small text never shrinks grid targets below interactive height',
    (t) async {
      await t.pumpWidget(
        _app(
          Builder(
            builder: (context) => GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: NouveauDownloadTile.gridDelegate(context),
              children: [
                NouveauDownloadTile(
                  label: '140',
                  semanticsLabel: 'Episode 140, current',
                  current: true,
                  onTap: () {},
                ),
                NouveauDownloadTile(
                  label: '220',
                  semanticsLabel: 'Episode 220, failed',
                  failed: true,
                  taskIcon: Icons.error_outline,
                  onTap: () {},
                ),
                NouveauDownloadTile(
                  label: '230',
                  semanticsLabel: 'Episode 230, failed',
                  failed: true,
                  onTap: () {},
                ),
              ],
            ),
          ),
          width: 210,
          scale: .75,
        ),
      );
      expect(
        t.getSize(find.byType(NouveauDownloadTile).first).height,
        greaterThanOrEqualTo(kMinInteractiveDimension),
      );
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    },
  );
}
