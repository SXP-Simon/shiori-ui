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

      // Open Detail -> Theater on wide viewport
      tester.view.physicalSize = const Size(1280, 800);
      await pumpFrames(400);
      await tester.ensureVisible(find.text('详情与剧场工作台'));
      await tester.pump();
      await tester.tap(find.text('详情与剧场工作台'));
      await pumpFrames();

      expect(find.byType(NouveauArchFrame), findsOneWidget);
      expect(find.text('选集列表'), findsOneWidget);

      await tester.ensureVisible(find.text('继续观看 · EP 4'));
      await tester.pump();
      await tester.tap(find.text('继续观看 · EP 4'));
      await pumpFrames();

      expect(find.byType(NouveauTheaterWorkbench), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
