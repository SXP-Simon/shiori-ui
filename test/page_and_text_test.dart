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
  test('semantic text roles keep the active font, size and palette', () {
    for (final brightness in Brightness.values) {
      final text = buildNouveauTheme(
        BotanicalPalette.coralRose,
        brightness,
      ).textTheme.apply(fontFamily: 'Reader');
      for (final (role, source) in [
        (text.sectionHeading, text.titleMedium),
        (text.groupHeading, text.titleSmall),
        (text.itemTitle, text.titleSmall),
        (text.inlineAction, text.labelLarge),
        (text.metadataLabel, text.labelSmall),
        (text.metadataValue, text.bodyMedium),
        (text.helpParagraph, text.bodySmall),
      ]) {
        expect(role, isNotNull);
        expect(role!.fontFamily, 'Reader');
        expect(role.color, source!.color);
        expect(role.fontSize, source.fontSize);
      }
      expect(
        text.groupHeading!.fontWeight!.index,
        greaterThan(text.itemTitle!.fontWeight!.index),
      );
    }
  });

  testWidgets('one keyboard selection spans paragraphs and skips controls', (
    t,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    String? selection;
    await t.pumpWidget(
      _host(
        NouveauSelectionArea(
          focusNode: focus,
          onSelectionChanged: (plainText) => selection = plainText,
          child: const Column(
            children: [
              Text('First paragraph'),
              NouveauSelectionArea(enabled: false, child: Text('Action')),
              Text('第二段'),
            ],
          ),
        ),
        scale: 2,
        brightness: Brightness.dark,
      ),
    );
    expect(find.byType(SelectionArea), findsOneWidget);
    focus.requestFocus();
    await t.pump();
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyA);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await t.pump();
    expect(selection, contains('First paragraph'));
    expect(selection, contains('第二段'));
    expect(selection, isNot(contains('Action')));
    await t.tap(find.text('第二段'));
    await t.pump();
    expect(selection, isNull);
    await t.pumpWidget(const SizedBox());
    expect(focus.hasFocus, isFalse);
    expect(focus.parent, isNull);
    await t.pumpWidget(
      _host(Focus(focusNode: focus, child: const Text('Next'))),
    );
    focus.requestFocus();
    await t.pump();
    expect(focus.hasPrimaryFocus, isTrue);
  });

  testWidgets('selection can be disabled without swallowing link actions', (
    t,
  ) async {
    var taps = 0;
    await t.pumpWidget(
      _host(
        NouveauSelectionArea(
          enabled: false,
          child: NouveauButton(
            label: const Text('Open source'),
            onPressed: () => taps++,
          ),
        ),
      ),
    );
    expect(find.byType(SelectionArea), findsNothing);
    await t.tap(find.text('Open source'));
    await t.pumpAndSettle();
    expect(taps, 1);
  });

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
