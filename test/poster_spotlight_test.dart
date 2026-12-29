import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _app(
  Widget child, {
  double width = 740,
  double scale = 1,
  bool reducedMotion = false,
  bool highContrast = false,
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.azure, brightness),
  themeAnimationDuration: Duration.zero,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(scale),
      disableAnimations: reducedMotion,
      highContrast: highContrast,
    ),
    child: Directionality(textDirection: direction, child: child!),
  ),
  home: Scaffold(
    body: Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: width,
        child: SingleChildScrollView(child: child),
      ),
    ),
  ),
);

NouveauPosterSlide _item(int id) => NouveauPosterSlide(
  id: id,
  title: 'Story $id',
  subtitle: 'A second title',
  metadata: const ['TV', '2026', '12 eps'],
  rating: '8.3',
  onOpen: () {},
);

void main() {
  testWidgets('loading and loaded posters use the same bounds', (t) async {
    final banner = find.byType(NouveauPosterSpotlight);
    for (final (width, scale) in [(390.0, 1.0), (620.0, 1.8), (210.0, 2.5)]) {
      Future<void> show(List<NouveauPosterSlide> slides) => t.pumpWidget(
        _app(
          NouveauPosterSpotlight(slides: slides, label: 'Featured'),
          width: width,
          scale: scale,
          reducedMotion: true,
        ),
      );
      await show([]);
      final size = t.getSize(banner);
      expect(find.byType(NouveauSkeletonLine), findsWidgets);
      expect(find.byType(PageView), findsNothing);
      await show([_item(1)]);
      expect(t.getSize(banner), size);
      expect(find.byType(NouveauSprig), findsOneWidget);
      expect(find.byType(NouveauSkeletonLine), findsNothing);
      expect(
        find.text('A second title'),
        width >= 620 ? findsOneWidget : findsNothing,
      );
      expect(find.byIcon(Icons.bookmark_add_outlined), findsNothing);
      expect(find.byTooltip('Next pick'), findsNothing);
      expect(t.takeException(), isNull);
    }
    await t.pumpWidget(
      _app(
        const NouveauPosterSpotlight(
          label: 'Featured',
          slides: [],
          empty: Text('Come back later'),
        ),
      ),
    );
    expect(find.text('Come back later'), findsOneWidget);
    expect(find.byType(NouveauStreamingShimmer), findsNothing);
  });

  testWidgets(
    'paging wraps, preserves visible identity, then resets on removal',
    (t) async {
      final pages = <int>[];
      Future<void> show(List<int> ids) async {
        await t.pumpWidget(
          _app(
            NouveauPosterSpotlight(
              label: 'Featured',
              slides: ids.map(_item).toList(),
              onPageChanged: pages.add,
              nextLabel: 'Later',
              previousLabel: 'Earlier',
            ),
          ),
        );
        if (ids.isNotEmpty) await t.pumpAndSettle();
      }

      await show([1, 2, 3, 4]);
      await t.tap(find.byTooltip('Earlier'));
      await t.pumpAndSettle();
      expect(find.text('Story 4'), findsOneWidget);
      await show([2, 4, 1]);
      expect(find.text('Story 4'), findsOneWidget);
      expect(pages, [3]);
      await t.tap(find.byTooltip('Later'));
      await t.pumpAndSettle();
      expect(find.text('Story 1'), findsOneWidget);
      expect(pages, [3, 2]);
      await show([2, 4]);
      expect(find.text('Story 2'), findsOneWidget);
      expect(pages, [3, 2]);
      await show([]);
      await show([5, 1]);
      expect(find.text('Story 5'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('the cover, primary action and host bookmark remain separate', (
    t,
  ) async {
    var opened = 0, bookmarked = false;
    Future<void> show() => t.pumpWidget(
      _app(
        NouveauPosterSpotlight(
          label: 'Today',
          icon: Icons.event_available,
          detailLabel: 'Read',
          slides: [
            NouveauPosterSlide(
              id: 'book',
              title: 'A new chapter',
              bookmarked: bookmarked,
              bookmarkLabel: bookmarked ? 'Remove from shelf' : 'Save to shelf',
              placeholder: const ColoredBox(color: Colors.black),
              onOpen: () => opened++,
              onBookmark: () => bookmarked = !bookmarked,
            ),
          ],
        ),
      ),
    );
    await show();
    await t.tap(find.byTooltip('Save to shelf'));
    expect(bookmarked, isTrue);
    expect(opened, 0);
    await show();
    expect(find.byTooltip('Remove from shelf'), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
    await t.tap(find.text('Read'));
    await t.tap(find.text('A new chapter'));
    expect(opened, 2);
    expect(bookmarked, isTrue);
  });

  testWidgets(
    'reduced motion jumps immediately and keyboard direction mirrors',
    (t) async {
      for (final direction in TextDirection.values) {
        final pages = <int>[];
        await t.pumpWidget(
          _app(
            NouveauPosterSpotlight(
              key: ValueKey(direction),
              label: 'Featured',
              slides: [_item(1), _item(2), _item(3)],
              onPageChanged: pages.add,
            ),
            direction: direction,
            reducedMotion: true,
          ),
        );
        await t.pump();
        Focus.of(
          t.element(find.byIcon(Icons.chevron_right_rounded)),
        ).requestFocus();
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.pump();
        final next = direction == TextDirection.ltr ? 1 : 2;
        expect(pages, [next]);
        expect(find.text('Story ${next + 1}'), findsOneWidget);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await t.pump();
        expect(pages, [next, 0]);
        expect(find.text('Story 1'), findsOneWidget);
        expect(t.takeException(), isNull);
      }
    },
  );

  testWidgets('a compact long feed keeps actions clear of its counter', (
    t,
  ) async {
    for (final width in [150.0, 195.0, 280.0, 390.0]) {
      final opened = <int>[];
      final bookmarks = <int>[];
      await t.pumpWidget(
        _app(
          NouveauPosterSpotlight(
            key: ValueKey(width),
            label: 'Featured',
            slides: [
              for (var i = 0; i < 30; i++)
                NouveauPosterSlide(
                  id: i,
                  title: 'An exceptionally long heading for story $i',
                  rating: '93.5%',
                  metadata: const [
                    'Essay',
                    '2026',
                    'Part 1',
                    'Collected works',
                  ],
                  onOpen: () => opened.add(i),
                  onBookmark: () => bookmarks.add(i),
                ),
            ],
          ),
          width: width,
          scale: 2.5,
          highContrast: true,
          brightness: Brightness.dark,
        ),
      );
      await t.pumpAndSettle();
      expect(find.byTooltip('Next pick'), findsNothing);
      expect(
        find.bySemanticsLabel(
          RegExp('Essay · 2026 · Part 1 · Collected works'),
        ),
        findsOneWidget,
      );
      final counter = find.text('1 / 30');
      final bookmark = find.byTooltip('Add bookmark');
      expect(t.getRect(bookmark).overlaps(t.getRect(counter)), isFalse);
      expect(t.getRect(counter).height, greaterThanOrEqualTo(14));
      await t.tap(bookmark);
      await t.tap(find.byTooltip('View details'));
      expect(opened, [0]);
      expect(bookmarks, [0]);
      await t.tap(counter);
      await t.pumpAndSettle();
      expect(find.text('2 / 30'), findsOneWidget);
      await t.drag(find.byType(PageView), Offset(-width * .8, 0));
      await t.pumpAndSettle();
      expect(find.text('3 / 30'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('compact dots are selectable and track swipes', (t) async {
    final pages = <int>[];
    await t.pumpWidget(
      _app(
        NouveauPosterSpotlight(
          label: 'Featured',
          slides: [_item(1), _item(2), _item(3)],
          onPageChanged: pages.add,
        ),
        width: 390,
      ),
    );
    await t.tap(find.bySemanticsLabel('3 / 3'));
    await t.pumpAndSettle();
    expect(pages, [2]);
    expect(find.text('Story 3'), findsOneWidget);
    await t.drag(find.byType(PageView), const Offset(350, 0));
    await t.pumpAndSettle();
    expect(pages, [2, 1]);
    expect(find.text('Story 2'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('the high contrast wash protects the complete text column', (
    t,
  ) async {
    for (final brightness in Brightness.values) {
      await t.pumpWidget(
        _app(
          NouveauPosterSpotlight(
            label: 'A long collection label',
            slides: [_item(1)],
          ),
          width: 320,
          scale: 1.8,
          highContrast: true,
          brightness: brightness,
        ),
      );
      final banner = t.getRect(find.byType(NouveauPosterSpotlight));
      final wash = t
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .map((decoration) => decoration.gradient)
          .whereType<LinearGradient>()
          .single;
      expect(wash.colors.first.a, greaterThan(.9));
      expect(wash.colors.last.a, 0);
      for (final label in ['A long collection label', 'Story 1', '8.3']) {
        final end = t.getRect(find.text(label)).right - banner.left;
        expect(end, lessThanOrEqualTo(banner.width * wash.stops![2] + .01));
      }
    }
  });

  testWidgets(
    'replacing a slide mid-press does not trigger the new slide actions',
    (t) async {
      final events = <String>[];
      NouveauPosterSlide slide(int id) => NouveauPosterSlide(
        id: id,
        title: 'Story $id',
        bookmarked: true,
        bookmarkLabel: 'Remove bookmark',
        onOpen: () => events.add('open:$id'),
        onBookmark: () => events.add('bookmark:$id'),
      );

      Future<void> show(int id) => t.pumpWidget(
        _app(NouveauPosterSpotlight(label: 'Featured', slides: [slide(id)])),
      );

      await show(1);
      final bookmarkCenter = t.getCenter(find.byTooltip('Remove bookmark'));
      final bookmarkPress = await t.startGesture(bookmarkCenter);
      await t.pump();
      await show(2);
      await t.pump();
      await bookmarkPress.up();
      await t.pump();
      expect(events, isEmpty);

      final titleCenter = t.getCenter(find.text('Story 2'));
      final titlePress = await t.startGesture(titleCenter);
      await t.pump();
      await show(3);
      await t.pump();
      await titlePress.up();
      await t.pump();
      expect(events, isEmpty);

      await t.tap(find.byTooltip('Remove bookmark'));
      await t.tap(find.text('Story 3'));
      expect(events, ['bookmark:3', 'open:3']);
    },
  );
}
