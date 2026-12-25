import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';
import 'package:shiori_ui_example/main.dart';

void main() {
  Future<void> pumpShowcaseAt(
    WidgetTester tester,
    Size logicalSize,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = logicalSize;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const ShioriShowcaseApp());
    // Let finite intro animations (brush underline, charts) advance cleanly.
    await tester.pump(const Duration(milliseconds: 800));
    expect(tester.takeException(), isNull);

    // Switch through all 4 views via nav bar (desktop) or dock (mobile).
    final isCompact = logicalSize.width < 640;
    final navScope = isCompact
        ? find.byType(ShioriNavigationDock)
        : find.byType(ShioriAppBar);
    expect(navScope, findsOneWidget);

    for (final label in <String>['控制台', '数字花园', '组件工坊', '扉页']) {
      await tester.tap(
        find.descendant(of: navScope, matching: find.text(label)),
      );
      await tester.pump(const Duration(milliseconds: 800));
      expect(
        tester.takeException(),
        isNull,
        reason: 'Unexpected exception on view "$label" at $logicalSize',
      );
    }
  }

  testWidgets('renders all 4 views without overflow at desktop 1440x900', (
    WidgetTester tester,
  ) async {
    await pumpShowcaseAt(tester, const Size(1440, 900));

    // Toggle dark mode via theme toggle button.
    final toggleFinder = find.bySemanticsLabel('切换至夜间模式（夜）');
    expect(toggleFinder, findsOneWidget);
    await tester.tap(toggleFinder);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);

    // Scroll 向日葵之夜 preset card cleanly into view and verify constellation swap.
    final himawari = find.text('向日葵之夜').first;
    await Scrollable.ensureVisible(
      tester.element(himawari),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(himawari);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ShioriSunflowerConstellation), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders all 4 views without overflow at mobile 420x800', (
    WidgetTester tester,
  ) async {
    await pumpShowcaseAt(tester, const Size(420, 800));
    expect(find.byType(ShioriNavigationDock), findsOneWidget);
  });
}
