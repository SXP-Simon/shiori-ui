import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  testWidgets(
    'one visible sweep paints many slots without relayout or rebuild',
    (tester) async {
      var builds = 0;
      var layouts = 0;
      Widget surface({
        bool motion = true,
        bool enabled = true,
        bool hidden = false,
      }) => Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(disableAnimations: !motion),
          child: TickerMode(
            enabled: enabled,
            child: Offstage(
              offstage: hidden,
              child: Builder(
                builder: (_) {
                  builds++;
                  return LayoutBuilder(
                    builder: (_, box) {
                      layouts++;
                      return Wrap(
                        children: List.filled(
                          96,
                          const NouveauStreamingShimmer(
                            width: 64,
                            height: 45,
                            radius: 10,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(surface());
      expect(find.byType(NouveauStreamingShimmer), findsNWidgets(96));
      for (var i = 0; i < 15; i++) {
        expect(tester.binding.transientCallbackCount, 1);
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(builds, 1);
      expect(layouts, 1);
      for (final inactive in [
        surface(enabled: false),
        surface(motion: false),
        surface(hidden: true),
      ]) {
        await tester.pumpWidget(inactive);
        await tester.pumpAndSettle();
        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.binding.hasScheduledFrame, isFalse);
        await tester.pumpWidget(surface());
        expect(tester.binding.transientCallbackCount, 1);
      }
      await tester.pumpWidget(const SizedBox());
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  testWidgets('spotlight loading art follows every light and dark palette', (
    tester,
  ) async {
    final key = GlobalKey();
    for (final palette in BotanicalPalette.values) {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildNouveauTheme(palette, brightness),
            themeAnimationDuration: Duration.zero,
            home: Center(
              child: SizedBox(
                width: 268,
                height: 282,
                child: RepaintBoundary(
                  key: key,
                  child: const NouveauSpotlightSkeleton(),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        final render =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final average = await tester.runAsync(() async {
          final frame = await render.toImage();
          final data = (await frame.toByteData())!.buffer.asUint8List();
          frame.dispose();
          var total = 0;
          for (var i = 0; i < data.length; i += 4) {
            total += data[i] + data[i + 1] + data[i + 2];
          }
          return total * 4 / (3 * data.length);
        });
        expect(
          average,
          brightness == Brightness.light ? greaterThan(195) : lessThan(115),
          reason: '$palette $brightness',
        );
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'a loose $brightness loading frame has a moving, visible highlight',
      (tester) async {
        final boundary = GlobalKey();
        Widget page({required bool motion}) => MaterialApp(
          theme: buildNouveauTheme(BotanicalPalette.celadon, brightness),
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: !motion),
            child: Center(
              child: SizedBox(
                width: 220,
                height: 80,
                child: Align(
                  child: RepaintBoundary(
                    key: boundary,
                    child: const NouveauStreamingShimmer(),
                  ),
                ),
              ),
            ),
          ),
        );
        Future<Uint8List> pixels() async {
          final box =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          return (await tester.runAsync(() async {
            final image = await box.toImage();
            final data = await image.toByteData();
            image.dispose();
            return data!.buffer.asUint8List();
          }))!;
        }

        await tester.pumpWidget(page(motion: true));
        expect(
          tester.getSize(find.byType(NouveauStreamingShimmer)),
          const Size(220, 80),
        );
        final initial = await pixels();
        var changed = 0;
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 170));
          final now = await pixels();
          final count = [
            for (var px = 0; px < now.length; px += 4)
              if ((now[px + 1] - initial[px + 1]).abs() >= 12) px,
          ].length;
          if (count > changed) changed = count;
        }
        expect(changed, greaterThan(220 * 80 * .2));
        await tester.pumpWidget(page(motion: false));
        await tester.pumpAndSettle();
        final still = await pixels();
        await tester.pump(const Duration(seconds: 1));
        expect(await pixels(), orderedEquals(still));
        expect(tester.binding.hasScheduledFrame, isFalse);
      },
    );
  }

  testWidgets(
    'large type on a narrow hero keeps both actions above the pager',
    (tester) async {
      const width = 268.0;
      const scale = TextScaler.linear(2.0);
      final height = NouveauPosterLayout.spotlightHeight(
        width,
        textScaler: scale,
      );
      Widget page(Widget content) => MaterialApp(
        theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.light),
        home: MediaQuery(
          data: const MediaQueryData(
            textScaler: scale,
            disableAnimations: true,
          ),
          child: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: width, child: content),
            ),
          ),
        ),
      );
      await tester.pumpWidget(page(const NouveauHomeSkeleton.spotlight()));
      await tester.pumpAndSettle();
      final loadingSize = tester.getSize(find.byType(NouveauSpotlightSkeleton));
      final opened = <int>[];
      await tester.pumpWidget(
        page(
          NouveauHeroSpotlightCarousel(
            height: height,
            slides: List.generate(
              11,
              (i) => const NouveauHeroSlide(
                title: 'A tale of sunshine and rain',
                subtitle: '海からの風',
                badgeText: 'Featured · SUB 8 / DUB 4',
                compactBadgeText: 'SUB 8 / DUB 4',
              ),
            ),
            onWatch: (i) => opened.add(i),
            onDetail: (i) => opened.add(i + 1),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(NouveauHeroSpotlightCarousel)),
        loadingSize,
      );
      expect(find.byType(NouveauSprig), findsNothing);
      final count = find.text('SUB 8 / DUB 4');
      expect(
        tester.widget<Text>(count).semanticsLabel,
        'Featured · SUB 8 / DUB 4',
      );
      expect(tester.getTopRight(count).dx, lessThanOrEqualTo(width - 20));
      final watch = find.byIcon(Icons.play_arrow_rounded);
      final details = find.byIcon(Icons.info_outline_rounded);
      expect(
        tester.getCenter(details).dy - tester.getCenter(watch).dy,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester.getBottomLeft(details).dy,
        lessThan(tester.getTopLeft(find.text('1 / 11')).dy),
      );
      await tester.tap(watch);
      await tester.tap(details);
      expect(opened, [0, 1]);
      expect(tester.takeException(), isNull);
    },
  );

  for (final width in [280.0, 390.0, 650.0, 960.0, 1330.0]) {
    testWidgets('poster, spotlight and episode geometry at $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 1400);
      addTearDown(tester.view.reset);
      const scale = TextScaler.linear(1.65);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(BotanicalPalette.iris, Brightness.dark),
          home: MediaQuery(
            data: const MediaQueryData(
              disableAnimations: true,
              textScaler: scale,
            ),
            child: Scaffold(
              body: ListView(
                children: [
                  const NouveauHomeSkeleton.spotlight(),
                  const NouveauEpisodeGridSkeleton(),
                  Builder(
                    builder: (context) {
                      final layout = NouveauPosterLayout.of(context, width);
                      return GridView(
                        padding: EdgeInsets.symmetric(
                          horizontal: layout.padding,
                        ),
                        shrinkWrap: true,
                        primary: false,
                        gridDelegate: layout.grid,
                        children: [
                          const NouveauPosterSkeleton(),
                          NouveauPosterCard(
                            title: '栞 · Shiori',
                            posterUrl: '',
                            onTap: () {},
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(NouveauSpotlightSkeleton)).height,
        NouveauPosterLayout.spotlightHeight(width, textScaler: scale),
      );
      final loading = find.descendant(
        of: find.byType(NouveauPosterSkeleton),
        matching: find.byType(AspectRatio),
      );
      final poster = find.descendant(
        of: find.byType(NouveauPosterCard),
        matching: find.byType(AspectRatio),
      );
      expect(tester.getSize(loading), tester.getSize(poster));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  }
}
