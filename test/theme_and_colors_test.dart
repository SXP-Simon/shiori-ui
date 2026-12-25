import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void _expectContrast(
  String schemeLabel,
  String pairName,
  Color foreground,
  Color background, {
  double minimum = 4.5,
}) {
  final double ratio = shioriContrastRatio(foreground, background);
  expect(
    ratio,
    greaterThanOrEqualTo(minimum),
    reason:
        '$schemeLabel failed WCAG contrast for $pairName '
        '(${ratio.toStringAsFixed(2)} < $minimum)',
  );
}

void main() {
  group('ShioriColorScheme WCAG contrast', () {
    final List<({String label, ShioriColorScheme scheme})> schemes =
        <({String label, ShioriColorScheme scheme})>[
          for (final Brightness b in Brightness.values) ...<
            ({String label, ShioriColorScheme scheme})
          >[
            (
              label: 'muchaGarden (${b.name})',
              scheme: ShioriColorScheme.muchaGarden(brightness: b),
            ),
            (
              label: 'twilightWisteria (${b.name})',
              scheme: ShioriColorScheme.twilightWisteria(brightness: b),
            ),
            (
              label: 'tiffanyPeacock (${b.name})',
              scheme: ShioriColorScheme.tiffanyPeacock(brightness: b),
            ),
            (
              label: 'autumnSarah (${b.name})',
              scheme: ShioriColorScheme.autumnSarah(brightness: b),
            ),
            for (final ShioriPaletteStyle style in ShioriPaletteStyle.values)
              (
                label: 'fromSeed/${style.name} (${b.name})',
                scheme: ShioriColorScheme.fromSeed(
                  seedColor: const Color(0xFF2D5016),
                  floralAccent: const Color(0xFF8B6DB5),
                  brightness: b,
                  style: style,
                ),
              ),
          ],
        ];

    for (final (:String label, :ShioriColorScheme scheme) in schemes) {
      test('$label meets >= 4.5 contrast on core semantic pairs', () {
        _expectContrast(label, 'ink vs background', scheme.ink, scheme.background);
        _expectContrast(label, 'ink vs surface', scheme.ink, scheme.surface);
        _expectContrast(label, 'onPrimary vs primary', scheme.onPrimary, scheme.primary);
        _expectContrast(label, 'onGold vs gold', scheme.onGold, scheme.gold);
        _expectContrast(label, 'onError vs error', scheme.onError, scheme.error);
      });
    }

    test('presetNames exposes all four built-in palettes', () {
      expect(ShioriColorScheme.presetNames, hasLength(4));
      expect(
        ShioriColorScheme.presetNames,
        containsAll(<String>[
          'Mucha Garden',
          'Twilight Wisteria',
          'Tiffany Peacock',
          'Autumn Sarah',
        ]),
      );
    });

    test('ShioriColorScheme.lerp interpolates endpoints and midpoint', () {
      final ShioriColorScheme light = ShioriColorScheme.muchaGarden();
      final ShioriColorScheme dark = ShioriColorScheme.muchaGarden(
        brightness: Brightness.dark,
      );

      expect(ShioriColorScheme.lerp(light, dark, 0.0), equals(light));
      expect(ShioriColorScheme.lerp(light, dark, 1.0), equals(dark));

      final ShioriColorScheme mid = ShioriColorScheme.lerp(light, dark, 0.5);
      expect(mid.primary, equals(Color.lerp(light.primary, dark.primary, 0.5)));
      expect(
        mid.background,
        equals(Color.lerp(light.background, dark.background, 0.5)),
      );
      expect(mid.gold, equals(Color.lerp(light.gold, dark.gold, 0.5)));
      expect(mid.ink, equals(Color.lerp(light.ink, dark.ink, 0.5)));
    });
  });

  group('ShioriTypography', () {
    test('uses packages/shiori_ui/ prefixed bundled dual-layer fonts', () {
      final ShioriTypography typography = ShioriTypography.standard();

      expect(
        shioriDisplayFontFamily,
        equals('packages/shiori_ui/Playfair Display'),
      );
      expect(
        shioriEditorialFontFamily,
        equals('packages/shiori_ui/Cormorant Garamond'),
      );
      expect(
        shioriCjkDisplayFontFamily,
        equals('packages/shiori_ui/LXGW Neo ZhiSong'),
      );
      expect(
        shioriCjkEditorialFontFamily,
        equals('packages/shiori_ui/Zhuque Fangsong'),
      );

      expect(
        typography.display.fontFamily,
        equals('packages/shiori_ui/Playfair Display'),
      );
      expect(
        typography.display.fontFamilyFallback,
        contains('packages/shiori_ui/LXGW Neo ZhiSong'),
      );
      expect(
        typography.heading.fontFamilyFallback,
        contains('packages/shiori_ui/LXGW Neo ZhiSong'),
      );
      expect(
        typography.bodyLg.fontFamily,
        equals('packages/shiori_ui/Cormorant Garamond'),
      );
      expect(
        typography.bodyLg.fontFamilyFallback,
        contains('packages/shiori_ui/Zhuque Fangsong'),
      );
      expect(
        typography.captionItalic.fontFamily,
        equals('packages/shiori_ui/Cormorant Garamond'),
      );
      expect(
        typography.captionItalic.fontFamilyFallback,
        contains('packages/shiori_ui/Zhuque Fangsong'),
      );
    });

    test('ShioriThemeData.lerp blends colors, typography, and switches flags', () {
      final ShioriThemeData a = ShioriThemeData(
        colorScheme: ShioriColorScheme.muchaGarden(),
        ornamentDensity: ShioriOrnamentDensity.subtle,
        enableShaders: false,
      );
      final ShioriThemeData b = ShioriThemeData(
        colorScheme: ShioriColorScheme.tiffanyPeacock(
          brightness: Brightness.dark,
        ),
        ornamentDensity: ShioriOrnamentDensity.opulent,
        enableShaders: true,
      );

      expect(ShioriThemeData.lerp(a, b, 0.0), equals(a));
      expect(ShioriThemeData.lerp(a, b, 1.0), equals(b));

      final ShioriThemeData early = ShioriThemeData.lerp(a, b, 0.25);
      final ShioriThemeData late = ShioriThemeData.lerp(a, b, 0.75);

      expect(early.ornamentDensity, equals(ShioriOrnamentDensity.subtle));
      expect(early.enableShaders, isFalse);
      expect(late.ornamentDensity, equals(ShioriOrnamentDensity.opulent));
      expect(late.enableShaders, isTrue);
      expect(
        early.colorScheme.background,
        equals(Color.lerp(a.colorScheme.background, b.colorScheme.background, 0.25)),
      );
    });
  });

  group('ShioriSurfaceScope', () {
    test('steps cleanly through surface levels and clamps at stained', () {
      expect(ShioriSurfaceLevel.ground.next, equals(ShioriSurfaceLevel.vellum));
      expect(ShioriSurfaceLevel.vellum.next, equals(ShioriSurfaceLevel.pavilion));
      expect(ShioriSurfaceLevel.pavilion.next, equals(ShioriSurfaceLevel.alcove));
      expect(ShioriSurfaceLevel.alcove.next, equals(ShioriSurfaceLevel.stained));
      expect(ShioriSurfaceLevel.stained.next, equals(ShioriSurfaceLevel.stained));
    });

    testWidgets('nested ShioriSurface widgets advance enclosing scope', (
      WidgetTester tester,
    ) async {
      final List<ShioriSurfaceLevel> observed = <ShioriSurfaceLevel>[];

      await tester.pumpWidget(
        ShioriTheme(
          data: ShioriThemeData.muchaLight(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (BuildContext context) {
                observed.add(ShioriSurfaceScope.of(context));
                return ShioriSurface(
                  child: Builder(
                    builder: (BuildContext context) {
                      observed.add(ShioriSurfaceScope.of(context));
                      return ShioriSurface(
                        child: Builder(
                          builder: (BuildContext context) {
                            observed.add(ShioriSurfaceScope.of(context));
                            return ShioriSurface(
                              child: Builder(
                                builder: (BuildContext context) {
                                  observed.add(ShioriSurfaceScope.of(context));
                                  return ShioriSurface(
                                    child: Builder(
                                      builder: (BuildContext context) {
                                        observed.add(
                                          ShioriSurfaceScope.of(context),
                                        );
                                        return const SizedBox.shrink();
                                      },
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
      );

      expect(
        observed,
        equals(<ShioriSurfaceLevel>[
          ShioriSurfaceLevel.ground,
          ShioriSurfaceLevel.vellum,
          ShioriSurfaceLevel.pavilion,
          ShioriSurfaceLevel.alcove,
          ShioriSurfaceLevel.stained,
        ]),
      );
    });
  });

  group('ShioriLocalizations', () {
    test('provides complete English and Simplified Chinese copy', () {
      final ShioriLocalizations en = ShioriLocalizations.en();
      final ShioriLocalizations zh = ShioriLocalizations.zh();

      expect(en.close, equals('Close'));
      expect(en.search, equals('Search'));
      expect(en.clear, equals('Clear'));
      expect(en.newBadge, equals('New'));

      expect(zh.close, equals('关闭'));
      expect(zh.search, equals('搜索'));
      expect(zh.clear, equals('清除'));
      expect(zh.newBadge, equals('新'));
      expect(zh, isNot(equals(en)));
    });

    testWidgets('ShioriLocalizations.of resolves scope and zh locale fallback', (
      WidgetTester tester,
    ) async {
      late ShioriLocalizations resolvedScope;
      late ShioriLocalizations resolvedDefault;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: <Widget>[
              Builder(
                builder: (BuildContext context) {
                  resolvedDefault = ShioriLocalizations.of(context);
                  return const SizedBox.shrink();
                },
              ),
              ShioriLocalizationsScope(
                localizations: ShioriLocalizations.zh(),
                child: Builder(
                  builder: (BuildContext context) {
                    resolvedScope = ShioriLocalizations.of(context);
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      );

      expect(resolvedDefault, equals(ShioriLocalizations.en()));
      expect(resolvedScope, equals(ShioriLocalizations.zh()));

      late ShioriLocalizations resolvedLocale;
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          locale: const Locale('zh', 'CN'),
          supportedLocales: const <Locale>[
            Locale('en', 'US'),
            Locale('zh', 'CN'),
          ],
          pageRouteBuilder: <T>(
            RouteSettings settings,
            WidgetBuilder builder,
          ) {
            return PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (BuildContext context, _, _) => builder(context),
            );
          },
          home: Builder(
            builder: (BuildContext context) {
              resolvedLocale = ShioriLocalizations.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolvedLocale, equals(ShioriLocalizations.zh()));
    });
  });

  group('ShioriMotion', () {
    testWidgets('resolveDuration returns Duration.zero when animations disabled', (
      WidgetTester tester,
    ) async {
      const Duration base = Duration(milliseconds: 550);
      late Duration reducedDuration;
      late Duration fullDuration;
      late bool shouldAnimateReduced;
      late bool shouldAnimateFull;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: <Widget>[
              MediaQuery(
                data: const MediaQueryData(disableAnimations: true),
                child: Builder(
                  builder: (BuildContext context) {
                    reducedDuration = ShioriMotion.resolveDuration(context, base);
                    shouldAnimateReduced = ShioriMotion.shouldAnimate(
                      context,
                      true,
                    );
                    return const SizedBox.shrink();
                  },
                ),
              ),
              MediaQuery(
                data: const MediaQueryData(disableAnimations: false),
                child: Builder(
                  builder: (BuildContext context) {
                    fullDuration = ShioriMotion.resolveDuration(context, base);
                    shouldAnimateFull = ShioriMotion.shouldAnimate(context, true);
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      );

      expect(reducedDuration, equals(Duration.zero));
      expect(shouldAnimateReduced, isFalse);
      expect(fullDuration, equals(base));
      expect(shouldAnimateFull, isTrue);
    });
  });
}
