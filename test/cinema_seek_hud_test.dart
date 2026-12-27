import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    NouveauCinemaSeekHud hud, {
    String language = 'en',
    double scale = 1,
    Brightness brightness = Brightness.dark,
    VoidCallback? onTap,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildNouveauTheme(BotanicalPalette.coralRose, brightness),
        home: Builder(
          builder: (context) => Localizations.override(
            context: context,
            locale: Locale(language),
            child: MediaQuery(
              data: MediaQueryData(
                textScaler: TextScaler.linear(scale),
                disableAnimations: true,
              ),
              child: Center(
                child: SizedBox(
                  width: 244,
                  height: 126,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTap,
                    child: hud,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the bounded destination, elapsed change and total', (
    tester,
  ) async {
    await show(
      tester,
      const NouveauCinemaSeekHud(
        origin: Duration(seconds: 56, milliseconds: 200),
        position: Duration(seconds: 69),
        duration: Duration(minutes: 1),
      ),
    );
    expect(find.text('Forward 3.8 s'), findsOneWidget);
    expect(find.byIcon(Icons.fast_forward_rounded), findsOneWidget);
    expect(find.text('Slide up to cancel'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Forward 3.8 s, 01:00.0 / 01:00.0'),
      findsOneWidget,
    );
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('supports long titles, larger labels and taps over the video', (
    tester,
  ) async {
    var taps = 0;
    for (final brightness in Brightness.values) {
      await show(
        tester,
        const NouveauCinemaSeekHud(
          origin: Duration(hours: 1, seconds: 10),
          position: Duration(hours: 1, seconds: 2, milliseconds: 500),
          duration: Duration(hours: 2),
          committed: true,
        ),
        language: 'zh',
        scale: 2.6,
        brightness: brightness,
        onTap: () => taps++,
      );
      expect(find.text('后退 7.5 秒'), findsOneWidget);
      expect(find.text('上滑取消'), findsNothing);
      expect(find.text('1:00:02.5'), findsOneWidget);
      expect(find.text('2:00:00.0'), findsOneWidget);
      final icon = find.byIcon(Icons.fast_rewind_rounded);
      expect(
        tester.widget<Icon>(icon).color,
        tester.element(icon).nouveau.cinemaAccent,
      );
      await tester.tapAt(tester.getCenter(icon));
      expect(tester.takeException(), isNull);
    }
    expect(taps, 2);
  });

  testWidgets('cancelling restores the original marker and offers a way back', (
    tester,
  ) async {
    await show(
      tester,
      const NouveauCinemaSeekHud(
        origin: Duration(seconds: 9),
        position: Duration(seconds: 20),
        duration: Duration(seconds: 30),
        cancelling: true,
      ),
      language: 'zh',
    );
    expect(find.text('松手取消'), findsOneWidget);
    expect(find.text('下滑继续'), findsOneWidget);
    expect(find.text('00:09.0'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      .3,
    );
  });

  testWidgets(
    'no spurious direction at the origin or progress on a live stream',
    (tester) async {
      for (final length in [Duration.zero, const Duration(minutes: 30)]) {
        await show(
          tester,
          NouveauCinemaSeekHud(
            origin: Duration.zero,
            position: const Duration(seconds: -1),
            duration: length,
          ),
        );
        expect(
          find.text('No change'),
          length == Duration.zero ? findsNothing : findsOneWidget,
        );
        expect(find.byIcon(Icons.fast_rewind_rounded), findsNothing);
        expect(tester.takeException(), isNull);
      }
    },
  );
}
