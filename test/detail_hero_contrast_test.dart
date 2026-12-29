import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

const _photo = NetworkImage('https://example.invalid/white');

void _setup(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  const padding = FakeViewPadding(top: 32, bottom: 24);
  tester.view.padding = padding;
  tester.view.viewPadding = padding;
  addTearDown(tester.view.reset);

  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(Colors.white, BlendMode.src);
  final picture = recorder.endRecording();
  final frame = ImageInfo(image: picture.toImageSync(1, 1));
  picture.dispose();
  imageCache.putIfAbsent(
    _photo,
    () => OneFrameImageStreamCompleter(SynchronousFuture(frame)),
  );
  addTearDown(() => imageCache.evict(_photo));
}

Widget _page(Widget child, [Brightness brightness = Brightness.light]) =>
    MaterialApp(
      theme: buildNouveauTheme(BotanicalPalette.coralRose, brightness),
      home: AnnotatedRegion<SystemUiOverlayStyle>(
        value: nouveauSystemBars(brightness),
        child: Scaffold(body: child),
      ),
    );

Offset _sample(WidgetTester tester, {bool bottom = false}) {
  final size = tester.view.physicalSize;
  final padding = tester.view.padding;
  final y = bottom ? size.height - 1 - padding.bottom / 2 : padding.top / 2;
  return Offset(size.width / 2, y);
}

SystemUiOverlayStyle _bars(WidgetTester tester, {bool bottom = false}) => tester
    .binding
    .renderViews
    .single
    .debugLayer!
    .find<SystemUiOverlayStyle>(_sample(tester, bottom: bottom))!;

Future<double?> _statusLuminance(WidgetTester tester) => tester.runAsync(
  () async {
    final layer = tester.binding.renderViews.single.debugLayer! as OffsetLayer;
    final pixel = await layer.toImage(_sample(tester) & const Size(1, 1));
    final bytes = (await pixel.toByteData())!;
    pixel.dispose();
    return Color.fromARGB(
      255,
      bytes.getUint8(0),
      bytes.getUint8(1),
      bytes.getUint8(2),
    ).computeLuminance();
  },
);

void main() {
  testWidgets('status icons and shade track the visible part of the photo', (
    tester,
  ) async {
    _setup(tester);
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _page(
        ListView(
          controller: controller,
          padding: EdgeInsets.zero,
          children: [
            const SizedBox(height: 72),
            NouveauDetailHeroHeader(
              title: 'Poster',
              backdropHeight: 220,
              backdropUrl: _photo.url,
            ),
            const SizedBox(height: 1200),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_bars(tester).statusBarIconBrightness, Brightness.dark);
    for (final (offset, ink) in [
      (72.0, Brightness.light),
      (172.0, Brightness.light),
      (224.0, Brightness.dark),
      (450.0, Brightness.dark),
      (72.0, Brightness.light),
    ]) {
      controller.jumpTo(offset);
      await tester.pump();
      final bars = _bars(tester);
      expect(bars.statusBarIconBrightness, ink, reason: 'offset $offset');
      expect(bars.statusBarBrightness, isNot(ink));
      expect(
        await _statusLuminance(tester),
        ink == Brightness.light ? lessThan(.19) : greaterThan(.45),
        reason: 'offset $offset',
      );
      expect(
        _bars(tester, bottom: true).systemNavigationBarIconBrightness,
        Brightness.dark,
      );
    }
  });

  testWidgets('photo controls have local contrast and remain tappable', (
    tester,
  ) async {
    _setup(tester);
    var taps = 0;
    for (final brightness in Brightness.values) {
      for (final photo in [false, true]) {
        final saved = brightness == Brightness.dark;
        await tester.pumpWidget(
          _page(
            NouveauDetailHeroHeader(
              title: 'Poster',
              backdropUrl: photo ? _photo.url : '',
              onBack: () => taps++,
              isBookmarked: saved,
              onToggleBookmark: () => taps++,
              topTrailingWidget: saved
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.fullscreen_rounded),
                      onPressed: () => taps++,
                    ),
            ),
            brightness,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          _bars(tester).statusBarIconBrightness,
          saved || photo ? Brightness.light : Brightness.dark,
        );
        for (final icon in [
          Icons.arrow_back_rounded,
          saved ? Icons.bookmark_rounded : Icons.fullscreen_rounded,
        ]) {
          final target = find.byIcon(icon);
          final button = find.ancestor(
            of: target,
            matching: find.byType(IconButton),
          );
          final style =
              tester.widget<IconButton>(button).style ??
              IconButtonTheme.of(tester.element(button)).style;
          final fill = style?.backgroundColor?.resolve({});
          if (photo) {
            final ink =
                tester.widget<Icon>(target).color ??
                style!.foregroundColor!.resolve({})!;
            final paper = Color.alphaBlend(fill!, Colors.white);
            final contrast =
                (ink.computeLuminance() + .05) /
                (paper.computeLuminance() + .05);
            expect(contrast, greaterThanOrEqualTo(3));
          } else {
            expect(fill, isNull);
          }
          await tester.tap(target);
        }
      }
    }
    expect(taps, 8);
  });

  testWidgets('blank non-loading title omits empty heading semantics', (
    tester,
  ) async {
    _setup(tester);
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        _page(const NouveauDetailHeroHeader(title: '   ')),
      );
      await tester.pumpAndSettle();
      final emptyHeader = find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.header == true,
      );
      expect(emptyHeader, findsNothing);

      await tester.pumpWidget(
        _page(const NouveauDetailHeroHeader(title: 'Sora')),
      );
      await tester.pumpAndSettle();
      expect(emptyHeader, findsOneWidget);
      expect(find.text('Sora'), findsOneWidget);
    } finally {
      handle.dispose();
    }
  });
}
