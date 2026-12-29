import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _app(
  Widget child, {
  double width = 520,
  double scale = 1,
  Brightness brightness = Brightness.light,
  bool reducedMotion = false,
}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.iris, brightness),
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: reducedMotion,
        ),
        child: SingleChildScrollView(
          child: SizedBox(width: width, child: child),
        ),
      ),
    ),
  ),
);

void main() {
  test(
    'contrast chooses readable ink after compositing translucent colors',
    () {
      for (var n = 0; n < 256; n++) {
        final shade = Color.fromARGB(255, n, n, n);
        final ink = nouveauContrastingInk(shade);
        final surfaceLight = shade.computeLuminance() + .05;
        final inkLight = ink.computeLuminance() + .05;
        final ratio = surfaceLight / inkLight;
        expect(ratio >= 4.5 || ratio <= 1 / 4.5, isTrue);
      }
      expect(nouveauContrastingInk(Colors.transparent), Colors.black);
      expect(
        nouveauContrastingInk(Colors.transparent, backdrop: Colors.black),
        Colors.white,
      );
    },
  );

  testWidgets(
    'avatars use grapheme initials, custom placeholders and bounded decoding',
    (t) async {
      await t.pumpWidget(
        _app(
          const Column(
            children: [
              NouveauAvatar(name: '  👩🏽‍🎨 Artist'),
              NouveauAvatar(
                name: 'Guest',
                size: 50,
                height: 71,
                radius: 11,
                placeholder: Icon(Icons.lock),
              ),
              NouveauAvatar(
                url: 'https://example.invalid/avatar',
                name: 'Reader',
                semanticLabel: 'Account',
              ),
            ],
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('👩🏽‍🎨'), findsOneWidget);
      expect(find.text('G'), findsNothing);
      expect(find.text('R'), findsOneWidget);
      expect(find.bySemanticsLabel('Account'), findsOneWidget);
      final icons = find.byIcon(Icons.lock);
      final poster = find.byType(NouveauAvatar).at(1);
      expect(t.getSize(poster), const Size(50, 71));
      expect(t.getCenter(icons), t.getCenter(poster));
      for (final image in t.widgetList<NouveauNetworkImage>(
        find.byType(NouveauNetworkImage),
      )) {
        expect(image.decodeToDisplaySize, isTrue);
      }
    },
  );

  testWidgets(
    'controlled media and consent prompts never request protected URLs',
    (t) async {
      final requests = <String>[];
      var consent = false;
      await t.pumpWidget(
        _app(
          NouveauNetworkImageScope(
            resolve: (image) {
              requests.add(image.url);
              return image;
            },
            child: Column(
              children: [
                const NouveauAvatar(
                  url: 'https://private.example/photo',
                  fallbackUrl: 'https://private.example/backup',
                  child: Icon(Icons.lock),
                ),
                const NouveauIdentityCard(
                  name: 'Viewer',
                  avatar: Icon(Icons.person),
                  banner: Icon(Icons.book),
                  avatarUrl: 'https://private.example/portrait',
                  bannerUrl: 'https://private.example/cover',
                ),
                NouveauImageConsent(
                  origin: 'https://private.example:8443',
                  onPressed: () => consent = true,
                ),
              ],
            ),
          ),
          width: 245,
          scale: 1.8,
        ),
      );
      expect(find.text('https://private.example:8443'), findsOneWidget);
      await t.ensureVisible(find.text('Load external image'));
      await t.tap(find.text('Load external image'));
      await t.pumpAndSettle();
      expect(requests, isEmpty);
      expect(consent, isTrue);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'keyboard activated color choices expose a contrasting check mark',
    (t) async {
      var calls = 0;
      await t.pumpWidget(
        _app(
          Center(
            child: NouveauColorSwatch(
              label: 'Midnight',
              selected: true,
              color: Colors.black,
              onPressed: () => calls++,
            ),
          ),
        ),
      );
      expect(find.byTooltip('Midnight'), findsOneWidget);
      expect(t.getSize(find.byType(IconButton)), const Size.square(48));
      expect(
        t.widget<Icon>(find.byIcon(Icons.check_rounded)).color,
        Colors.white,
      );
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(calls, 1);
    },
  );

  testWidgets(
    'identity details follow actions on a narrow, large-type screen',
    (t) async {
      var opened = '';
      await t.pumpWidget(
        _app(
          NouveauIdentityCard(
            name: 'Portrait',
            badge: 'Account',
            subtitle: 'Joined 2026',
            actions: const Text('Share'),
            details: const Text('About'),
            banner: const Icon(Icons.wallpaper),
            avatar: const Icon(Icons.person),
            onAvatarTap: () => opened = 'portrait',
            onBannerTap: () => opened = 'banner',
          ),
          width: 240,
          scale: 2,
          brightness: Brightness.dark,
        ),
      );
      expect(
        t.getTopLeft(find.text('About')).dy,
        greaterThan(t.getBottomLeft(find.text('Share')).dy),
      );
      expect(find.bySemanticsLabel('Avatar · Portrait'), findsOneWidget);
      await t.tap(find.byIcon(Icons.wallpaper));
      expect(opened, 'banner');
      await t.tap(find.byIcon(Icons.person));
      expect(opened, 'portrait');
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('the responsive header reserves facts while its actions load', (
    t,
  ) async {
    Widget profile(bool loading) => NouveauProfileHeader(
      name: 'Actor',
      nativeName: 'Actor',
      loading: loading,
      actions: const [Text('Available')],
      facts: const NouveauFactGrid(
        facts: {'Language': 'English', 'Year': '2024'},
      ),
    );
    await t.pumpWidget(_app(profile(true), width: 210, scale: 2));
    expect(find.byType(NouveauStreamingShimmer), findsWidgets);
    expect(find.text('Available'), findsNothing);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Actor'), findsOneWidget);
    await t.pumpWidget(_app(profile(false), width: 800));
    expect(find.text('Available'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'busy favorites never repeat a pending action under reduced motion',
    (t) async {
      var calls = 0;
      Widget favorite({required bool busy, bool compact = false}) =>
          NouveauFavoriteButton(
            label: 'Favorite',
            tooltip: 'Add to favorites',
            selected: false,
            busy: busy,
            compact: compact,
            onPressed: () => calls++,
          );
      await t.pumpWidget(
        _app(
          Column(
            children: [
              favorite(busy: true),
              favorite(busy: true, compact: true),
            ],
          ),
          reducedMotion: true,
        ),
      );
      await t.pumpAndSettle();
      for (final indicator in t.widgetList<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      )) {
        expect(indicator.value, isNotNull);
      }
      await t.tap(find.text('Favorite'));
      await t.tap(find.byType(IconButton));
      expect(calls, 0);
      await t.pumpWidget(_app(favorite(busy: false)));
      await t.tap(find.text('Favorite'));
      expect(calls, 1);
    },
  );

  testWidgets(
    'quote indent is capped, directional and measurable before layout',
    (t) async {
      await t.pumpWidget(
        _app(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NouveauQuoteBlock(depth: 30, child: Text('Nested')),
                NouveauQuoteBlock.attributed(
                  author: 'Alice',
                  child: Text('Reply'),
                ),
                NouveauCodeBlock(child: Text('Snippet')),
                NouveauCodeBlock(scrollable: true, child: SizedBox(width: 900)),
                NouveauReplyBranch.inline(depth: 9, child: Text('Final')),
              ],
            ),
          ),
          width: 240,
        ),
      );
      expect(
        t.getSize(find.text('Nested')).width,
        240 - NouveauQuoteBlock.horizontalInset(3),
      );
      expect(
        t.getTopRight(find.text('Nested')).dx,
        240 - NouveauQuoteBlock.horizontalInset(3),
      );
      expect(
        t.getSize(find.text('Snippet')).width,
        240 - NouveauCodeBlock.horizontalPadding,
      );
      expect(t.getSize(find.text('Final')).width, 240);
      expect(find.text('Alice'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
