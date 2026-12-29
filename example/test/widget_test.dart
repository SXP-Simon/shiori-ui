import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';
import 'package:shiori_ui_example/main.dart';

void main() {
  testWidgets(
    'Showcase app navigates tabs, switches themes, and opens detail & theater',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      Future<void> pumpFrames([int ms = 550]) async {
        await tester.pump();
        await tester.pump(Duration(milliseconds: ms));
      }

      await tester.pumpWidget(const ShioriShowcaseApp());
      await pumpFrames(600);

      // Verify 4 dock labels exist on Home
      expect(find.text('首页'), findsOneWidget);
      expect(find.text('放送表'), findsOneWidget);
      expect(find.text('探索'), findsOneWidget);
      expect(find.text('书签匣'), findsOneWidget);

      // Visit Schedule tab
      await tester.tap(find.text('放送表'));
      await pumpFrames();
      expect(find.text('每日放送表'), findsOneWidget);

      // Visit Discover tab and toggle filter panel
      await tester.tap(find.text('探索'));
      await pumpFrames();
      await tester.tap(find.text('筛选'));
      await pumpFrames(400);
      expect(find.text('题材'), findsOneWidget);

      // Visit Shelf tab and switch palette + dark mode
      await tester.tap(find.text('书签匣'));
      await pumpFrames();
      await tester.tap(find.text('天青蓝'));
      await tester.tap(find.text('深色'));
      await pumpFrames(700);

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      final theme = Theme.of(tester.element(find.byWidget(scaffold)));
      expect(theme.scaffoldBackgroundColor, NouveauColors.obsidian);

      await tester.tap(find.text('空态与骨架'));
      await pumpFrames();
      expect(find.byType(NouveauCrestEmptyState), findsOneWidget);
      final preview = find.text('预览加载失败');
      expect(preview.hitTestable(), findsOneWidget);
      final inset = NouveauAdaptiveShell.bottomInsetOf(tester.element(preview));
      expect(inset, greaterThan(0));
      expect(tester.getBottomLeft(preview).dy, lessThan(844 - inset));
      await tester.tap(preview);
      await pumpFrames();
      expect(find.byType(NouveauSliverRemainingSpace), findsOneWidget);
      expect(find.textContaining('模拟加载失败'), findsOneWidget);
      await tester.tap(find.text('重试'));
      await pumpFrames();
      expect(find.text('暂无追番收藏'), findsOneWidget);
      await tester.tap(find.text('前往探索'));
      await pumpFrames();
      expect(find.text('题材'), findsOneWidget);
      await tester.tap(find.text('书签匣'));
      await pumpFrames();
      await tester.tap(find.text('偏好与弹层'));
      await pumpFrames();

      // Open Detail -> Theater on wide viewport
      tester.view.physicalSize = const Size(1280, 800);
      await pumpFrames(400);
      await tester.ensureVisible(find.text('详情与剧场工作台'));
      await tester.pump();
      await tester.tap(find.text('详情与剧场工作台'));
      await pumpFrames();

      expect(find.byType(NouveauArchFrame), findsOneWidget);
      expect(find.text('选集列表'), findsOneWidget);

      final seasons = find.byType(NouveauSeasonStrip);
      await tester.ensureVisible(seasons);
      await pumpFrames();
      Future<void> season(String caption, int length) async {
        await tester.tap(
          find.descendant(of: seasons, matching: find.text(caption)),
        );
        await pumpFrames();
        final grid = tester.widget<NouveauEpisodePillGrid>(
          find.byType(NouveauEpisodePillGrid),
        );
        expect(grid.episodes, hasLength(length));
      }

      await season('2026', 12);
      await season('OVA', 1);
      await season('2023', 64);

      await tester.ensureVisible(find.text('继续观看 · EP 4'));
      await tester.pump();
      await tester.tap(find.text('继续观看 · EP 4'));
      await pumpFrames();

      expect(find.byType(NouveauTheaterWorkbench), findsOneWidget);
      expect(find.byType(NouveauCinemaBars), findsOneWidget);
      await tester.tap(find.byTooltip('收起侧栏'));
      await pumpFrames();
      expect(find.byType(NouveauTheaterConsoleCard), findsNothing);
      await tester.tap(find.byTooltip('展开侧栏'));
      await pumpFrames();
      expect(find.byType(NouveauTheaterConsoleCard), findsOneWidget);

      await tester.tap(find.byType(NouveauCinemaSkipButton));
      await pumpFrames();
      expect(find.text('10:07 / 24:10'), findsOneWidget);
      final timeline = find.byType(NouveauCinemaSeekBar);
      final playback = find.byType(NouveauCinemaPlayPauseButton);
      final fullscreen = find.byType(NouveauCinemaFullscreenButton);
      await tester.tap(playback);
      await pumpFrames(2150);
      expect(find.text('10:09 / 24:10'), findsOneWidget);
      expect(
        tester.widget<NouveauCinemaPlayPauseButton>(playback).playing,
        isTrue,
      );
      await tester.tap(playback);
      await pumpFrames(1250);
      expect(find.text('10:09 / 24:10'), findsOneWidget);
      await tester.tap(fullscreen);
      await pumpFrames();
      expect(
        tester.widget<NouveauCinemaFullscreenButton>(fullscreen).fullscreen,
        isTrue,
      );
      expect(find.byType(NouveauTheaterConsoleCard), findsNothing);
      expect(
        tester.getSize(find.byType(NouveauCinemaBars)),
        const Size(1280, 800),
      );
      await tester.tap(fullscreen);
      await pumpFrames();
      expect(find.byType(NouveauTheaterConsoleCard), findsOneWidget);
      expect(find.text('10:09 / 24:10'), findsOneWidget);
      await tester.tap(timeline);
      await pumpFrames();
      expect(
        tester.widget<NouveauCinemaSeekBar>(timeline).position.inSeconds,
        closeTo(725, 1),
      );
      await tester.tap(find.byType(NouveauCinemaNextButton));
      await pumpFrames();
      expect(
        tester.widget<NouveauCinemaSeekBar>(timeline).position,
        Duration.zero,
      );
      tester.view.physicalSize = const Size(320, 720);
      await pumpFrames();
      expect(find.text('00:00 / 24:10'), findsOneWidget);
      expect(find.byTooltip('收起侧栏'), findsNothing);
      await tester.tap(fullscreen);
      await pumpFrames();
      expect(
        tester.getSize(find.byType(NouveauCinemaBars)),
        const Size(320, 720),
      );
      await tester.binding.handlePopRoute();
      await pumpFrames();
      expect(find.byType(NouveauTheaterConsoleCard), findsOneWidget);
      expect(find.text('00:00 / 24:10'), findsOneWidget);
      await tester.tap(find.byTooltip('返回'));
      await pumpFrames();
      expect(find.text('继续观看 · EP 5'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
