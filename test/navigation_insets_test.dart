import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  testWidgets('bottom inset follows dock geometry, keyboard and custom rail', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1220, 780);
    addTearDown(tester.view.reset);
    const page = ValueKey('content');
    const end = ValueKey('last-visible-position');

    Future<void> resize({
      double width = 390,
      double keyboard = 0,
      bool hasDock = true,
      bool expanded = false,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(
            BotanicalPalette.coralRose,
            Brightness.light,
          ),
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(1220, 780),
              viewInsets: EdgeInsets.only(bottom: keyboard),
              viewPadding: const EdgeInsets.only(bottom: 27),
              padding: EdgeInsets.only(bottom: keyboard == 0 ? 27 : 0),
            ),
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: NouveauAdaptiveShell(
                  wideBreakpoint: 610,
                  dockBottomInset: 23,
                  selectedIndex: 0,
                  onSelect: (_) {},
                  icons: hasDock ? const [Icons.home] : const [],
                  railHeader: expanded ? const Text('Rail') : null,
                  pages: [
                    Builder(
                      builder: (context) => Padding(
                        key: page,
                        padding: EdgeInsets.only(
                          bottom: NouveauAdaptiveShell.bottomInsetOf(context),
                        ),
                        child: const SizedBox.expand(key: end),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    double last() => tester.getBottomLeft(find.byKey(end)).dy;
    final dock = find.byType(PrismGlassDock);
    await resize();
    expect(last(), tester.getTopLeft(dock).dy);
    expect(last(), 780 - 27 - 23 - PrismGlassDock.horizontalExtent);
    expect(
      NouveauAdaptiveShell.scrollPaddingOf(tester.element(find.byKey(end))),
      780 - last() + 24,
    );
    await resize(keyboard: 290);
    expect(dock, findsNothing);
    expect(last(), 780 - 290);
    await resize(width: 650);
    expect(tester.widget<PrismGlassDock>(dock).vertical, isTrue);
    expect(last(), 780 - 27);
    await resize(width: 1180, expanded: true);
    expect(tester.widget<PrismGlassDock>(dock).expanded, isTrue);
    expect(last(), 780 - 27);
    await resize(hasDock: false);
    expect(last(), 780 - 27);
    await resize();
    expect(tester.getBottomLeft(find.byKey(page)).dy, 780);
    expect(last(), tester.getTopLeft(dock).dy);
  });

  testWidgets('ordinary routes use only the remaining safe area', (
    tester,
  ) async {
    final insets = <double>[];
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(bottom: 33)),
        child: Builder(
          builder: (context) {
            insets.add(NouveauAdaptiveShell.bottomInsetOf(context));
            return SafeArea(
              child: Builder(
                builder: (context) {
                  insets.add(NouveauAdaptiveShell.bottomInsetOf(context));
                  return const SizedBox();
                },
              ),
            );
          },
        ),
      ),
    );
    expect(insets, [33, 0]);
  });
}
