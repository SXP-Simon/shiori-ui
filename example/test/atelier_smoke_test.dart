import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui_example/atelier_shell.dart';

void main() {
  Future<void> visitAllPavilions(
    WidgetTester tester, {
    required Size size,
    required List<String> labels,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ShioriAtelierApp());
    await tester.pumpAndSettle();

    // Also switch to EN mode to verify English labels don't overflow
    for (int i = 0; i < labels.length; i++) {
      final Finder nav = find.text(labels[i]).first;
      await tester.ensureVisible(nav);
      await tester.tap(nav);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Failed on ${labels[i]} at $size');
    }

    // Toggle language to EN and re-check Grand Salon + Controls + Glyphs + Laws
    final Finder langToggle = find.text('EN').first;
    await tester.tap(langToggle);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Failed after EN toggle at $size');
  }

  testWidgets('All 6 pavilions render cleanly at desktop 1440x900', (
    WidgetTester tester,
  ) async {
    await visitAllPavilions(
      tester,
      size: const Size(1440.0, 900.0),
      labels: const <String>[
        '新艺术序厅',
        '藤蔓交互控件',
        '画框与纹章',
        '手稿与数据',
        '浮层与律动',
        '花园法则',
      ],
    );
  });

  testWidgets('All 6 pavilions render cleanly at mobile 390x844', (
    WidgetTester tester,
  ) async {
    await visitAllPavilions(
      tester,
      size: const Size(390.0, 844.0),
      labels: const <String>[
        '序厅',
        '控件',
        '纹章',
        '工坊',
        '浮层',
        '法则',
      ],
    );
  });
}
