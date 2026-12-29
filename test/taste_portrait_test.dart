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
}
