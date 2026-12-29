import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

const _first = NetworkImage('https://example.invalid/first');
const _second = NetworkImage('https://example.invalid/second');
const _mirror = NetworkImage('https://example.invalid/mirror');

Widget _app(
  Widget body, {
  NetworkImage Function(NetworkImage)? resolve,
  bool reduced = false,
}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.iris, Brightness.light),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
    child: NouveauNetworkImageScope(
      resolve: resolve ?? (image) => image,
      child: child!,
    ),
  ),
  home: Scaffold(body: body),
);

Future<void> _doubleTap(WidgetTester tester, Offset point) async {
  await tester.tapAt(point);
  await tester.pump(const Duration(milliseconds: 80));
  await tester.tapAt(point);
  await tester.pumpAndSettle();
}

void main() {
  // Widget tests deliberately fail HTTP requests. This exercises the same
  // retry and navigation affordances available while a host is offline.
  testWidgets(
    'preview and gallery honor the resolver and bounded decode sizes',
    (t) async {
      t.view.devicePixelRatio = 2;
      t.view.physicalSize = const Size(800, 1200);
      addTearDown(t.view.reset);
      final resolved = <NetworkImage>[];
      await t.pumpWidget(
        _app(
          Builder(
            builder: (context) => NouveauInlineImage(
              image: _first,
              widthFactor: .5,
              semanticLabel: 'Post image',
              onTap: () => showNouveauImageGallery(
                context,
                images: const [_first],
                caption: 'Portrait',
              ),
            ),
          ),
          resolve: (image) {
            resolved.add(image);
            return _mirror;
          },
        ),
      );
      await t.pumpAndSettle();
      final image = find.byType(Image);
      final preview = t.widget<Image>(image).image as ResizeImage;
      expect(preview.imageProvider, _mirror);
      expect(preview.width, 400);
      expect(preview.height, 272);
      expect(preview.policy, ResizeImagePolicy.fit);
      expect(t.getSize(image), const Size(200, 136));
      expect(find.bySemanticsLabel(RegExp('Post image')), findsOneWidget);
      final firstKey = t.widget<Image>(image).key;
      await t.tap(find.text('Retry'));
      await t.pumpAndSettle();
      expect(t.widget<Image>(image).key, isNot(firstKey));
      expect(find.byType(NouveauImageGallery), findsNothing);
      await t.tapAt(t.getTopLeft(image) + const Offset(10, 10));
      await t.pumpAndSettle();
      final full = find.descendant(
        of: find.byType(InteractiveViewer),
        matching: image,
      );
      final provider = t.widget<Image>(full).image as ResizeImage;
      expect(provider.imageProvider, _mirror);
      expect(provider.width, 3072);
      expect(provider.height, 3072);
      expect(t.widget<Image>(full).fit, BoxFit.contain);
      expect(resolved, everyElement(_first));
      expect(find.text('Portrait'), findsOneWidget);
      expect(find.byTooltip('Copy image link'), findsNothing);
      expect(find.text('Open original'), findsNothing);
      await t.tap(find.byTooltip('Close'));
      await t.pumpAndSettle();
      expect(find.byType(NouveauImageGallery), findsNothing);
    },
  );

  testWidgets('a tiny image error and an emote keep narrow columns usable', (
    t,
  ) async {
    await t.pumpWidget(
      _app(
        Column(
          children: [
            NouveauInlineImage(
              image: _first,
              width: 32,
              height: 28,
              reserveSpace: false,
              onTap: () => fail('Retry should not open a gallery'),
            ),
            const NouveauInlineEmote(image: _second, fallback: '(wave)'),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('(wave)'), findsOneWidget);
    expect(t.getSize(find.byType(Image).first), const Size(32, 28));
    await t.tap(find.byTooltip('Reload image'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('a host guard can withdraw an entire gallery and its actions', (
    t,
  ) async {
    final allowed = ValueNotifier<bool>(true);
    addTearDown(allowed.dispose);
    final images = <ImageProvider>[_first];
    final seen = <NetworkImage>[];
    await t.pumpWidget(
      _app(
        const SizedBox(),
        resolve: (image) {
          seen.add(image);
          return image;
        },
      ),
    );
    final context = t.element(find.byType(Scaffold));
    unawaited(
      showNouveauImageGallery(
        context,
        images: images,
        initialIndex: 20,
        wrap: (gallery) => ValueListenableBuilder(
          valueListenable: allowed,
          builder: (context, show, child) =>
              show ? child! : const Center(child: Text('Closed')),
          child: gallery,
        ),
      ),
    );
    images.add(_second);
    await t.pumpAndSettle();
    expect(seen, isNotEmpty);
    expect(seen, everyElement(_first));
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.byTooltip('Next image'), findsNothing);
    expect(find.byTooltip('Copy image link'), findsNothing);
    expect(find.text('Open original'), findsNothing);
    allowed.value = false;
    await t.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(find.byTooltip('Close'), findsNothing);
    expect(
      Theme.of(t.element(find.text('Closed'))).brightness,
      Brightness.dark,
    );
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
  });

  testWidgets(
    'zoom anchors to the tap, pans without paging and resets on double tap',
    (t) async {
      final changes = <int>[];
      final key = await const ResizeImage(
        _first,
        width: 3072,
        height: 3072,
        policy: ResizeImagePolicy.fit,
      ).obtainKey(ImageConfiguration.empty);
      final frame = await t.runAsync(
        () => createTestImage(width: 80, height: 60),
      );
      imageCache.putIfAbsent(
        key,
        () => OneFrameImageStreamCompleter(
          Future.value(ImageInfo(image: frame!)),
        ),
      );
      addTearDown(() => imageCache.evict(key));
      await t.pumpWidget(
        _app(
          NouveauImageGallery(
            images: const [_first, _second],
            onPageChanged: changes.add,
          ),
        ),
      );
      await t.pumpAndSettle();
      final viewer = find.byType(InteractiveViewer);
      final transform = t
          .widget<InteractiveViewer>(viewer)
          .transformationController!;
      const point = Offset(190, 120);
      await _doubleTap(t, point);
      expect(transform.value.getMaxScaleOnAxis(), 2);
      expect(transform.toScene(point), point);
      await t.fling(viewer, const Offset(-550, 0), 1100);
      await t.pumpAndSettle();
      expect(transform.toScene(point).dx, greaterThan(point.dx));
      expect(changes, isEmpty);
      await _doubleTap(t, point);
      expect(transform.value, Matrix4.identity());
      await t.fling(viewer, const Offset(-550, 0), 1100);
      await t.pumpAndSettle();
      expect(changes, [1]);
      expect(find.text('2 / 2'), findsOneWidget);
    },
  );

  testWidgets(
    'copy, open and arrow actions follow the visible page with reduced motion',
    (t) async {
      final copied = <int>[];
      final opened = <int>[];
      final first = Completer<bool>();
      await t.pumpWidget(
        _app(
          NouveauImageGallery(
            images: const [_first, _second],
            initialIndex: 50,
            onCopyLink: (index) async {
              copied.add(index);
              return copied.length == 1 ? first.future : index == 0;
            },
            onOpenOriginal: (context, index) => opened.add(index),
          ),
          reduced: true,
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('2 / 2'), findsOneWidget);
      await t.tap(find.text('Open original'));
      expect(opened, [1]);
      await t.tap(find.byTooltip('Copy image link'));
      await t.tap(find.byTooltip('Copy image link'));
      expect(copied, [1]);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pump();
      expect(find.text('1 / 2'), findsOneWidget);
      first.complete(true);
      await t.pumpAndSettle();
      expect(find.byType(NouveauToast), findsNothing);
      await t.tap(find.byTooltip('Copy image link'));
      await t.pumpAndSettle();
      expect(copied, [1, 0]);
      expect(find.byTooltip('Image link copied'), findsOneWidget);
      expect(
        t.widget<NouveauToast>(find.byType(NouveauToast)).tone,
        NouveauToastTone.success,
      );
      await t.tap(find.byTooltip('Next image'));
      await t.pumpAndSettle();
      expect(find.text('2 / 2'), findsOneWidget);
      await t.tap(find.byTooltip('Copy image link'));
      await t.pumpAndSettle();
      expect(copied, [1, 0, 1]);
      expect(
        t.widget<NouveauToast>(find.byType(NouveauToast)).tone,
        NouveauToastTone.error,
      );
    },
  );
}
