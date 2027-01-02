import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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
            .hasAction(ui.SemanticsAction.tap),
        isTrue,
      );
    },
  );

  testWidgets(
    'taste strip, persona card, guide banner, and poster badge survive all palettes at 280px/2.0x',
    (tester) async {
      var stripTaps = 0;
      var stripActions = 0;
      var shareTaps = 0;
      var copyTaps = 0;
      var seedTaps = 0;
      var guideActions = 0;
      var dismisses = 0;

      for (final palette in BotanicalPalette.values) {
        for (final brightness in Brightness.values) {
          await tester.pumpWidget(
            _wrap(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NouveauTasteStrip(
                    title: '星海科幻守望者',
                    subtitle: '近期正被治愈日常悄悄打动',
                    recipeLabel: '均衡配方',
                    privacyLabel: '纯本机 · 零上传',
                    actionLabel: '分享图卡',
                    tone: NouveauVitalityTone.rising,
                    onTap: () => stripTaps++,
                    onAction: () => stripActions++,
                  ),
                  const SizedBox(height: 12),
                  NouveauTastePersonaCard(
                    kicker: '本机口味画像',
                    title: '星海科幻守望者',
                    narrative: '偏好有呼吸感的幻想世界与温柔日常。',
                    privacyLabel: '纯本机 · 零网络上传',
                    badges: const ['均衡配方', '多样性 78%', '成长中'],
                    shareLabel: '分享口味图卡',
                    onShare: () => shareTaps++,
                    copyLabel: '复制摘要',
                    onCopy: () => copyTaps++,
                  ),
                  const SizedBox(height: 12),
                  NouveauTasteGuideBanner(
                    icon: Icons.spa_outlined,
                    title: '点亮你喜欢的题材',
                    message: '轻点几个题材即可在纯本机生成你的推荐画像。',
                    privacyNote: '所有记录仅留存在本机，零上传',
                    seeds: [
                      NouveauTasteSeedOption(
                        label: '科幻',
                        selected: true,
                        onTap: () => seedTaps++,
                      ),
                      NouveauTasteSeedOption(
                        label: '治愈',
                        selected: false,
                        onTap: () => seedTaps++,
                      ),
                    ],
                    actionLabel: '一键破圈呼吸',
                    onAction: () => guideActions++,
                    dismissTooltip: '关闭引导',
                    onDismiss: () => dismisses++,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 140,
                    child: NouveauPosterCard(
                      title: '星海航迹录',
                      recommendationBadge: '增长 · 科幻',
                      recommendationTone: NouveauVitalityTone.rising,
                      badgeFallback: '★ 8.6',
                      placeholder: const NouveauBotanicalPlaceholder(),
                      onTap: () {},
                    ),
                  ),
                ],
              ),
              palette: palette,
              brightness: brightness,
              width: 280,
              textScale: 2.0,
              disableAnimations: true,
            ),
          );
          expect(tester.takeException(), isNull);
        }
      }

      // Exercise callbacks and keyboard focus
      await tester.ensureVisible(find.text('星海科幻守望者').first);
      await tester.tap(find.text('星海科幻守望者').first);
      await tester.ensureVisible(find.text('分享图卡'));
      await tester.tap(find.text('分享图卡'));
      await tester.ensureVisible(find.text('分享口味图卡'));
      await tester.tap(find.text('分享口味图卡'));
      await tester.ensureVisible(find.text('复制摘要'));
      await tester.tap(find.text('复制摘要'));
      await tester.ensureVisible(find.text('治愈'));
      await tester.tap(find.text('治愈'));
      await tester.ensureVisible(find.text('一键破圈呼吸'));
      await tester.tap(find.text('一键破圈呼吸'));
      await tester.ensureVisible(find.byTooltip('关闭引导'));
      await tester.tap(find.byTooltip('关闭引导'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(stripTaps, 1);
      expect(stripActions, 1);
      expect(shareTaps, 1);
      expect(copyTaps, 1);
      expect(seedTaps, 1);
      expect(guideActions, 1);
      expect(dismisses, 1);
    },
  );

  testWidgets(
    'NouveauTastePersonaCard omits optional kicker and privacy label cleanly',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          NouveauTastePersonaCard(
            title: '常看科幻与悬疑',
            narrative: '平时爱看节奏紧凑的科幻和推理。',
            shareLabel: '分享海报',
            onShare: () {},
          ),
          palette: BotanicalPalette.iris,
          brightness: Brightness.dark,
          width: 320,
          textScale: 1.5,
          disableAnimations: true,
        ),
      );
      expect(find.text('常看科幻与悬疑'), findsOneWidget);
      expect(find.byIcon(Icons.verified_user_outlined), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'NouveauTasteShareCard renders minimalist exhibition poster without disclaimers',
    (tester) async {
      final captureKey = GlobalKey();
      await tester.pumpWidget(
        _wrap(
          NouveauTasteShareCard(
            captureKey: captureKey,
            title: '常看科幻与悬疑',
            slices: const [
              NouveauCompositionSlice(
                label: '常看',
                fraction: 0.42,
                color: Colors.pink,
                valueLabel: '42%',
              ),
              NouveauCompositionSlice(
                label: '近期',
                fraction: 0.24,
                color: Colors.teal,
                valueLabel: '24%',
              ),
              NouveauCompositionSlice(
                label: '口碑',
                fraction: 0.20,
                color: Colors.amber,
                valueLabel: '20%',
              ),
              NouveauCompositionSlice(
                label: '尝鲜',
                fraction: 0.14,
                color: Colors.blueGrey,
                valueLabel: '14%',
              ),
            ],
            facets: const [
              NouveauTasteFacetSummary(
                label: '科幻',
                stageLabel: '常看',
                tone: NouveauVitalityTone.core,
                strength: 0.88,
              ),
              NouveauTasteFacetSummary(
                label: '日常',
                stageLabel: '最近',
                tone: NouveauVitalityTone.rising,
                strength: 0.72,
              ),
            ],
          ),
          palette: BotanicalPalette.coralRose,
          brightness: Brightness.light,
          width: 420,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.verified_user_outlined), findsNothing);
      expect(find.text('常看科幻与悬疑'), findsOneWidget);
      final boundary =
          captureKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2.0);
        try {
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          return data?.buffer.asUint8List();
        } finally {
          image.dispose();
        }
      });
      expect(bytes, isNotNull);
      expect(bytes!.length, greaterThan(5000));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'NouveauTasteShareCard supports optional header and footer slots via RepaintBoundary',
    (tester) async {
      final captureKey = GlobalKey();
      await tester.pumpWidget(
        _wrap(
          NouveauTasteShareCard(
            captureKey: captureKey,
            kicker: 'SHIORI',
            title: 'Sci-Fi & Mystery',
            subtitle: 'Balanced picks with room for surprises.',
            recipeLabel: 'Balanced',
            privacyBadge: 'On-device',
            compositionTitle: 'Mix',
            slices: const [
              NouveauCompositionSlice(
                label: 'Core',
                fraction: 0.50,
                color: Colors.pink,
                valueLabel: '50%',
              ),
              NouveauCompositionSlice(
                label: 'Fresh',
                fraction: 0.50,
                color: Colors.teal,
                valueLabel: '50%',
              ),
            ],
            facetsTitle: 'Top genres',
            facets: const [
              NouveauTasteFacetSummary(
                label: 'Sci-Fi',
                stageLabel: 'Core',
                tone: NouveauVitalityTone.core,
                strength: 0.88,
              ),
            ],
            footerNote: 'Generated locally',
          ),
          palette: BotanicalPalette.azure,
          brightness: Brightness.dark,
          width: 420,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SHIORI'), findsOneWidget);
      expect(find.text('On-device'), findsOneWidget);
      expect(find.text('Generated locally'), findsOneWidget);
      final boundary =
          captureKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2.0);
        try {
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          return data?.buffer.asUint8List();
        } finally {
          image.dispose();
        }
      });
      expect(bytes, isNotNull);
      expect(bytes!.length, greaterThan(5000));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'NouveauTasteMap and NouveauTasteTagChip handle all palettes at 280px/2.0x and taps',
    (tester) async {
      var tileTaps = 0;
      var chipTaps = 0;
      for (final palette in BotanicalPalette.values) {
        for (final brightness in Brightness.values) {
          await tester.pumpWidget(
            _wrap(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NouveauTasteMap(
                    tiles: [
                      NouveauTasteTileData(
                        label: '科幻',
                        stageLabel: '常看',
                        tone: NouveauVitalityTone.core,
                        strength: double.nan,
                        overrideState: NouveauTasteOverrideState.boost,
                        onTap: () => tileTaps++,
                      ),
                      const NouveauTasteTileData(
                        label: '悬疑',
                        stageLabel: '最近',
                        tone: NouveauVitalityTone.rising,
                        strength: 0.72,
                      ),
                      const NouveauTasteTileData(
                        label: '机战',
                        stageLabel: '少推',
                        tone: NouveauVitalityTone.cooling,
                        strength: 0.18,
                        overrideState: NouveauTasteOverrideState.snooze,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      NouveauTasteTagChip(
                        label: '轻百',
                        subtitle: '常看',
                        onTap: () => chipTaps++,
                      ),
                      const NouveauTasteTagChip(
                        label: '赛博朋克',
                        state: NouveauTasteOverrideState.boost,
                      ),
                      const NouveauTasteTagChip(
                        label: '后宫',
                        state: NouveauTasteOverrideState.snooze,
                      ),
                    ],
                  ),
                ],
              ),
              palette: palette,
              brightness: brightness,
              width: 280,
              textScale: 2.0,
              disableAnimations: true,
            ),
          );
          expect(tester.takeException(), isNull);
        }
      }

      await tester.ensureVisible(find.text('科幻'));
      await tester.tap(find.text('科幻'));
      await tester.ensureVisible(find.text('轻百'));
      await tester.tap(find.text('轻百'));
      expect((tileTaps, chipTaps), (1, 1));
    },
  );

  testWidgets(
    'NouveauBookmarkMascot renders every mood and toggles wink on tap',
    (tester) async {
      var taps = 0;
      for (final mood in NouveauMascotMood.values) {
        await tester.pumpWidget(
          _wrap(
            Center(
              child: NouveauBookmarkMascot(
                mood: mood,
                size: 62,
                semanticLabel: 'Shiori mascot ${mood.name}',
                onTap: () => taps++,
              ),
            ),
            palette: BotanicalPalette.coralRose,
            brightness: mood.index.isEven ? Brightness.light : Brightness.dark,
          ),
        );
        expect(
          find.bySemanticsLabel('Shiori mascot ${mood.name}'),
          findsOneWidget,
        );
        await tester.tap(find.byType(NouveauBookmarkMascot));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
      expect(taps, NouveauMascotMood.values.length);
    },
  );

  testWidgets(
    'NouveauCompositionRing handles invalid fractions, pill toggle, and semantics',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          const NouveauCompositionRing(
            semanticsLabel: 'Recommendation mix',
            title: '常看科幻与悬疑',
            subtitle: '这段时间点开科幻和悬疑最多。',
            slices: [
              NouveauCompositionSlice(
                label: '常看',
                fraction: 0.42,
                color: Colors.teal,
                valueLabel: '42%',
              ),
              NouveauCompositionSlice(
                label: '近期',
                fraction: 0.24,
                color: Colors.blue,
                valueLabel: '24%',
              ),
              NouveauCompositionSlice(
                label: '无效',
                fraction: double.nan,
                color: Colors.red,
                valueLabel: '—',
              ),
              NouveauCompositionSlice(
                label: '空项',
                fraction: 0,
                color: Colors.grey,
                valueLabel: '0%',
              ),
            ],
          ),
          palette: BotanicalPalette.iris,
          brightness: Brightness.dark,
          width: 390,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Recommendation mix'), findsOneWidget);
      expect(find.byType(NouveauBookmarkMascot), findsOneWidget);
      await tester.tap(find.text('常看'));
      await tester.pumpAndSettle();
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('常看 42%'))
            .getSemanticsData()
            .hasFlag(ui.SemanticsFlag.isSelected),
        isTrue,
      );
      await tester.tap(find.text('常看'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'NouveauTasteMap organic pebble mosaic handles 2, 4, and 7 weighted stones and taps',
    (tester) async {
      final tapped = <String>[];
      List<NouveauTasteTileData> makeTiles(int count) => [
        for (var i = 0; i < count; i++)
          NouveauTasteTileData(
            label: ['科幻', '轻百', '智斗', '悬疑', '治愈', '时间循环', '日常'][i],
            stageLabel: ['最近', '最近', '最近', '常看', '常看', '重温', '尝鲜'][i],
            tone: [
              NouveauVitalityTone.rising,
              NouveauVitalityTone.rising,
              NouveauVitalityTone.rising,
              NouveauVitalityTone.core,
              NouveauVitalityTone.core,
              NouveauVitalityTone.reviving,
              NouveauVitalityTone.sprouting,
            ][i],
            strength: [0.95, 0.72, 0.64, 0.56, 0.48, 0.40, 0.30][i],
            overrideState: i == 0
                ? NouveauTasteOverrideState.boost
                : NouveauTasteOverrideState.normal,
            onTap: () =>
                tapped.add(['科幻', '轻百', '智斗', '悬疑', '治愈', '时间循环', '日常'][i]),
          ),
      ];

      for (final count in [2, 4, 7]) {
        tapped.clear();
        await tester.pumpWidget(
          _wrap(
            NouveauTasteMap(tiles: makeTiles(count)),
            palette: BotanicalPalette.iris,
            brightness: Brightness.dark,
            width: 404,
            textScale: 1.0,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('科幻'), findsOneWidget);
        await tester.tap(find.text('科幻'));
        await tester.pump();
        expect(tapped, ['科幻']);
        expect(tester.takeException(), isNull);
      }

      // Tap last small pebble on the 7-stone mosaic as well.
      await tester.tap(find.text('日常'));
      await tester.pump();
      expect(tapped, ['科幻', '日常']);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'NouveauOklch and NouveauDualTokenScale guarantee gamut safety, low-chroma soft surfaces, and WCAG contrast for presets and arbitrary seeds',
    () {
      // Complementary blend avoids crossing grey center and preserves chroma.
      final red = NouveauOklch.fromColor(const Color(0xFFD63B3B));
      final cyan = NouveauOklch.fromColor(const Color(0xFF2AA8A8));
      final fused = NouveauOklch.blend(red, cyan, 0.32);
      expect(fused.c, greaterThan(0.08));

      // All 4 built-in botanical palettes in both light & dark modes.
      for (final kind in BotanicalPalette.values) {
        for (final brightness in Brightness.values) {
          final p = NouveauPalette.of(kind, brightness);
          final t = p.tokens;
          expect(t.series.length, 7);
          expect(t.seriesSofts.length, 7);
          expect(t.seriesInks.length, 7);
          expect(t.seriesLines.length, 7);
          expect(t.glazeFills.length, 7);
          expect(t.glazeInks.length, 7);
          expect(t.glazeLines.length, 7);
          for (final soft in t.seriesSofts) {
            expect(
              NouveauOklch.fromColor(soft).c,
              lessThanOrEqualTo(0.064),
              reason: '$kind/$brightness soft tile chroma exceeded 1/3/6 cap',
            );
          }
          expect(
            NouveauOklch.contrastRatio(t.controlStart, t.controlForeground),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            NouveauOklch.contrastRatio(t.controlEnd, t.controlForeground),
            greaterThanOrEqualTo(4.5),
          );
          for (var i = 0; i < t.series.length; i++) {
            expect(
              NouveauOklch.contrastRatio(t.seriesInks[i], t.seriesSofts[i]),
              greaterThanOrEqualTo(4.5),
            );
            expect(
              NouveauOklch.contrastRatio(t.glazeInks[i], t.glazeFills[i]),
              greaterThanOrEqualTo(4.5),
            );
          }
        }
      }

      // Arbitrary dual-token pairs: close-analogous, complementary, warm/cool, neutral.
      const pairs = <(Color, Color)>[
        (Color(0xFF3C96CA), Color(0xFF2F86BD)), // near-monochrome blue pair
        (Color(0xFFD94A5A), Color(0xFF2E8B6E)), // complementary rose + emerald
        (Color(0xFFC98A2E), Color(0xFF47579E)), // amber + indigo
        (Color(0xFF6B7280), Color(0xFF9D5B8B)), // neutral slate + plum
      ];
      for (final (primary, secondary) in pairs) {
        for (final brightness in Brightness.values) {
          final p = NouveauPalette.fromSeeds(
            primary: primary,
            secondary: secondary,
            brightness: brightness,
          );
          final t = p.tokens;
          expect(
            NouveauOklch.contrastRatio(t.controlStart, t.controlForeground),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            NouveauOklch.contrastRatio(t.primaryInk, t.primarySoft),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            NouveauOklch.contrastRatio(t.secondaryInk, t.secondarySoft),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            NouveauOklch.contrastRatio(t.series[0], p.scheme.surface),
            greaterThanOrEqualTo(3.0),
          );
          expect(
            NouveauOklch.contrastRatio(t.series[1], p.scheme.surface),
            greaterThanOrEqualTo(3.0),
          );
          for (var i = 0; i < t.glazeFills.length; i++) {
            expect(
              NouveauOklch.contrastRatio(t.glazeInks[i], t.glazeFills[i]),
              greaterThanOrEqualTo(4.5),
            );
          }
        }
      }
    },
  );

  testWidgets(
    'NouveauTasteShareCard renders cleanly with custom dual-token buildNouveauThemeFromSeeds',
    (tester) async {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildNouveauThemeFromSeeds(
              primary: const Color(0xFF3C96CA),
              secondary: const Color(0xFFB35C7E),
              brightness: brightness,
            ),
            home: Scaffold(
              body: Center(
                child: Builder(
                  builder: (context) {
                    final p = context.nouveau;
                    return NouveauTasteShareCard(
                      title: '常看日常与治愈',
                      slices: [
                        NouveauCompositionSlice(
                          label: '常看',
                          fraction: 0.76,
                          color: p.compositionAnchor,
                          valueLabel: '76%',
                        ),
                        NouveauCompositionSlice(
                          label: '近期',
                          fraction: 0.03,
                          color: p.compositionMomentum,
                          valueLabel: '3%',
                        ),
                        NouveauCompositionSlice(
                          label: '口碑',
                          fraction: 0.20,
                          color: p.compositionSupport,
                          valueLabel: '20%',
                        ),
                        NouveauCompositionSlice(
                          label: '尝鲜',
                          fraction: 0.02,
                          color: p.compositionSpark,
                          valueLabel: '2%',
                        ),
                      ],
                      facets: const [
                        NouveauTasteFacetSummary(
                          label: '日常',
                          stageLabel: '重温',
                          tone: NouveauVitalityTone.reviving,
                          strength: 0.95,
                        ),
                        NouveauTasteFacetSummary(
                          label: '治愈',
                          stageLabel: '重温',
                          tone: NouveauVitalityTone.reviving,
                          strength: 0.85,
                        ),
                        NouveauTasteFacetSummary(
                          label: '百合',
                          stageLabel: '重温',
                          tone: NouveauVitalityTone.reviving,
                          strength: 0.70,
                        ),
                      ],
                      footerNote: '来查查最近你的成分',
                      footerLink: 'github.com/umbrae-lab/shiori',
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('常看日常与治愈'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'NouveauDualTokenEditor swaps, edits primary/secondary tokens, and resets cleanly',
    (tester) async {
      var primary = const Color(0xFF356EA8);
      var secondary = const Color(0xFFC47A38);
      var resetCount = 0;

      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildNouveauTheme(BotanicalPalette.azure, brightness),
            home: Scaffold(
              body: SingleChildScrollView(
                child: StatefulBuilder(
                  builder: (context, setState) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: NouveauDualTokenEditor(
                      primary: primary,
                      secondary: secondary,
                      isCustom: true,
                      onChanged: (p, s) => setState(() {
                        primary = p;
                        secondary = s;
                      }),
                      onReset: () => resetCount++,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      final beforePrimary = primary;
      final beforeSecondary = secondary;
      await tester.tap(find.byIcon(Icons.swap_horiz_rounded));
      await tester.pumpAndSettle();
      expect(primary, beforeSecondary);
      expect(secondary, beforePrimary);

      await tester.tap(find.byIcon(Icons.restart_alt_rounded));
      await tester.pumpAndSettle();
      expect(resetCount, 1);
    },
  );

  testWidgets(
    'NouveauCrestEmptyState infers oops/shy/explorer moods and honors explicit mascotMood',
    (tester) async {
      void noop() {}
      expect(
        NouveauCrestEmptyState(
          title: 'Failed to load',
          actionIcon: Icons.refresh_rounded,
          actionLabel: 'Retry',
          onAction: noop,
        ).resolvedMascotMood,
        NouveauMascotMood.oops,
      );
      expect(
        const NouveauCrestEmptyState(
          title: 'No shows this season',
          actionIcon: Icons.refresh_rounded,
        ).resolvedMascotMood,
        NouveauMascotMood.curious,
      );
      expect(
        const NouveauCrestEmptyState(
          title: 'Offline',
          actionIcon: Icons.cloud_off_outlined,
        ).resolvedMascotMood,
        NouveauMascotMood.oops,
      );
      expect(
        const NouveauCrestEmptyState(
          title: 'Restricted',
          actionIcon: Icons.lock_outline_rounded,
        ).resolvedMascotMood,
        NouveauMascotMood.shy,
      );
      expect(
        NouveauCrestEmptyState(
          title: 'Link detected',
          actionIcon: Icons.open_in_new_rounded,
          actionLabel: 'Open',
          onAction: noop,
        ).resolvedMascotMood,
        NouveauMascotMood.explorer,
      );
      expect(
        NouveauCrestEmptyState(
          title: 'Explicit override',
          actionIcon: Icons.refresh_rounded,
          actionLabel: 'Retry',
          onAction: noop,
          mascotMood: NouveauMascotMood.cozy,
        ).resolvedMascotMood,
        NouveauMascotMood.cozy,
      );

      for (final brightness in Brightness.values) {
        for (final mood in [
          NouveauMascotMood.oops,
          NouveauMascotMood.shy,
          NouveauMascotMood.curious,
        ]) {
          await tester.pumpWidget(
            _wrap(
              NouveauCrestEmptyState(
                title: 'State ${mood.name}',
                subtitle: 'Subtitle',
                mascotMood: mood,
                actionLabel: 'Retry',
                actionIcon: Icons.refresh_rounded,
                onAction: noop,
              ),
              palette: BotanicalPalette.azure,
              brightness: brightness,
            ),
          );
          await tester.pump();
          expect(find.byType(ShioriCrest), findsOneWidget);
          expect(find.byType(NouveauBookmarkMascot), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
    },
  );
}
