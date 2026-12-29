import 'dart:ui' show SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _wrap(
  Widget child, {
  required BotanicalPalette palette,
  required Brightness brightness,
  double width = 360,
  double textScale = 1.0,
  bool disableAnimations = false,
}) => MaterialApp(
  theme: buildNouveauTheme(palette, brightness),
  home: MediaQuery(
    data: MediaQueryData(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: disableAnimations,
    ),
    child: Scaffold(
      body: SingleChildScrollView(
        child: SizedBox(
          width: width,
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets(
    'composition meter handles invalid fractions and exposes summary semantics',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          const NouveauCompositionMeter(
            semanticsLabel: 'Score recipe',
            slices: [
              NouveauCompositionSlice(
                label: 'Affinity',
                fraction: 0.5,
                color: Colors.teal,
                valueLabel: '50%',
              ),
              NouveauCompositionSlice(
                label: 'Vitality',
                fraction: 0.3,
                color: Colors.orange,
                valueLabel: '30%',
              ),
              NouveauCompositionSlice(
                label: 'Empty',
                fraction: 0,
                color: Colors.grey,
                valueLabel: '0%',
              ),
              NouveauCompositionSlice(
                label: 'Invalid',
                fraction: double.nan,
                color: Colors.red,
                valueLabel: '—',
              ),
              NouveauCompositionSlice(
                label: 'Negative',
                fraction: -0.2,
                color: Colors.blue,
              ),
            ],
          ),
          palette: BotanicalPalette.celadon,
          brightness: Brightness.light,
        ),
      );

      expect(find.bySemanticsLabel('Score recipe'), findsOneWidget);
      expect(find.text('Affinity'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('Invalid'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'vitality row supports boost/snooze callbacks and stays legible at 320px/1.75x',
    (tester) async {
      var boosts = 0;
      var snoozes = 0;
      for (final palette in BotanicalPalette.values) {
        for (final brightness in Brightness.values) {
          await tester.pumpWidget(
            _wrap(
              Column(
                children: [
                  for (final tone in NouveauVitalityTone.values)
                    NouveauVitalityRow(
                      label: 'Sci-Fi & Cyberpunk Speculative Fiction',
                      categoryLabel: 'Genre',
                      stageLabel: tone.name,
                      tone: tone,
                      strength: tone == NouveauVitalityTone.cooling
                          ? double.nan
                          : 0.72,
                      metricsLabel: 'Shown 24 · Clicks 6 · Converted 3',
                      conversionLabel: 'CVR 18%',
                      boosted: tone == NouveauVitalityTone.rising,
                      snoozed: tone == NouveauVitalityTone.cooling,
                      boostTooltip: 'Boost ${tone.name}',
                      snoozeTooltip: 'Snooze ${tone.name}',
                      onBoost: tone == NouveauVitalityTone.rising
                          ? () => boosts++
                          : null,
                      onSnooze: tone == NouveauVitalityTone.cooling
                          ? () => snoozes++
                          : null,
                    ),
                ],
              ),
              palette: palette,
              brightness: brightness,
              width: 320,
              textScale: 1.75,
              disableAnimations: true,
            ),
          );
          expect(tester.takeException(), isNull);
        }
      }

      await tester.ensureVisible(find.byTooltip('Boost rising'));
      await tester.pump();
      await tester.tap(find.byTooltip('Boost rising'));
      await tester.ensureVisible(find.byTooltip('Snooze cooling'));
      await tester.pump();
      await tester.tap(find.byTooltip('Snooze cooling'));
      expect((boosts, snoozes), (1, 1));
      expect(
        tester
            .getSemantics(find.byTooltip('Boost rising'))
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isTrue,
      );
    },
  );
}
