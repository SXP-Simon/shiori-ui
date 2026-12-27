import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  testWidgets('the loading badge keeps its icon and a bounded source label', (
    tester,
  ) async {
    final detail = 'Line · ' * 40;
    var taps = 0;
    for (final scale in [1.0, 1.6, 2.4]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(
            BotanicalPalette.coralRose,
            Brightness.light,
          ),
          home: Center(
            child: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: SizedBox(
                width: 238,
                height: 126,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => taps++,
                  child: NouveauCinemaLoadingOverlay(
                    icon: Icons.swap_horiz_rounded,
                    label: 'Switching source',
                    detail: detail,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final label = find.text('Switching source');
      final route = find.text(detail.trim());
      expect(tester.widget<Text>(label).style!.fontSize, lessThan(13));
      expect(tester.widget<Text>(route).overflow, TextOverflow.ellipsis);
      final icon = find.byIcon(Icons.swap_horiz_rounded);
      expect(
        tester.widget<Icon>(icon).color,
        tester.element(icon).nouveau.cinemaAccent,
      );
      final status = tester.getSemantics(
        find.bySemanticsLabel('Switching source, ${detail.trim()}'),
      );
      expect(status.rect.width, lessThanOrEqualTo(218));
      if (scale == 1) expect(status.rect.height, lessThanOrEqualTo(55));
      await tester.tapAt(tester.getCenter(icon));
      expect(tester.takeException(), isNull);
    }
    expect(taps, 3);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'the icon stays visible without scheduling frames in reduced motion',
    (tester) async {
      for (final (enabled, reduced) in [
        (true, false),
        (true, true),
        (false, false),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: TickerMode(
                enabled: enabled,
                child: const NouveauCinemaLoadingOverlay(
                  label: 'Buffering',
                  icon: Icons.play_arrow_rounded,
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.binding.hasScheduledFrame, enabled && !reduced);
        expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
        expect(find.text('Buffering'), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
