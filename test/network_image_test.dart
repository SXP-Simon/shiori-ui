import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

const _wide = 'https://example.invalid/wide';
const _tall = 'https://example.invalid/tall';
const _small = 'https://example.invalid/small';
const _gif = 'https://example.invalid/animation';
const _bad = 'https://example.invalid/missing';
const _loading = ValueKey('loading');
const _error = ValueKey('error');

void main() {
  late Map<String, Uint8List> fixtures;
  setUpAll(() async {
    fixtures = {
      _wide: await _png(1200, 600),
      _tall: await _png(600, 1200),
      _small: await _png(32, 16),
      _gif: _twoFrameGif(),
    };
  });

  void imageTest(
    String name,
    Future<void> Function(WidgetTester, _Client) run,
  ) {
    testWidgets(name, (tester) async {
      final client = _Client({...fixtures});
      debugNetworkImageHttpClientProvider = () => client;
      try {
        await run(tester, client);
      } finally {
        debugNetworkImageHttpClientProvider = null;
        imageCache.clear();
        imageCache.clearLiveImages();
      }
    });
  }

  imageTest(
    'only a waiting poster shows flourishes, even on the first decoded frame',
    (tester, client) async {
      final pending = Completer<void>();
      client.hold = pending.future;
      Widget page(String url, {bool loading = false, String backup = ''}) =>
          MaterialApp(
            theme: buildNouveauTheme(
              BotanicalPalette.coralRose,
              Brightness.dark,
            ),
            home: Scaffold(
              body: NouveauDetailHeroHeader(
                title: 'Known title',
                posterUrl: url,
                backdropUrl: backup,
                loading: loading,
              ),
            ),
          );
      final arch = find.byType(NouveauArchFrame);
      final decoration = find.descendant(
        of: arch,
        matching: find.byType(NouveauArchLoading),
      );
      bool visible() => tester
          .widgetList<RawImage>(
            find.descendant(of: arch, matching: find.byType(RawImage)),
          )
          .any((image) => image.image != null);
      await tester.pumpWidget(page('', loading: true));
      expect(decoration, findsOneWidget);
      await tester.pumpWidget(page(_tall));
      expect(decoration, findsOneWidget);
      expect(visible(), isFalse);
      expect(
        find.descendant(
          of: decoration,
          matching: find.byType(NouveauStreamingShimmer),
        ),
        findsOneWidget,
      );
      final size = tester.getSize(arch);
      pending.complete();
      await _pumpUntil(tester, visible);
      expect(decoration, findsNothing);
      expect(tester.getSize(arch), size);
      await tester.pumpAndSettle();
      expect(decoration, findsNothing);
      await tester.pumpWidget(page(_bad, backup: _tall));
      await _pumpUntil(tester, visible);
      expect(decoration, findsNothing);
      await tester.pumpWidget(page(_bad));
      await _pumpUntil(
        tester,
        () => find.byType(NouveauStreamingShimmer).evaluate().isEmpty,
      );
      expect(visible(), isFalse);
      expect(decoration, findsNothing);
      await tester.pumpWidget(page(_tall, loading: true));
      expect(visible(), isTrue);
      expect(decoration, findsNothing);
    },
  );

  imageTest(
    'a pending or missing spotlight stays on paper until a real frame arrives',
    (tester, client) async {
      final pending = Completer<void>();
      client.hold = pending.future;
      var watched = 0;
      Widget page(String url) => MaterialApp(
        theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.light),
        home: Scaffold(
          body: SizedBox(
            width: 300,
            child: NouveauHeroSpotlightCarousel(
              slides: [NouveauHeroSlide(title: 'Known title', posterUrl: url)],
              onWatch: (_) => watched++,
              onDetail: (_) {},
            ),
          ),
        ),
      );
      Color titleColor() =>
          tester.widget<Text>(find.text('Known title')).style!.color!;
      await tester.pumpWidget(page(_wide));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(NouveauSprig), findsOneWidget);
      expect(find.byType(NouveauStreamingShimmer), findsOneWidget);
      expect(titleColor().computeLuminance(), lessThan(.25));
      await tester.tap(find.text('Watch now'));
      expect(watched, 1);
      final watch = find.text('Watch now');
      final focus = Focus.of(tester.element(watch));
      focus.requestFocus();
      await tester.pump();
      expect(focus.hasPrimaryFocus, isTrue);
      pending.complete();
      await _pumpUntil(tester, () => _pixels(tester) != null);
      expect(watch, findsOneWidget);
      expect(focus.hasPrimaryFocus, isTrue);
      await tester.pumpAndSettle();
      expect(focus.hasPrimaryFocus, isTrue);
      expect(titleColor().computeLuminance(), greaterThan(.70));
      expect(find.byType(NouveauSprig), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(watched, 2);
      await tester.pumpWidget(page(_bad));
      await _pumpUntil(
        tester,
        () => find.byType(NouveauStreamingShimmer).evaluate().isEmpty,
      );
      await tester.pumpAndSettle();
      expect(titleColor().computeLuminance(), lessThan(.25));
      expect(find.byType(NouveauSprig), findsOneWidget);
      expect(tester.binding.hasScheduledFrame, isFalse);
    },
  );

  imageTest(
    'watch stays focused when the first URL fails and a fallback decodes',
    (tester, client) async {
      final wait = Completer<void>();
      client.hold = wait.future;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.light),
          home: Scaffold(
            body: NouveauHeroSpotlightCarousel(
              slides: const [
                NouveauHeroSlide(
                  title: 'Autumn',
                  backdropUrl: _bad,
                  posterUrl: _wide,
                ),
              ],
              onWatch: (_) {},
              onDetail: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
      final watch = find.text('Watch now');
      final focus = Focus.of(tester.element(watch));
      focus.requestFocus();
      await tester.pump();
      expect(focus.hasPrimaryFocus, isTrue);
      wait.complete();
      await _pumpUntil(tester, () => _pixels(tester) != null);
      await tester.pumpAndSettle();
      expect(focus.hasPrimaryFocus, isTrue);
      expect(find.byType(NouveauSprig), findsNothing);
    },
  );

  testWidgets('page counters keep contrasting ink with missing artwork', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      for (final width in [300.0, 660.0]) {
        final theme = buildNouveauTheme(BotanicalPalette.celadon, brightness);
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: SizedBox(
                width: width,
                child: NouveauHeroSpotlightCarousel(
                  slides: List.generate(
                    11,
                    (i) => NouveauHeroSlide(title: 'Episode $i'),
                  ),
                  onWatch: (_) {},
                  onDetail: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final indicator = tester.widget<Text>(find.text('1 / 11'));
        expect(indicator.style!.color, theme.colorScheme.onSurface);
        expect(tester.takeException(), isNull);
      }
    }
  });

  imageTest(
    'detail chrome follows decoded art, including failures and theme switches',
    (tester, client) async {
      var taps = 0;
      final pending = Completer<void>();
      client.hold = pending.future;
      final trailing = GlobalKey();
      Widget detail(String url, {Brightness theme = Brightness.light}) =>
          MaterialApp(
            theme: buildNouveauTheme(BotanicalPalette.celadon, theme),
            home: Scaffold(
              body: SingleChildScrollView(
                child: NouveauDetailHeroHeader(
                  title: 'Detail',
                  backdropUrl: url,
                  loading: url.isEmpty,
                  onBack: () => taps++,
                  topTrailingWidget: IconButton(
                    key: trailing,
                    onPressed: () => taps++,
                    icon: const Icon(Icons.fullscreen_rounded),
                  ),
                ),
              ),
            ),
          );
      final back = find.byIcon(Icons.arrow_back_rounded);
      Color ink() => tester.widget<Icon>(back).color!;
      Brightness? icons() => tester
          .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
            find.descendant(
              of: find.byType(NouveauDetailHeroHeader),
              matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
            ),
          )
          .value
          .statusBarIconBrightness;
      await tester.pumpWidget(detail(''));
      expect(icons(), Brightness.dark);
      expect(ink().computeLuminance(), lessThan(.25));
      await tester.pumpWidget(detail(_wide));
      await tester.pump(const Duration(milliseconds: 300));
      expect(ink().computeLuminance(), lessThan(.25));
      expect(find.byType(NouveauSprig), findsOneWidget);
      final sprig = tester.getRect(find.byType(NouveauSprig));
      expect(sprig.top, 0);
      expect(sprig.right, lessThan(tester.getRect(find.byKey(trailing)).left));
      expect(sprig.right, greaterThan(600));
      await tester.tap(back);
      pending.complete();
      await _pumpUntil(tester, () => _pixels(tester) != null);
      expect(find.byKey(trailing), findsOneWidget);
      await tester.tap(find.byKey(trailing));
      await tester.pumpAndSettle();
      expect(icons(), Brightness.light);
      expect(ink(), Colors.white);
      expect(find.byType(NouveauSprig), findsNothing);
      await tester.pumpWidget(detail(_bad));
      await _pumpUntil(
        tester,
        () => find.byType(NouveauStreamingShimmer).evaluate().isEmpty,
      );
      await tester.pumpAndSettle();
      expect(icons(), Brightness.dark);
      expect(ink().computeLuminance(), lessThan(.25));
      await tester.pumpWidget(detail('', theme: Brightness.dark));
      await tester.pump(const Duration(milliseconds: 400));
      expect(icons(), Brightness.light);
      expect(ink().computeLuminance(), greaterThan(.55));
      expect(taps, 2);
      expect(tester.takeException(), isNull);
    },
  );

  imageTest(
    'continue watching keeps progress legible before and after a photo',
    (tester, client) async {
      final pending = Completer<void>();
      client.hold = pending.future;
      var resumed = 0;
      var dismissed = 0;
      Widget page(String url) => MaterialApp(
        theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.light),
        home: Scaffold(
          body: Center(
            child: ResumeBackdropCard(
              title: 'History',
              backdropUrl: url,
              progressRatio: .25,
              statusLabel: 'EP 1 · 03:48',
              onTap: () => resumed++,
              onDismiss: () => dismissed++,
            ),
          ),
        ),
      );
      final status = find.text('EP 1 · 03:48');
      Color ink() => tester.widget<Text>(status).style!.color!;
      await tester.pumpWidget(page(''));
      expect(ink().computeLuminance(), lessThan(.25));
      expect(find.byType(NouveauSprig), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        .25,
      );
      await tester.tap(status);
      await tester.pumpWidget(page(_wide));
      expect(ink().computeLuminance(), lessThan(.25));
      expect(find.byType(NouveauStreamingShimmer), findsOneWidget);
      pending.complete();
      await _pumpUntil(tester, () => _pixels(tester) != null);
      await tester.pumpAndSettle();
      expect(ink(), Colors.white);
      expect(find.byType(NouveauSprig), findsNothing);
      await tester.pumpWidget(page(_bad));
      await _pumpUntil(
        tester,
        () => find.byType(NouveauStreamingShimmer).evaluate().isEmpty,
      );
      await tester.pumpAndSettle();
      expect(ink().computeLuminance(), lessThan(.25));
      await tester.tap(find.byIcon(Icons.close_rounded));
      expect(resumed, 1);
      expect(dismissed, 1);
    },
  );

  imageTest('failure artwork is never mistaken for an in-flight image', (
    tester,
    client,
  ) async {
    final pending = Completer<void>();
    client.hold = pending.future;
    await tester.pumpWidget(
      _box(url: _bad, fallback: _wide, stream: true, disableAnimations: false),
    );
    await tester.pump(const Duration(milliseconds: 320));
    expect(find.byType(NouveauStreamingShimmer), findsOneWidget);
    expect(
      tester.getSize(find.byType(NouveauStreamingShimmer)),
      const Size(72, 96),
    );
    expect(find.byKey(_error), findsNothing);
    pending.complete();
    await _pumpUntil(tester, () => _pixels(tester) != null);
    expect(find.byType(NouveauStreamingShimmer), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(NouveauStreamingShimmer), findsNothing);
    expect(find.byKey(_error), findsNothing);
    expect(client.requests.map((r) => r.url), [_bad, _wide]);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      _box(url: _wide, stream: true, disableAnimations: false),
    );
    expect(_pixels(tester), isNotNull);
    expect(find.byType(NouveauStreamingShimmer), findsNothing);
    expect(client.requests, hasLength(2));
    await tester.pumpWidget(_box(url: '', stream: true));
    expect(find.byKey(_error), findsOneWidget);
    expect(find.byType(NouveauStreamingShimmer), findsNothing);
    await tester.pumpWidget(
      _box(url: _bad, stream: true, disableAnimations: false),
    );
    await _pumpUntil(tester, () => find.byKey(_error).evaluate().isNotEmpty);
    await tester.pumpAndSettle();
    expect(find.byType(NouveauStreamingShimmer), findsNothing);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  imageTest('revealing a cached background tab does not restart loading', (
    tester,
    client,
  ) async {
    Widget tab(bool active) => TickerMode(
      enabled: active,
      child: _box(stream: true, disableAnimations: false),
    );
    await tester.pumpWidget(tab(false));
    await _pumpUntil(tester, () => _pixels(tester) != null);
    expect(find.byType(NouveauStreamingShimmer), findsNothing);
    await tester.pumpWidget(tab(true));
    expect(find.byType(NouveauStreamingShimmer), findsNothing);
    expect(client.requests, hasLength(1));
  });

  imageTest(
    'cover fills both axes and contain preserves the source aspect ratio',
    (tester, client) async {
      // 72 x 96 logical at 2x needs 144 x 192 physical pixels plus hover room.
      for (final (url, fit, width, height) in [
        (_wide, BoxFit.cover, 448, 224),
        (_wide, BoxFit.contain, 160, 80),
        (_tall, BoxFit.cover, 160, 320),
        (_tall, BoxFit.contain, 112, 224),
        (_small, BoxFit.cover, 32, 16),
        (_small, BoxFit.contain, 32, 16),
      ]) {
        await tester.pumpWidget(_box(url: url, fit: fit));
        await _pumpUntil(tester, () => _pixels(tester) == (width, height));
        expect(tester.getSize(find.byType(RawImage)), const Size(72, 96));
        expect(tester.widget<RawImage>(find.byType(RawImage)).fit, fit);
      }
    },
  );

  imageTest(
    'scoped thumbnails resolve both URLs and respond to loader changes',
    (tester, client) async {
      final child = _box(url: _small, fallback: _wide);
      await tester.pumpWidget(
        NouveauNetworkImageScope(
          resolve: (image) => NetworkImage(
            image.url == _small ? _bad : _tall,
            headers: image.headers,
          ),
          child: child,
        ),
      );
      await _pumpUntil(tester, () => _pixels(tester) == (160, 320));
      expect(client.requests.map((r) => r.url), [_bad, _tall]);
      for (final request in client.requests) {
        expect(request.headers.values, {'X-Fixture': 'poster'});
      }

      await tester.pumpWidget(
        NouveauNetworkImageScope(resolve: (image) => image, child: child),
      );
      await _pumpUntil(tester, () => _pixels(tester) == (32, 16));
      expect(client.requests.last.url, _small);
    },
  );

  imageTest(
    'Hero and full-size artwork share the resolved provider cache key',
    (tester, client) async {
      for (final child in [
        _box(url: _wide, hero: true),
        _box(url: '', fallback: _small, decode: false),
      ]) {
        await tester.pumpWidget(
          NouveauNetworkImageScope(
            resolve: (image) => NetworkImage(_tall, headers: image.headers),
            child: child,
          ),
        );
        await _pumpUntil(tester, () => _pixels(tester) == (600, 1200));
      }
      expect(client.requests.map((r) => r.url), [_tall]);
    },
  );

  imageTest(
    'default, loose constraints, other fits and Hero keep native resolution',
    (tester, client) async {
      for (final widget in [
        _box(decode: false),
        _box(size: null),
        _box(fit: BoxFit.fill),
        _box(fit: BoxFit.none),
        _box(hero: true),
      ]) {
        await tester.pumpWidget(widget);
        expect(
          tester.widget<Image>(find.byType(Image)).image,
          isA<NetworkImage>(),
        );
        await _pumpUntil(tester, () => _pixels(tester) == (1200, 600));
      }
      expect(client.requests, hasLength(1));
    },
  );

  imageTest(
    'nearby sizes share a key and a burst of resizes requests one new size',
    (tester, client) async {
      await tester.pumpWidget(_box());
      await _pumpUntil(tester, () => _pixels(tester) == (448, 224));
      await tester.pumpWidget(_box(size: const Size(73, 97)));
      await tester.pump(const Duration(milliseconds: 250));
      expect(client.requests, hasLength(1));
      for (final height in [125.0, 150.0, 180.0]) {
        await tester.pumpWidget(_box(size: Size(105, height)));
        await tester.pump(const Duration(milliseconds: 90));
        expect(client.requests, hasLength(1));
        expect(_pixels(tester), (448, 224));
      }
      await tester.pump(const Duration(milliseconds: 100));
      expect(client.requests, hasLength(2));
      expect(find.byKey(_loading), findsNothing);
      await _pumpUntil(tester, () => _pixels(tester) == (768, 384));

      // A different URL must cancel a pending resize and drop stale pixels.
      await tester.pumpWidget(_box());
      await tester.pumpWidget(_box(url: _tall));
      expect(find.byKey(_loading), findsOneWidget);
      expect(find.byType(RawImage), findsNothing);
      await _pumpUntil(tester, () => _pixels(tester) == (160, 320));
      await tester.pump(const Duration(milliseconds: 250));
      expect(client.requests.map((r) => r.url), [_wide, _wide, _tall]);
    },
  );

  imageTest('fallback uses the same headers and size, failed keys can retry', (
    tester,
    client,
  ) async {
    await tester.pumpWidget(_box(url: _bad, fallback: _wide));
    await _pumpUntil(tester, () => _pixels(tester) == (448, 224));
    expect(client.requests.map((r) => r.url), [_bad, _wide]);
    for (final request in client.requests) {
      expect(request.headers.values, {'X-Fixture': 'poster'});
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_box(url: _bad, fallback: _bad));
    await _pumpUntil(tester, () => find.byKey(_error).evaluate().isNotEmpty);
    expect(client.requests, hasLength(3));
    await tester.pumpWidget(const SizedBox.shrink());
    client.responses[_bad] = client.responses[_tall]!;
    await tester.pumpWidget(_box(url: _bad));
    await _pumpUntil(tester, () => _pixels(tester) == (160, 320));
    expect(client.requests, hasLength(4));
  });

  imageTest('an animated GIF continues to advance frames', (
    tester,
    client,
  ) async {
    await tester.pumpWidget(
      _box(
        url: _gif,
        size: const Size(20, 12),
        ratio: 1,
        disableAnimations: false,
      ),
    );
    await _pumpUntil(tester, () => _pixels(tester) != null);
    final first = tester.widget<RawImage>(find.byType(RawImage)).image!;
    await _pumpUntil(tester, () {
      final current = tester.widget<RawImage>(find.byType(RawImage)).image;
      return current != null && !identical(current, first);
    });
    expect(client.requests, hasLength(1));
  });
}

