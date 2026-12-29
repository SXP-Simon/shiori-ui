import 'dart:ui' show SemanticsAction;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _page(Widget bar, {double width = 300}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.azure, Brightness.dark),
  home: Scaffold(
    body: Center(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SizedBox(width: width, child: bar),
        ),
      ),
    ),
  ),
);

void main() {
  final slider = find.byType(NouveauCinemaSeekBar);
  const duration = Duration(seconds: 100);
  const position = Duration(seconds: 20);
  for (final desktop in [false, true]) {
    final kind = desktop ? PointerDeviceKind.mouse : PointerDeviceKind.touch;
    testWidgets('full hit area, LTR taps, and single commit on drag ($kind)', (
      tester,
    ) async {
      final seeks = <Duration>[];
      var starts = 0;
      Widget timeline(Duration clock) => _page(
        NouveauCinemaSeekBar(
          desktop: desktop,
          position: clock,
          duration: duration,
          buffered: const Duration(seconds: 48),
          onSeekStart: () => starts++,
          onSeek: seeks.add,
        ),
      );
      await tester.pumpWidget(timeline(position));
      final rect = tester.getRect(slider);
      expect(rect.height, desktop ? 20 : 36);
      await tester.tapAt(rect.topCenter + const Offset(0, 1), kind: kind);
      expect(seeks, [const Duration(seconds: 50)]);
      await tester.tapAt(rect.bottomLeft + const Offset(2, -1), kind: kind);
      expect(seeks.last, Duration.zero);
      final finger = await tester.startGesture(rect.center, kind: kind);
      await finger.moveTo(rect.centerRight + const Offset(30, 0));
      await tester.pump();
      expect(find.text('01:40'), findsOneWidget);
      expect(seeks, hasLength(2));
      await tester.pumpWidget(timeline(const Duration(seconds: 36)));
      expect(find.text('01:40'), findsOneWidget);
      expect(
        tester.getRect(find.text('01:40')).right,
        lessThanOrEqualTo(rect.right),
      );
      await finger.up();
      await tester.pump();
      expect(seeks, [const Duration(seconds: 50), Duration.zero, duration]);
      expect(starts, 3);
      expect(tester.takeException(), isNull);
    });

    testWidgets('cancelling a scrub never seeks or leaks a preview ($kind)', (
      tester,
    ) async {
      final seeks = <Duration>[];
      await tester.pumpWidget(
        _page(
          NouveauCinemaSeekBar(
            desktop: desktop,
            position: position,
            duration: duration,
            onSeek: seeks.add,
          ),
        ),
      );
      final rect = tester.getRect(slider);
      final gesture = await tester.startGesture(rect.center, kind: kind);
      await gesture.moveTo(rect.centerLeft);
      await tester.pump();
      expect(find.text('00:00'), findsOneWidget);
      await gesture.cancel();
      await tester.pump();
      expect(seeks, isEmpty);
      expect(find.text('00:00'), findsNothing);
    });
  }

  testWidgets(
    'arrows, Home, End and screen readers share the bounded time step',
    (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final seeks = <Duration>[];
      await tester.pumpWidget(
        _page(
          NouveauCinemaSeekBar(
            duration: duration,
            position: position,
            step: const Duration(seconds: 25),
            semanticLabel: 'Timeline',
            onSeek: seeks.add,
            focusNode: focus,
          ),
        ),
      );
      focus.requestFocus();
      await tester.pump();
      expect(tester.getSemantics(slider).value, '00:20 / 01:40');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      expect(seeks, [
        const Duration(seconds: 45),
        Duration.zero,
        duration,
        Duration.zero,
      ]);
      seeks.clear();
      tester.semantics.increase(find.semantics.byLabel('Timeline'));
      tester.semantics.decrease(find.semantics.byLabel('Timeline'));
      await tester.pump();
      expect(seeks, [const Duration(seconds: 45), Duration.zero]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('live and disabled timelines expose no false adjustments', (
    tester,
  ) async {
    final seeks = <Duration>[];
    for (final length in [
      Duration.zero,
      const Duration(seconds: -1),
      duration,
    ]) {
      await tester.pumpWidget(
        _page(
          NouveauCinemaSeekBar(
            position: const Duration(hours: 3),
            duration: length,
            buffered: const Duration(hours: 5),
            onSeek: length == duration ? null : seeks.add,
          ),
          width: 80,
        ),
      );
      await tester.tap(slider);
      final data = tester.getSemantics(slider).getSemanticsData();
      expect(data.hasAction(SemanticsAction.increase), isFalse);
      expect(data.hasAction(SemanticsAction.decrease), isFalse);
      expect(data.value, length == duration ? '01:40 / 01:40' : '');
      expect(tester.takeException(), isNull);
    }
    expect(seeks, isEmpty);
  });

  testWidgets('desktop hover previews long media without moving the clock', (
    tester,
  ) async {
    final seeks = <Duration>[];
    await tester.pumpWidget(
      _page(
        NouveauCinemaSeekBar(
          position: position,
          duration: const Duration(hours: 3),
          desktop: true,
          onSeek: seeks.add,
        ),
        width: 130,
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer();
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(slider));
    await tester.pump();
    expect(find.text('1:30:00'), findsOneWidget);
    expect(tester.getSemantics(slider).value, '00:20 / 3:00:00');
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(find.text('1:30:00'), findsNothing);
    expect(seeks, isEmpty);
  });
}
