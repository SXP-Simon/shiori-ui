import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _page(Widget child, {double scale = 1}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.light),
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

void main() {
  testWidgets(
    'sidebar and console retain usable actions at the desktop breakpoint',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(860, 480);
      addTearDown(tester.view.reset);
      var details = 0;
      var actions = 0;
      var sources = 0;
      final audio = <int>[];
      await tester.pumpWidget(
        _page(
          NouveauTheaterWorkbench(
            stage: const Text('Video'),
            desktopBottomBar: NouveauTheaterDesktopBar(
              title: 'A very long title in the desktop bottom bar',
              subtitle: 'Episode 22',
              onTitleTap: () => details++,
              actions: [
                for (final label in ['Sources', 'Comments', 'Hide panel'])
                  NouveauTheaterRoutePill(
                    label: label,
                    icon: Icons.tv,
                    onTap: () => actions++,
                  ),
              ],
            ),
            consoleSidebar: NouveauTheaterConsole(
              header: NouveauTheaterPanelHeader(
                title: 'Details',
                subtitle: 'Episode title',
                onTitleTap: () => details++,
                tabs: const Text('Episodes'),
              ),
              controls: [
                NouveauTheaterConsoleRow(
                  icon: Icons.graphic_eq,
                  label: 'Preferred audio',
                  trailing: PrismSegmentedPill<int>(
                    adaptToWidth: true,
                    selected: 1,
                    options: const [
                      PillOption(value: 1, label: 'Sub'),
                      PillOption(value: 2, label: 'Dub'),
                    ],
                    onChanged: audio.add,
                  ),
                ),
                NouveauTheaterSourceRow(
                  title: 'Server',
                  status: 'Available',
                  onTap: () => sources++,
                ),
              ],
              actions: [
                NouveauTheaterRoutePill(
                  label: 'Download',
                  icon: Icons.download,
                  onTap: () => actions++,
                ),
              ],
              episodes: const Text('Episode list'),
              footer: const Text('Related titles'),
            ),
          ),
          scale: 1.9,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NouveauWaveDivider), findsOneWidget);
      await tester.tap(find.textContaining('desktop bottom bar'));
      await tester.tap(find.text('Details'));
      await tester.tap(find.text('Hide panel'));
      await tester.tap(find.text('Comments'));
      await tester.tap(find.text('Dub'));
      await tester.ensureVisible(find.text('Server'));
      await tester.tap(find.text('Server'));
      await tester.ensureVisible(find.text('Download'));
      await tester.tap(find.text('Download'));
      expect(details, 2);
      expect(sources, 1);
      expect(actions, 3);
      expect(audio, [2]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'source picker adapts to its container and keeps row actions separate',
    (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        _page(
          SizedBox(
            width: 270,
            child: NouveauTheaterSourcePicker(
              title: 'Sources',
              status: 'Ready',
              items: [
                NouveauTheaterSourceItem(
                  label: 'Current stream',
                  description: 'Automatic',
                  icon: Icons.cloud,
                  active: true,
                  pinned: true,
                  onPlay: () => events.add('play'),
                  onPage: () => events.add('open'),
                  onPin: () => events.add('pin'),
                ),
              ],
              onClose: () => events.add('close'),
              openPageTooltip: 'Open page',
              pinTooltip: 'Pin',
              unpinTooltip: 'Unpin',
              pinHint: 'Prefer for this show',
              problems: const ['Unavailable'],
              problemsTitle: 'Other sources',
              actions: [(Icons.refresh, 'Recheck', () => events.add('retry'))],
              autoNext: (
                title: 'Automatic playback',
                subtitle: null,
                value: false,
                onChanged: (v) => events.add('$v'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byTooltip('Unpin')).dy,
        greaterThan(tester.getBottomLeft(find.text('Automatic')).dy - 1),
      );
      await tester.tap(find.byTooltip('Unpin'));
      await tester.tap(find.byTooltip('Open page'));
      await tester.tap(find.text('Current stream'));
      await tester.tap(find.text('Recheck'));
      await tester.tap(find.text('Other sources'));
      await tester.pumpAndSettle();
      expect(find.text('Unavailable'), findsOneWidget);
      await tester.ensureVisible(find.byType(Switch));
      await tester.tap(find.byType(Switch));
      expect(events, ['pin', 'open', 'play', 'retry', 'true']);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'audio menu falls back for absent IDs and returns the selected key',
    (tester) async {
      final selections = <String>[];
      await tester.pumpWidget(
        _page(
          SizedBox(
            width: 248,
            child: NouveauTheaterAudioMenu<String>(
              title: 'Audio tracks',
              choices: const {'a': 'Original', 'b': 'COMMENTARY'},
              value: 'missing',
              onChanged: selections.add,
              fallbackLabel: 'Automatic',
            ),
          ),
          scale: 1.6,
        ),
      );
      await tester.tap(find.text('Automatic'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<String>, 'COMMENTARY'),
      );
      await tester.pumpAndSettle();
      expect(selections, ['b']);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('recovery actions fit a short video with enlarged text', (
    tester,
  ) async {
    final actions = <String>[];
    await tester.pumpWidget(
      _page(
        SizedBox(
          width: 260,
          height: 146,
          child: NouveauCinemaStatusCard(
            icon: Icons.link_off,
            message: 'No sources available for this episode.',
            actions: [
              ('Try again', () => actions.add('retry')),
              ('Manage sources', () => actions.add('manage')),
            ],
          ),
        ),
        scale: 1.8,
      ),
    );
    await tester.tap(find.text('Try again'));
    await tester.tap(find.text('Manage sources'));
    await tester.pumpWidget(
      _page(
        NouveauCinemaActionButton(
          icon: Icons.play_arrow,
          label: 'Resume',
          onPressed: () => actions.add('resume'),
        ),
      ),
    );
    await tester.tap(find.text('Resume'));
    expect(actions, ['retry', 'manage', 'resume']);
    expect(tester.takeException(), isNull);
  });
}