Widget _box({
  String url = _wide,
  String fallback = '',
  BoxFit fit = BoxFit.cover,
  Size? size = const Size(72, 96),
  double ratio = 2,
  bool decode = true,
  bool hero = false,
  bool stream = false,
  bool disableAnimations = true,
}) {
  final content = SizedBox.fromSize(
    size: size,
    child: NouveauNetworkImage(
      url: url,
      fallbackUrl: fallback,
      headers: const {'X-Fixture': 'poster'},
      decodeToDisplaySize: decode,
      fit: fit,
      loadingPlaceholder: stream ? null : const SizedBox(key: _loading),
      placeholder: const SizedBox(key: _error),
    ),
  );
  return MediaQuery(
    data: MediaQueryData(
      devicePixelRatio: ratio,
      disableAnimations: disableAnimations,
    ),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: hero ? Hero(tag: 'art', child: content) : content,
      ),
    ),
  );
}

(int, int)? _pixels(WidgetTester tester) {
  final image = tester
      .widgetList<RawImage>(find.byType(RawImage))
      .firstOrNull
      ?.image;
  return image == null ? null : (image.width, image.height);
}

Future<void> _pumpUntil(WidgetTester tester, bool Function() ready) async {
  // The engine's real codec completes outside the widget test's fake clock.
  for (var i = 0; i < 150 && !ready(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(ready(), isTrue, reason: 'Last decoded dimensions ${_pixels(tester)}');
}

Future<Uint8List> _png(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(Colors.red, ui.BlendMode.src);
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

// Two 128 x 64 frames, red then green. Each group of four GIF pixels uses
// three bytes of alternating clear and palette codes at three bits per code.
Uint8List _twoFrameGif() => Uint8List.fromList([
  ...'GIF89a'.codeUnits,
  128,
  0,
  64,
  0,
  128,
  0,
  0,
  255,
  0,
  0,
  0,
  255,
  0,
  for (final pixel in [4, 12]) ...[
    0x21,
    0xf9,
    4,
    0,
    10,
    0,
    0,
    0,
    0x2c,
    0,
    0,
    0,
    0,
    128,
    0,
    64,
    0,
    0,
    2,
    for (var row = 0; row < 64; row++) ...[
      96,
      for (var x = 0; x < 128; x += 4) ...[
        pixel | (pixel << 6),
        (pixel >> 2) | (pixel << 4),
        pixel << 2,
      ],
    ],
    1,
    5,
    0,
  ],
  0x3b,
]);

class _Client extends Fake implements HttpClient {
  _Client(this.responses);

  final Map<String, Uint8List> responses;
  final requests = <_Request>[];
  Future<void>? hold;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    if (hold != null) await hold;
    final request = _Request(url.toString(), responses[url.toString()]);
    requests.add(request);
    return request;
  }
}

class _Headers extends Fake implements HttpHeaders {
  final values = <String, Object>{};

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {
    values[name] = value;
  }
}

class _Request extends Fake implements HttpClientRequest {
  _Request(this.url, this.bytes);

  final String url;
  final Uint8List? bytes;
  @override
  final _Headers headers = _Headers();

  @override
  Future<HttpClientResponse> close() async {
    if (bytes == null) throw const HttpException('missing fixture');
    return _Response(bytes!);
  }
}

class _Response extends Fake implements HttpClientResponse {
  _Response(this.bytes);

  final Uint8List bytes;
  @override
  int get statusCode => HttpStatus.ok;
  @override
  int get contentLength => bytes.length;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(bytes).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );
}
