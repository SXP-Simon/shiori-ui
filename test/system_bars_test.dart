import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    final light = brightness == Brightness.light;
    final icons = light ? Brightness.dark : Brightness.light;
    testWidgets('system bars follow their local surfaces in $brightness', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      tester.platformDispatcher.platformBrightnessTestValue = icons;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      const insets = FakeViewPadding(top: 32, bottom: 24);
      tester.view.padding = insets;
      tester.view.viewPadding = insets;
      Future<void> show(Widget home) async {
        await tester.pumpWidget(
          MaterialApp(
            themeMode: light ? ThemeMode.light : ThemeMode.dark,
            theme: buildNouveauTheme(
              BotanicalPalette.defaultPalette,
              Brightness.light,
            ),
            darkTheme: buildNouveauTheme(
              BotanicalPalette.defaultPalette,
              Brightness.dark,
            ),
            builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: nouveauSystemBars(Theme.of(context).brightness),
              child: child!,
            ),
            home: home,
          ),
        );
        await tester.pumpAndSettle();
      }

      void check(Brightness statusIcons) {
        final style = SystemChrome.latestStyle!;
        expect(style.statusBarColor, Colors.transparent);
        expect(style.statusBarIconBrightness, statusIcons);
        expect(style.statusBarBrightness, isNot(statusIcons));
        expect(style.systemNavigationBarColor, Colors.transparent);
        expect(style.systemNavigationBarIconBrightness, icons);
      }

      await show(Scaffold(appBar: AppBar(title: const Text('Settings'))));
      check(icons);
      await show(
        const NouveauTheaterWorkbench(
          stage: SizedBox.expand(),
          consoleSidebar: SizedBox.expand(),
        ),
      );
      check(Brightness.light);
      tester.view.physicalSize = const Size(960, 540);
      await tester.pumpAndSettle();
      check(icons);
    });
  }
}
