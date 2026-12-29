import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _host(Widget child, {double width = 260, double scale = 1}) =>
    MaterialApp(
      theme: buildNouveauTheme(BotanicalPalette.coralRose, Brightness.light),
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: SizedBox(width: width, child: child),
        ),
      ),
    );

void main() {
  for (final underlined in [true, false]) {
    testWidgets(
      'tab selection reveals the active item without scrolling the page (underline: $underlined)',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        final options = {for (var i = 0; i < 8; i++) i: 'Season $i'};
        var selected = 7;
        Widget tabs() => _host(
          ListView(
            controller: controller,
            children: [
              const SizedBox(height: 100),
              underlined
                  ? NouveauTabs<int>.underlined(
                      selected: selected,
                      options: options,
                      onSelect: (v) => selected = v,
                    )
                  : NouveauTabs<int>.segmented(
                      selected: selected,
                      options: options,
                      onSelect: (v) => selected = v,
                    ),
              const SizedBox(height: 1300),
            ],
          ),
        );
        await tester.pumpWidget(tabs());
        await tester.pumpAndSettle();
        expect(find.text('Season 7').hitTestable(), findsOneWidget);
        expect(find.text('Season 0').hitTestable(), findsNothing);
        expect(find.byType(ShaderMask), findsOneWidget);
        controller.jumpTo(30);
        selected = 0;
        await tester.pumpWidget(tabs());
        await tester.pumpAndSettle();
        expect(controller.offset, 30);
        expect(find.text('Season 0').hitTestable(), findsOneWidget);
        expect(
          tester
              .getSemantics(find.text('Season 0'))
              .getSemanticsData()
              .flagsCollection
              .isSelected,
          Tristate.isTrue,
        );
        await tester.tap(find.text('Season 1'));
        expect(selected, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'resizing an overflowing strip removes the fade and preserves child state',
    (tester) async {
      Widget strip(double width) => _host(
        const NouveauScrollStrip(
          children: [
            SizedBox(width: 160, child: TextField()),
            SizedBox(width: 240),
          ],
        ),
        width: width,
      );
      await tester.pumpWidget(strip(200));
      await tester.pumpAndSettle();
      expect(find.byType(ShaderMask), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'latest');
      await tester.pumpWidget(strip(560));
      await tester.pumpAndSettle();
      expect(find.byType(ShaderMask), findsNothing);
      expect(find.text('latest'), findsOneWidget);
      await tester.pumpWidget(strip(230));
      await tester.pumpAndSettle();
      expect(find.byType(ShaderMask), findsOneWidget);
      expect(find.text('latest'), findsOneWidget);
    },
  );

  testWidgets(
    'short captions preserve the full accessible name, long ones wrap into buttons',
    (tester) async {
      var selected = 0;
      Widget control({bool shorten = true}) => _host(
        PrismSegmentedPill<int>(
          selected: selected,
          options: [
            for (final (i, name) in [
              'Following',
              'History',
              'Downloads',
            ].indexed)
              PillOption(
                value: i,
                label: name,
                shortLabel: shorten ? 'S$i' : null,
                icon: Icons.play_arrow,
              ),
          ],
          onChanged: (v) => selected = v,
          compact: true,
          adaptToWidth: true,
        ),
        scale: 2,
      );
      await tester.pumpWidget(control());
      expect(find.byIcon(Icons.play_arrow), findsNothing);
      expect(tester.getSemantics(find.text('S1')).label, 'History');
      await tester.tap(find.text('S1'));
      expect(selected, 1);
      await tester.pumpWidget(control(shorten: false));
      await tester.pumpAndSettle();
      expect(find.byType(NouveauSelectablePill), findsNWidgets(3));
      final text = tester.renderObject<RenderParagraph>(find.text('Downloads'));
      expect(text.didExceedMaxLines, isFalse);
      await tester.tap(find.text('Downloads'));
      expect(selected, 2);
    },
  );

  testWidgets('compact notices keep the action and expand when space returns', (
    tester,
  ) async {
    var calls = 0;
    final banner = NouveauNoticeBanner(
      title: 'Sync',
      message: 'Connect to update your list on other devices.',
      compactMessage: 'Connect now',
      actionLabel: 'Sign in',
      trailingIcon: Icons.chevron_right,
      onTap: () => calls++,
    );
    await tester.pumpWidget(_host(banner, scale: 2));
    expect(find.text('Sync'), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    await tester.tap(find.text('Connect now'));
    expect(calls, 1);
    await tester.pumpWidget(_host(banner, width: 640));
    expect(find.text('Sync'), findsOneWidget);
    expect(find.text('Connect now'), findsNothing);
    await tester.tap(find.text('Sign in'));
    expect(calls, 2);
  });

  testWidgets('text-only notices wrap and expose a single retry target', (
    tester,
  ) async {
    var calls = 0;
    const message = 'Showing saved results. Try again later.';
    await tester.pumpWidget(
      _host(
        NouveauNoticeBanner(
          showLeading: false,
          message: message,
          actionTooltip: 'Retry',
          onTap: () => calls++,
        ),
        scale: 2,
      ),
    );
    expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
    expect(tester.getTopLeft(find.text(message)).dx, 12);
    expect(
      tester
          .renderObject<RenderParagraph>(find.text(message))
          .didExceedMaxLines,
      isFalse,
    );
    final retry = find.byTooltip('Retry');
    final node = tester.getSemantics(find.text(message));
    expect(tester.getSemantics(retry).id, node.id);
    expect(node.flagsCollection.isButton, isTrue);
    await tester.tap(retry);
    expect(calls, 1);
    await tester.tap(find.text(message));
    expect(calls, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('select pill has no enabled action with an empty option list', (
    tester,
  ) async {
    int? value;
    Widget select(Map<int, String> options) => _host(
      NouveauSelectPill<int>(
        selected: 1,
        options: options,
        onSelect: (i) => value = i,
      ),
      width: 125,
    );
    await tester.pumpWidget(select({}));
    expect(
      tester
          .widget<PopupMenuButton<int>>(find.byType(PopupMenuButton<int>))
          .enabled,
      false,
    );
    await tester.pumpWidget(select({1: 'Subtitles', 2: 'Dubbed'}));
    await tester.tap(find.byType(NouveauSelectPill<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dubbed'));
    await tester.pumpAndSettle();
    expect(value, 2);
  });
}
