import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  testWidgets(
    'a wrapped sheet header leaves options reachable after rotation',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 780);
      tester.view.padding = const FakeViewPadding(bottom: 32);
      tester.view.viewPadding = const FakeViewPadding(bottom: 32);
      addTearDown(tester.view.reset);
      int? chosen;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(
            BotanicalPalette.coralRose,
            Brightness.light,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  chosen = await showNouveauSelectOptionSheet<int?>(
                    context: context,
                    title: 'Reading progress',
                    badgeText: 'Sync on tap',
                    selectedValue: null,
                    options: const [
                      NouveauSelectOption(
                        value: 1,
                        label: 'Add 1 chapter',
                        tag: '14 → 15 / 18',
                      ),
                      NouveauSelectOption(
                        value: 2,
                        label: 'Add 1 volume',
                        tag: '2 → 3 / 3',
                      ),
                    ],
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final badge = find.text('Sync on tap');
      final volume = find.text('Add 1 volume');
      final pinned = tester.getTopLeft(badge);
      expect(badge.hitTestable(), findsOneWidget);
      await tester.ensureVisible(volume);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(badge), pinned);

      tester.view.physicalSize = const Size(568, 320);
      await tester.pumpAndSettle();
      await tester.ensureVisible(volume);
      await tester.pumpAndSettle();
      expect(chosen, isNull);
      expect(volume.hitTestable(), findsOneWidget);
      await tester.tap(volume);
      await tester.pumpAndSettle();
      expect(chosen, 2);
      expect(tester.takeException(), isNull);
    },
  );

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
