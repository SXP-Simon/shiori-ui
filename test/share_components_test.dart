import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

const _content = NouveauShareContent(
  title: '海边的日记',
  subtitle: 'A seaside journal',
  metadata: '2026 · Essay · ★ 9.1',
  coverMetadata: '2026 · Essay',
  coverBadge: '★ 9.1',
  credits: '文 / 安禾',
  summary: 'The tide began to turn just after the last ferry left.',
  linkLabel: 'https://example.org/read/126',
);

Widget _app(
  Widget child, {
  double scale = 1,
  BotanicalPalette palette = BotanicalPalette.celadon,
  Brightness brightness = Brightness.light,
}) => MaterialApp(
  theme: buildNouveauTheme(palette, brightness),
  themeAnimationDuration: Duration.zero,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('a fitted artwork fades to paper without a dark bottom seam', (
    t,
  ) async {
    final preview = GlobalKey();
    const width = 358.0; // A 390 dp screen, inset by 16 dp on each side.
    await t.pumpWidget(
      _app(
        RepaintBoundary(
          key: preview,
          child: const SizedBox(
            width: width,
            child: NouveauShareCard(
              content: NouveauShareContent(title: 'A'),
              cover: SizedBox(),
              backdrop: ColoredBox(color: Colors.black),
            ),
          ),
        ),
      ),
    );
    final boundary = t.renderObject<RenderRepaintBoundary>(find.byKey(preview));
    await t.runAsync(() async {
      const ratio = 3.0;
      final image = await boundary.toImage(pixelRatio: ratio);
      try {
        final rgba = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        // Read in the empty margin outside the illustration, near its fade.
        int red(int y) =>
            rgba.getUint8((y * image.width + image.width - 30) * 4);
        final edge = (166 * width / 360 * ratio).floor();
        final paper = red(edge + 4);
        for (var y = edge - 2; y <= edge + 2; y++) {
          expect(red(y), closeTo(paper, 2), reason: 'artwork edge at row $y');
        }
      } finally {
        image.dispose();
      }
    });
  });

  testWidgets('text preview reflows and the final unpaired command expands', (
    t,
  ) async {
    var taps = 0;
    Future<void> show(double width, double scale) => t.pumpWidget(
      _app(
        SizedBox(
          width: width,
          child: SingleChildScrollView(
            child: NouveauSharePanel(
              preview: const NouveauSharePreview(
                content: _content,
                thumbnail: Icon(Icons.photo_outlined),
              ),
              actions: [
                NouveauShareAction(
                  label: 'Copy',
                  icon: Icons.copy_rounded,
                  onPressed: () => taps++,
                ),
                const NouveauShareAction(
                  label: 'Export',
                  icon: Icons.ios_share_rounded,
                  onPressed: null,
                  primary: true,
                ),
                NouveauShareAction(
                  label: 'More destinations',
                  icon: Icons.more_horiz_rounded,
                  onPressed: () {},
                ),
              ],
              hint: 'The link opens a public page.',
              children: const [Text('Custom destination')],
            ),
          ),
        ),
        scale: scale,
      ),
    );

    final copy = find.widgetWithText(TextButton, 'Copy');
    final export = find.widgetWithText(TextButton, 'Export');
    final more = find.widgetWithText(TextButton, 'More destinations');
    await show(360, 1);
    expect(find.byIcon(Icons.photo_outlined), findsOneWidget);
    expect(find.text(_content.metadata), findsOneWidget);
    expect(find.text(_content.coverBadge), findsNothing);
    expect(t.getTopLeft(copy).dy, t.getTopLeft(export).dy);
    expect(t.getSize(copy).width, 175);
    expect(t.getSize(copy).height, greaterThanOrEqualTo(48));
    expect(t.getSize(more).width, 360);
    expect(t.widget<TextButton>(export).onPressed, isNull);
    await t.tap(copy);
    expect(taps, 1);
    expect(
      t.getTopLeft(find.text('Custom destination')).dy,
      lessThan(t.getTopLeft(find.text('The link opens a public page.')).dy),
    );

    for (final (width, scale) in [(236.0, 1.0), (360.0, 2.0)]) {
      await show(width, scale);
      expect(find.byIcon(Icons.photo_outlined), findsNothing);
      expect(find.text(_content.linkLabel), findsOneWidget);
      expect(find.text(_content.summary), findsOneWidget);
      expect(t.getSize(copy).width, width);
      expect(t.getTopLeft(copy).dy, lessThan(t.getTopLeft(export).dy));
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('a destination-only panel omits the grid and optional hint', (
    t,
  ) async {
    await t.pumpWidget(
      _app(const NouveauSharePanel(hint: '', children: [Text('Destination')])),
    );
    expect(find.text('Destination'), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
    expect(find.byType(NouveauSharePreview), findsNothing);
    expect(find.byIcon(Icons.content_paste_go_rounded), findsNothing);
  });

  testWidgets('illustrated and text cards share a stable capture surface', (
    t,
  ) async {
    final capture = GlobalKey();
    Future<void> show({bool illustrated = false, double scale = 1}) =>
        t.pumpWidget(
          _app(
            SizedBox(
              width: 196,
              child: NouveauShareCard(
                content: _content,
                captureKey: capture,
                cover: illustrated ? const Icon(Icons.book_outlined) : null,
                backdrop: const Icon(Icons.landscape_outlined),
                code: const Icon(Icons.qr_code),
              ),
            ),
            scale: scale,
          ),
        );
    await show();
    final boundary = find.byKey(capture);
    final original = t.getSize(boundary);
    expect(original.width, 360);
    expect(t.getSize(find.byType(NouveauShareCard)).width, 196);
    expect(find.text(_content.metadata), findsOneWidget);
    expect(find.text(_content.coverBadge), findsNothing);
    expect(find.byIcon(Icons.landscape_outlined), findsNothing);
    expect(find.byType(ShioriWordmark), findsOneWidget);
    expect(find.text('栞'), findsOneWidget);
    expect(find.byIcon(Icons.qr_code), findsOneWidget);
    expect(find.text(_content.linkLabel), findsOneWidget);
    await show(scale: 2.5);
    expect(t.getSize(boundary), original);
    await show(illustrated: true, scale: 2.5);
    expect(find.text(_content.coverMetadata!), findsOneWidget);
    expect(find.text(_content.coverBadge), findsOneWidget);
    expect(find.text(_content.metadata), findsNothing);
    expect(find.byIcon(Icons.landscape_outlined), findsOneWidget);
    expect(find.byIcon(Icons.book_outlined), findsOneWidget);
    for (final text in [
      _content.title,
      _content.subtitle,
      _content.credits,
      _content.summary,
      _content.linkLabel,
    ]) {
      expect(
        find.descendant(of: boundary, matching: find.text(text)),
        findsOneWidget,
      );
    }
    expect(t.takeException(), isNull);
  });

  testWidgets('the signature can be replaced or the entire footer omitted', (
    t,
  ) async {
    const content = NouveauShareContent(title: 'Public note');
    await t.pumpWidget(
      _app(const NouveauShareCard(content: content, brand: Text('Author'))),
    );
    expect(find.byType(ShioriWordmark), findsNothing);
    expect(find.text('Author'), findsOneWidget);
    await t.pumpWidget(
      _app(const NouveauShareCard(content: content, brand: null)),
    );
    expect(find.byType(Divider), findsNothing);
    expect(find.text('Public note'), findsOneWidget);
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('card text has readable contrast against opaque paper', (
    t,
  ) async {
    final capture = GlobalKey();
    for (final palette in BotanicalPalette.values) {
      for (final brightness in Brightness.values) {
        await t.pumpWidget(
          _app(
            NouveauShareCard(content: _content, captureKey: capture),
            palette: palette,
            brightness: brightness,
          ),
        );
        final paper = t
            .widget<ColoredBox>(
              find
                  .descendant(
                    of: find.byKey(capture),
                    matching: find.byType(ColoredBox),
                  )
                  .first,
            )
            .color;
        expect(paper.a, 1);
        final background = paper.computeLuminance();
        for (final label in [
          _content.title,
          _content.subtitle,
          _content.metadata,
          _content.summary,
          _content.credits,
          _content.linkLabel,
        ]) {
          final ink = t.widget<Text>(find.text(label)).style!.color!;
          final foreground = Color.alphaBlend(ink, paper).computeLuminance();
          expect(
            (math.max(background, foreground) + .05) /
                (math.min(background, foreground) + .05),
            greaterThanOrEqualTo(4.5),
            reason: '$label on $palette $brightness',
          );
        }
      }
    }
  });

  testWidgets('a new matrix reader repaints every module at the same size', (
    t,
  ) async {
    final visited = <(int, int)>{};
    Future<void> show(int pattern) => t.pumpWidget(
      _app(
        NouveauShareCard(
          content: _content,
          codeSize: 84,
          code: NouveauMatrixCode(
            moduleCount: 21,
            isDark: (row, column) {
              visited.add((row, column));
              return (row + column) % 2 == pattern;
            },
          ),
        ),
      ),
    );
    for (var pattern = 0; pattern < 2; pattern++) {
      visited.clear();
      await show(pattern);
      expect(visited, {
        for (var row = 0; row < 21; row++)
          for (var column = 0; column < 21; column++) (row, column),
      });
      expect(t.getSize(find.byType(NouveauMatrixCode)), const Size.square(84));
    }
  });

  testWidgets('a short dialog keeps actions reachable outside the canvas', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(290, 220);
    addTearDown(t.view.reset);
    var sends = 0, dismissals = 0;
    final capture = GlobalKey();
    Future<void> show(bool busy) => t.pumpWidget(
      _app(
        NouveauShareDialog(
          dismissLabel: 'Back',
          onDismiss: () => dismissals++,
          actionLabel: 'Save image',
          actionIcon: Icons.download_rounded,
          onAction: () => sends++,
          busy: busy,
          child: NouveauShareCard(content: _content, captureKey: capture),
        ),
        scale: 2.2,
        brightness: Brightness.dark,
      ),
    );
    await show(false);
    expect(find.byIcon(Icons.download_rounded), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(capture),
        matching: find.text('Save image'),
      ),
      findsNothing,
    );
    final artwork = t.element(find.text(_content.title));
    final label = t.element(find.text('Save image'));
    expect(MediaQuery.textScalerOf(artwork).scale(10), 10);
    expect(MediaQuery.textScalerOf(label).scale(10), 22);
    await t.ensureVisible(find.text('Save image'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save image'));
    expect(sends, 1);
    await show(true);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await t.tap(find.text('Save image'));
    expect(sends, 1);
    await t.ensureVisible(find.text('Back'));
    await t.pump();
    await t.tap(find.text('Back'));
    expect(dismissals, 1);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'NouveauShareDialog switches child brightness preview and locks while busy',
    (t) async {
      final capture = GlobalKey();
      var selected = Brightness.dark;
      var busy = false;
      late StateSetter outerSet;
      await t.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) {
              outerSet = setState;
              return NouveauShareDialog(
                dismissLabel: 'Back',
                onDismiss: () {},
                actionLabel: 'Share',
                onAction: () {},
                busy: busy,
                brightness: selected,
                onBrightnessChanged: (value) {
                  setState(() => selected = value);
                },
                lightLabel: 'Light',
                darkLabel: 'Dark',
                child: NouveauShareCard(content: _content, captureKey: capture),
              );
            },
          ),
          brightness: Brightness.dark,
        ),
      );
      await t.pumpAndSettle();
      expect(
        Theme.of(t.element(find.byKey(capture))).brightness,
        Brightness.dark,
      );
      await t.tap(find.text('Light'));
      await t.pumpAndSettle();
      expect(selected, Brightness.light);
      expect(
        Theme.of(t.element(find.byKey(capture))).brightness,
        Brightness.light,
      );
      outerSet(() => busy = true);
      await t.pump();
      await t.tap(find.text('Dark'));
      await t.pump();
      expect(selected, Brightness.light);
      expect(t.takeException(), isNull);
    },
  );
}
