import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _host(
  Widget child, {
  double scale = 1,
  Brightness brightness = Brightness.light,
}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.coralRose, brightness),
  themeAnimationDuration: Duration.zero,
  builder: (context, content) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: content!,
  ),
  home: child,
);

void main() {
  testWidgets(
    'settings center only the reading column and respond to resizing',
    (t) async {
      const content = ValueKey('content');
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1200, 700);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        _host(
          const NouveauPage.settings(
            appBar: NouveauAppBar(title: Text('Settings')),
            body: SizedBox.expand(key: content),
            bottomNavigationBar: SizedBox(height: 60),
          ),
        ),
      );
      expect(t.getSize(find.byType(AppBar)).width, 1200);
      expect(
        t.getSize(find.byKey(content)),
        const Size(760, 700 - kToolbarHeight - 60),
      );
      expect(t.getCenter(find.byKey(content)).dx, 600);
      t.view.physicalSize = const Size(280, 540);
      await t.pumpAndSettle();
      expect(t.getSize(find.byKey(content)).width, 280);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('a cinema page keeps light indicators on a light route', (
    t,
  ) async {
    for (final brightness in Brightness.values) {
      await t.pumpWidget(
        _host(
          const NouveauPage.cinema(body: SizedBox.expand()),
          brightness: brightness,
        ),
      );
      final overlay = find.descendant(
        of: find.byType(NouveauPage),
        matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      );
      expect(
        t.widget<AnnotatedRegion<SystemUiOverlayStyle>>(overlay.first).value,
        nouveauSystemBars(Brightness.dark),
      );
      expect(
        t.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        NouveauColors.cinemaBackground,
      );
    }
  });

  testWidgets(
    'local validation is announced and long text remains selectable',
    (t) async {
      const error = 'Could not save. Check the form and try again.';
      const path = '/storage/账户/episode-12.mp4';
      await t.pumpWidget(
        _host(
          const NouveauPage(
            maxContentWidth: 280,
            body: SingleChildScrollView(
              child: Column(
                children: [
                  NouveauFormMessage.error(error),
                  NouveauFormMessage.error('   '),
                  NouveauSelectableText(path, role: NouveauTextRole.path),
                  NouveauTextField(monospace: true),
                ],
              ),
            ),
          ),
          scale: 2,
        ),
      );
      expect(find.byType(Text), findsOneWidget);
      expect(
        t.getSemantics(find.text(error)).flagsCollection.isLiveRegion,
        isTrue,
      );
      final pathWidget = t.widget<SelectableText>(find.byType(SelectableText));
      expect(pathWidget.textDirection, ui.TextDirection.ltr);
      expect(pathWidget.data, path);
      final field = t.widget<TextField>(find.byType(TextField));
      expect(field.style?.fontFamily, 'monospace');
      expect(field.style?.fontFamilyFallback, kNouveauCjkFallback);
      expect(t.takeException(), isNull);
    },
  );

  test('hosts may override the built-in platform transition policy', () {
    final base = buildNouveauTheme(BotanicalPalette.celadon, Brightness.light);
    expect(
      base.pageTransitionsTheme.builders[TargetPlatform.android],
      isA<PredictiveBackPageTransitionsBuilder>(),
    );
    const transitions = PageTransitionsTheme(builders: {});
    final custom = buildNouveauTheme(
      BotanicalPalette.celadon,
      Brightness.dark,
      pageTransitions: transitions,
    );
    expect(custom.pageTransitionsTheme, same(transitions));
  });
}
