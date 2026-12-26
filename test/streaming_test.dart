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
        NouveauPosterLayout.spotlightHeight(width),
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
