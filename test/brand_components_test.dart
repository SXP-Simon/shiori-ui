import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _app(
  Widget body, {
  Brightness brightness = Brightness.light,
  bool reduced = false,
}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.iris, brightness),
  themeAnimationDuration: Duration.zero,
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: reduced,
        textScaler: const TextScaler.linear(2.5),
      ),
      child: body,
    ),
  ),
);

Future<ImageProvider> _mark(WidgetTester t) async {
  final source = MemoryImage(Uint8List(0));
  final frame = await t.runAsync(() => createTestImage(width: 32, height: 32));
  imageCache.putIfAbsent(
    source,
    () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: frame!))),
  );
  addTearDown(() => imageCache.evict(source));
  return source;
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'the $brightness launch bookmark needs no image or text layout',
      (t) async {
        const launch = ShioriLaunchScreen(semanticLabel: 'Opening library');
        await t.pumpWidget(_app(launch, brightness: brightness));
        final mark = find.byType(ShioriBookmark);
        final label = find.bySemanticsLabel('Opening library');
        expect(label, findsOneWidget);
        expect(
          find.descendant(of: mark, matching: find.byType(Text)),
          findsNothing,
        );
        expect(
          find.descendant(of: mark, matching: find.byType(Image)),
          findsNothing,
        );
        expect(t.getSize(mark), const Size(68, 80));
        expect(t.getCenter(mark), t.getCenter(find.byType(ShioriLaunchScreen)));
        final progress = t.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        final palette = NouveauPalette.of(BotanicalPalette.iris, brightness);
        expect(progress.color, palette.scheme.primary);
        final rect = t.getRect(mark);
        await t.pumpWidget(_app(launch, brightness: brightness, reduced: true));
        await t.pumpAndSettle();
        expect(t.getRect(mark), rect);
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(t.binding.hasScheduledFrame, isFalse);

        await t.pumpWidget(
          _app(const Center(child: ShioriWordmark()), brightness: brightness),
        );
        expect(t.getSize(mark), const Size(34, 40));
        expect(
          t.widget<Text>(find.text('栞')).style!.fontFamily,
          kNouveauCjkFont,
        );
        expect(find.bySemanticsLabel('Shiori 栞'), findsOneWidget);
      },
    );
  }

  testWidgets('a recovery screen replaces the active launch animation', (
    t,
  ) async {
    var retries = 0;
    await t.pumpWidget(_app(const ShioriLaunchScreen()));
    await t.pumpWidget(
      _app(
        ShioriLaunchScreen(
          failure: Center(
            child: TextButton(
              onPressed: () => retries++,
              child: const Text('Retry'),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(ShioriBookmark), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await t.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets('the AniList mark paints both inks and scales inside its frame', (
    t,
  ) async {
    await t.pumpWidget(_app(const Center(child: NouveauAniListBadge())));
    final mark = find.byType(NouveauAniListIcon);
    final scheme = Theme.of(t.element(mark)).colorScheme;
    expect(t.getSize(find.byType(NouveauAniListBadge)), const Size.square(38));
    expect(t.getSize(mark).width, closeTo(38 * .54, .001));
    expect(
      mark,
      paints
        ..path(color: scheme.primary)
        ..path(color: scheme.secondary),
    );
    expect(
      find.descendant(of: mark, matching: find.byType(Icon)),
      findsNothing,
    );
  });

  testWidgets(
    'host artwork keeps its optical padding and optional muted marker',
    (t) async {
      final image = await _mark(t);
      await t.pumpWidget(
        _app(
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                NouveauBrandIcon.bangumiBadge(
                  image: image,
                  semanticLabel: 'Bangumi',
                ),
                NouveauBrandIcon.kazumiBadge(
                  image: image,
                  cdn: true,
                  muted: true,
                ),
                NouveauBrandIcon.animekoBadge(image: image),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final marks = find.byType(NouveauBrandIcon);
      expect(marks, findsNWidgets(3));
      final images = t.widgetList<Image>(
        find.descendant(of: marks, matching: find.byType(Image)),
      );
      expect(images.map((i) => i.image), everyElement(image));
      expect(images.map((i) => i.width), [38 * .88, 38 * .92, 38 * .9]);
      expect(find.bySemanticsLabel('Bangumi'), findsOneWidget);
      expect(find.byType(ColorFiltered), findsOneWidget);
      final bolt = t.widget<Icon>(find.byIcon(Icons.bolt_rounded));
      expect(bolt.size, 11);
      expect(bolt.color, Theme.of(t.element(marks.at(1))).colorScheme.outline);
    },
  );

  testWidgets('paired marks use one slot, preserving overlap at small sizes', (
    t,
  ) async {
    final first = await _mark(t);
    final second = await _mark(t);
    await t.pumpWidget(
      _app(
        Center(
          child: NouveauBrandPair(first: first, second: second, size: 20),
        ),
      ),
    );
    await t.pumpAndSettle();
    final badge = t.getRect(find.byType(NouveauBrandPair));
    final marks = find.byType(NouveauBrandIcon);
    expect(badge.size, const Size.square(20));
    expect(t.getRect(marks.first).topLeft, badge.topLeft);
    expect(t.getRect(marks.last).bottomRight, badge.bottomRight);
    expect(t.getRect(marks.first).overlaps(t.getRect(marks.last)), isTrue);
    expect(t.widget<NouveauBrandIcon>(marks.first).image, first);
    expect(t.widget<NouveauBrandIcon>(marks.last).image, second);
  });
}
