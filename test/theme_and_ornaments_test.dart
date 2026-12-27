import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  testWidgets('Use Coral Rose inks without reindexing stored accents', (
    tester,
  ) async {
    expect(BotanicalPalette.values.map((value) => value.name), [
      'celadon',
      'iris',
      'coralRose',
      'azure',
    ]);
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        Theme(
          data: ThemeData(brightness: brightness),
          child: Builder(
            builder: (context) {
              expect(context.nouveauKind, BotanicalPalette.coralRose);
              expect(
                context.nouveau.scheme.primary,
                brightness == Brightness.dark
                    ? NouveauColors.roseQuartz
                    : NouveauColors.coralRose,
              );
              return const SizedBox();
            },
          ),
        ),
      );
    }
  });

  test(
    'All 4 BotanicalPalettes meet WCAG >= 4.5:1 onPrimary & obsidian dark mode',
    () {
      for (final kind in BotanicalPalette.values) {
        final light = NouveauPalette.of(kind, Brightness.light);
        final dark = NouveauPalette.of(kind, Brightness.dark);

        expect(
          _contrastRatio(light.scheme.primary, light.scheme.onPrimary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(dark.scheme.primary, dark.scheme.onPrimary),
          greaterThanOrEqualTo(4.5),
        );
        expect(dark.scheme.surface, NouveauColors.obsidian);
        expect(dark.glassFill, NouveauColors.smokedGlass);

        final themeLight = buildNouveauTheme(kind, Brightness.light);
        final themeDark = buildNouveauTheme(kind, Brightness.dark);
        expect(themeDark.scaffoldBackgroundColor, NouveauColors.obsidian);
        expect(
          themeLight.textTheme.titleLarge?.fontFamily,
          kNouveauDisplayFont,
        );
        expect(themeLight.textTheme.bodyMedium?.fontFamily, kNouveauCjkFont);
        expect(
          themeLight.textTheme.titleLarge?.fontFamilyFallback,
          contains('LXGWWenKai'),
        );

        final mid = light.lerp(dark, 0.5);
        expect(mid.kind, dark.kind);
        expect(
          mid.copyWith(swatchColor: NouveauColors.gold).swatchColor,
          NouveauColors.gold,
        );
      }
    },
  );

  testWidgets('Ornaments and NouveauBotanicalOrb render & respond to taps', (
    WidgetTester tester,
  ) async {
    var pressed = false;
    var orbTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                const NouveauWaveDivider(blossom: true),
                const NouveauArchFrame(
                  width: 118,
                  height: 174,
                  child: ColoredBox(color: NouveauColors.forest),
                ),
                NouveauVineCard(
                  child: NouveauVineButton(
                    icon: Icons.play_arrow_rounded,
                    label: '立即观看',
                    onPressed: () => pressed = true,
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: NouveauVineButton(
                    icon: Icons.science_rounded,
                    label: '测试 XPath 超长按钮文案不溢出',
                    onPressed: () {},
                  ),
                ),
                const ShioriCrest(size: 72),
                NouveauBotanicalOrb(
                  label: BotanicalPalette.azure.displayLabelZh,
                  color: NouveauColors.azure,
                  selected: true,
                  onTap: () => orbTapped = true,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.byType(NouveauWaveDivider), findsOneWidget);
    expect(find.byType(NouveauArchFrame), findsOneWidget);
    expect(find.byType(NouveauVineCard), findsOneWidget);
    expect(find.byType(ShioriCrest), findsOneWidget);

    await tester.tap(find.text('立即观看'));
    await tester.tap(find.text('天青蓝'));
    await tester.pump(const Duration(milliseconds: 350));

    expect(pressed, isTrue);
    expect(orbTapped, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('context.nouveau falls back cleanly without extension', (
    WidgetTester tester,
  ) async {
    late NouveauPalette resolved;
    late BotanicalPalette kind;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Builder(
          builder: (context) {
            resolved = context.nouveau;
            kind = context.nouveauKind;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(kind, BotanicalPalette.coralRose);
    expect(resolved.brightness, Brightness.dark);
    expect(resolved.scheme.surface, NouveauColors.obsidian);
  });
}
