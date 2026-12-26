import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  testWidgets(
    'A long route tag wraps and remains tappable at large text sizes',
    (tester) async {
      tester.view.physicalSize = const Size(280, 860);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const tag = '原生 HLS 直连 · 本番偏好';
      int? chosen;

      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(BotanicalPalette.iris, Brightness.dark),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.8)),
            child: child!,
          ),
          home: Scaffold(
            body: Center(
              child: Builder(
                builder: (context) => NouveauTheaterRoutePill(
                  label: '线路',
                  highlighted: true,
                  onTap: () async {
                    chosen = await showNouveauSelectOptionSheet<int>(
                      context: context,
                      title: '选择线路',
                      selectedValue: 1,
                      options: const [
                        NouveauSelectOption(value: 1, label: '主线路', tag: tag),
                        NouveauSelectOption(value: 2, label: '备用'),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('线路'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final badge = find.text(tag);
      expect(
        tester.getTopLeft(badge).dy,
        greaterThan(tester.getBottomLeft(find.text('主线路')).dy),
      );
      await tester.ensureVisible(badge);
      await tester.tap(badge);
      await tester.pumpAndSettle();
      expect(chosen, 1);
      expect(badge, findsNothing);
    },
  );
}
