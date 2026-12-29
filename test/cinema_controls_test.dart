import 'dart:ui' show SemanticsAction;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _stage(
  Widget child, {
  double width = 640,
  double scale = 1,
  bool disableAnimations = false,
}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.iris, Brightness.light),
  home: MediaQuery(
    data: MediaQueryData(
      disableAnimations: disableAnimations,
      textScaler: TextScaler.linear(scale),
    ),
    child: Scaffold(
      body: Center(
        child: SizedBox(width: width, height: width * 9 / 16, child: child),
      ),
    ),
  ),
);

void main() {
  test('video insets and responsive modes agree on the safe viewport', () {
    const layout = NouveauCinemaLayout(
      size: Size(764, 406),
      safeArea: EdgeInsets.fromLTRB(16, 20, 28, 26),
      desktop: true,
    );
    expect(layout.width, 720);
    expect(layout.height, 360);
    expect(layout.showSeekButtons, isTrue);
    expect(
      layout.gestureInsets.bottom,
      26 + layout.barHeight + layout.seekHeight,
    );
    expect(layout.railInsets.bottom, layout.gestureInsets.bottom);
    expect(layout.captionTop, 20 + layout.barHeight);
    expect(layout.captionBottom, greaterThan(layout.gestureInsets.bottom));
    expect(layout.noticeAlignment, Alignment.bottomLeft);
    expect(
      layout.noticeInsets(barsVisible: true).right,
      greaterThan(layout.sideButtonSize),
    );
    expect(
      layout.noticeInsets(barsVisible: true).bottom,
      greaterThan(layout.controlsBottom),
    );
    expect(
      layout.captionBottomFor(barsVisible: true, noticeVisible: true),
      greaterThan(layout.noticeInsets(barsVisible: true).bottom + 40),
    );
    expect(
      layout.captionBottomFor(barsVisible: false, noticeVisible: true),
      greaterThan(layout.noticeInsets(barsVisible: false).bottom + 40),
    );
    expect(
      layout.captionBottomFor(barsVisible: true, noticeVisible: false),
      layout.captionBottom,
    );
    expect(
      layout.captionBottomFor(barsVisible: false, noticeVisible: false),
      0,
    );
    const inline = NouveauCinemaLayout(
      size: Size(320, 180),
      desktop: false,
      inline: true,
    );
    expect(
      inline.captionBottom,
      greaterThanOrEqualTo(inline.controlsBottom - 4),
    );
    expect(inline.compact, isTrue);
    expect(inline.sideButtonSize, lessThan(layout.sideButtonSize));
    expect(inline.seekHeight + 2 * inline.barHeight, lessThan(inline.height));
  });

  testWidgets(
    'bars pass center taps through, hide immediately and respect reduced motion',
    (tester) async {
      var underlying = 0;
      var starts = 0;
      var ends = 0;
      var activated = 0;
      const layout = NouveauCinemaLayout(size: Size(640, 360), desktop: false);
      Widget page(bool visible) => _stage(
        Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => underlying++,
            ),
            NouveauCinemaBars(
              layout: layout,
              visible: visible,
              top: NouveauCinemaTopBar(
                title: 'Episode',
                onBack: () => activated++,
              ),
              timeline: SizedBox(height: layout.seekHeight),
              bottom: const Text('Time'),
              onInteractionStart: () => starts++,
              onInteractionEnd: () => ends++,
            ),
          ],
        ),
        disableAnimations: true,
      );
      await tester.pumpWidget(page(true));
      await tester.tapAt(tester.getCenter(find.byType(NouveauCinemaBars)));
      expect((underlying, starts, ends), (1, 0, 0));
      final back = find.byIcon(Icons.arrow_back_rounded);
      final point = tester.getCenter(back);
      await tester.tap(back);
      expect((activated, starts, ends), (1, 1, 1));
      final context = tester.element(back);
      expect(
        NouveauCinemaControlsStyle.of(context).accent,
        NouveauPalette.of(
          BotanicalPalette.iris,
          Brightness.dark,
        ).scheme.primary,
      );
      await tester.pumpWidget(page(false));
      await tester.pump();
      expect(back.hitTestable(), findsNothing);
      await tester.tapAt(point);
      expect((underlying, starts, ends), (2, 1, 1));
    },
  );

  testWidgets(
    'compact transport preserves next, time, episode and fullscreen order',
    (tester) async {
      var next = 0;
      for (final width in [258.0, 320.0, 489.0, 490.0, 560.0, 720.0]) {
        final layout = NouveauCinemaLayout(
          size: Size(width, width * 9 / 16),
          desktop: true,
        );
        await tester.pumpWidget(
          _stage(
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                height: layout.barHeight,
                child: NouveauCinemaTransport(
                  playPause: NouveauCinemaPlayPauseButton(
                    playing: false,
                    onPressed: () {},
                  ),
                  next: NouveauCinemaNextButton(onPressed: () => next++),
                  position: const NouveauCinemaPositionIndicator(
                    position: Duration(hours: 1, minutes: 15, seconds: 19),
                    duration: Duration(hours: 2, minutes: 54, seconds: 3),
                  ),
                  volume: layout.volumeInTopBar
                      ? null
                      : const SizedBox(width: 134),
                  afterTime: [
                    if (layout.showSeekButtons) const SizedBox(width: 96),
                  ],
                  episodes: NouveauCinemaEpisodesButton(
                    label: layout.iconOnlyEpisodes ? '' : 'List of episodes',
                    tooltip: 'Episodes',
                    onTap: () {},
                  ),
                  iconOnlyEpisodes: layout.iconOnlyEpisodes,
                  speed: const SizedBox(width: 56),
                  subtitles: const SizedBox(width: 44),
                  fullscreen: NouveauCinemaFullscreenButton(
                    fullscreen: false,
                    onPressed: () {},
                  ),
                ),
              ),
            ),
            width: width,
            scale: 2.4,
          ),
        );
        final controls = [
          find.byType(NouveauCinemaPlayPauseButton),
          find.byIcon(Icons.skip_next_rounded),
          find.text('01:15:19 / 02:54:03'),
          find.byType(NouveauCinemaEpisodesButton),
          find.byIcon(Icons.fullscreen),
        ];
        for (int i = 1; i < controls.length; i++) {
          expect(
            tester.getCenter(controls[i]).dx,
            greaterThan(tester.getCenter(controls[i - 1]).dx),
          );
        }
        await tester.tap(controls[1]);
        expect(tester.takeException(), isNull);
      }
      expect(next, 6);
    },
  );

  testWidgets('playback and fullscreen actions are controlled and localized', (
    tester,
  ) async {
    var playback = 0;
    var fullscreen = 0;
    Widget actions({
      bool active = false,
      bool enabled = true,
      String locale = 'en',
    }) => _stage(
      Builder(
        builder: (context) => Localizations.override(
          context: context,
          locale: Locale(locale),
          child: Row(
            children: [
              NouveauCinemaPlayPauseButton(
                playing: active,
                onPressed: enabled ? () => playback++ : null,
              ),
              NouveauCinemaFullscreenButton(
                fullscreen: active,
                onPressed: enabled ? () => fullscreen++ : null,
              ),
            ],
          ),
        ),
      ),
      disableAnimations: true,
    );
    final play = find.byType(NouveauCinemaPlayPauseButton);
    final full = find.byType(NouveauCinemaFullscreenButton);
    double progress() =>
        tester.widget<AnimatedIcon>(find.byType(AnimatedIcon)).progress.value;
    await tester.pumpWidget(actions());
    expect(progress(), 0);
    await tester.tap(find.byTooltip('Play'));
    await tester.tap(find.byTooltip('Fullscreen'));
    await tester.pump();
    expect((playback, fullscreen), (1, 1));
    expect(progress(), 0);
    expect(find.byIcon(Icons.fullscreen), findsOneWidget);
    await tester.pumpWidget(actions(active: true, locale: 'zh'));
    await tester.pump();
    expect(progress(), 1);
    expect(find.byTooltip('暂停'), findsOneWidget);
    expect(find.byTooltip('退出全屏'), findsOneWidget);
    expect(find.byIcon(Icons.fullscreen_exit), findsOneWidget);
    await tester.pumpWidget(actions(enabled: false));
    await tester.tap(play);
    await tester.tap(full);
    expect((playback, fullscreen), (1, 1));
    expect(
      tester
          .getSemantics(play)
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isFalse,
    );
    expect(
      tester
          .getSemantics(full)
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isFalse,
    );
  });

  testWidgets('clock keeps field widths stable and supports a spoken label', (
    tester,
  ) async {
    for (final (position, duration, label) in [
      (const Duration(seconds: -1), Duration.zero, '00:00 / 00:00'),
      (
        const Duration(seconds: 65),
        const Duration(minutes: 25),
        '01:05 / 25:00',
      ),
      (
        const Duration(seconds: 5),
        const Duration(hours: 2),
        '00:00:05 / 02:00:00',
      ),
      (
        const Duration(days: 1),
        const Duration(hours: 29),
        '001:00:00:00 / 001:05:00:00',
      ),
    ]) {
      await tester.pumpWidget(
        _stage(
          NouveauCinemaPositionIndicator(
            position: position,
            duration: duration,
            semanticLabel: 'Elapsed and total time',
          ),
        ),
      );
      expect(find.text(label), findsOneWidget);
      expect(find.bySemanticsLabel('Elapsed and total time'), findsOneWidget);
    }
  });

  testWidgets('skip interval has independent tap and long press callbacks', (
    tester,
  ) async {
    var skips = 0;
    var edits = 0;
    await tester.pumpWidget(
      _stage(
        Center(
          child: NouveauCinemaSkipButton(
            onTap: () => skips++,
            onLongPress: () => edits++,
            tooltip: 'Forward 85 seconds',
          ),
        ),
      ),
    );
    await tester.longPress(find.text('85'));
    expect((skips, edits), (0, 1));
    await tester.tap(find.byTooltip('Forward 85 seconds'));
    expect((skips, edits), (1, 1));
  });

  testWidgets('keyboard focus and mouse wheel control desktop volume', (
    tester,
  ) async {
    final steps = <int>[];
    final levels = <double>[];
    var mute = 0;
    await tester.pumpWidget(
      _stage(
        Center(
          child: NouveauCinemaVolumeControl(
            value: 49,
            tooltip: 'Mute',
            onToggleMute: () => mute++,
            onChanged: levels.add,
            onScroll: steps.add,
          ),
        ),
      ),
    );
    expect(find.byType(Slider), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(mute, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(levels.single, greaterThan(49));
    for (final dy in [-1.0, 0.0, 30.0]) {
      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: tester.getCenter(find.byIcon(Icons.volume_down)),
          scrollDelta: Offset(0, dy),
        ),
      );
    }
    expect(steps, [1, -1]);
  });

  testWidgets(
    'hidden side buttons are inert and unlocking does not move the target',
    (tester) async {
      var locks = 0;
      var captures = 0;
      const layout = NouveauCinemaLayout(size: Size(320, 180), desktop: false);
      Widget page({required bool locked, bool visible = true}) => _stage(
        Padding(
          padding: layout.railInsets,
          child: NouveauCinemaSideRail(
            layout: layout,
            visible: visible,
            locked: locked,
            captureTooltip: 'Capture',
            lockTooltip: locked ? 'Unlock' : 'Lock',
            onCapture: () => captures++,
            onToggleLock: () => locks++,
          ),
        ),
        width: 320,
      );
      await tester.pumpWidget(page(locked: false));
      final target = tester.getCenter(find.byTooltip('Lock'));
      await tester.tap(find.byTooltip('Capture'));
      await tester.tapAt(target);
      await tester.pumpWidget(page(locked: true));
      expect(find.byTooltip('Capture'), findsNothing);
      expect(tester.getCenter(find.byTooltip('Unlock')), target);
      await tester.pumpWidget(page(locked: true, visible: false));
      await tester.tapAt(target);
      expect((locks, captures), (1, 1));
      expect(find.byTooltip('Unlock').hitTestable(), findsNothing);
      await tester.pumpAndSettle();
    },
  );

  testWidgets('playback and passive hints leave the video interactive', (
    tester,
  ) async {
    var taps = 0;
    var actions = 0;
    Widget page(bool interactive) => _stage(
      Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
          ),
          const NouveauCinemaDimmer(opacity: .4),
          const NouveauCinemaPlaybackFeedback(icon: Icons.pause),
          Center(
            child: NouveauCinemaNotice(
              label: 'Skipped',
              actionLabel: interactive ? 'Undo' : null,
              onTap: interactive ? () => actions++ : null,
            ),
          ),
        ],
      ),
    );
    await tester.pumpWidget(page(false));
    await tester.tapAt(tester.getCenter(find.text('Skipped')));
    expect((taps, actions), (1, 0));
    await tester.pumpWidget(page(true));
    await tester.tap(find.text('Undo'));
    await tester.tap(find.text('Skipped'));
    expect((taps, actions), (1, 2));
  });
}
