import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void _expectGrayscale(Color color, String tokenName) {
  final maxChannel = color.r > color.g
      ? (color.r > color.b ? color.r : color.b)
      : (color.g > color.b ? color.g : color.b);
  final minChannel = color.r < color.g
      ? (color.r < color.b ? color.r : color.b)
      : (color.g < color.b ? color.g : color.b);
  expect(
    maxChannel - minChannel,
    lessThan(0.05),
    reason:
        '$tokenName should stay neutral near-grayscale in monochrome mode',
  );
}

void main() {
  group('ShioriThemePreset & ShioriColorScheme.fromPreset', () {
    test('all 6 presets build distinct light and dark schemes', () {
      expect(ShioriThemePreset.values, hasLength(6));

      final lightBackgrounds = <Color>{};
      final darkBackgrounds = <Color>{};

      for (final preset in ShioriThemePreset.values) {
        final light = ShioriColorScheme.fromPreset(
          preset,
          brightness: Brightness.light,
        );
        final dark = ShioriColorScheme.fromPreset(
          preset,
          brightness: Brightness.dark,
        );

        expect(light.brightness, Brightness.light);
        expect(light.isDark, isFalse);
        expect(dark.brightness, Brightness.dark);
        expect(dark.isDark, isTrue);
        expect(
          light.background,
          isNot(dark.background),
          reason: '${preset.name} light and dark backgrounds should differ',
        );

        lightBackgrounds.add(light.background);
        darkBackgrounds.add(dark.background);

        final lightTheme = ShioriThemeData.fromPreset(
          preset,
          brightness: Brightness.light,
        );
        final darkTheme = ShioriThemeData.fromPreset(
          preset,
          brightness: Brightness.dark,
        );
        expect(lightTheme.colorScheme, light);
        expect(darkTheme.colorScheme, dark);
        expect(lightTheme.isDark, isFalse);
        expect(darkTheme.isDark, isTrue);
        expect(lightTheme.preset, preset);
        expect(darkTheme.preset, preset);
      }

      expect(
        lightBackgrounds,
        hasLength(ShioriThemePreset.values.length),
        reason: 'Each preset should have a distinct light background',
      );
      expect(
        darkBackgrounds,
        hasLength(ShioriThemePreset.values.length),
        reason: 'Each preset should have a distinct dark background',
      );
    });
  });

  group('ShioriColorScheme.fromSeed', () {
    const seed = Color(0xFF2B6CB0);

    test('supports all 4 ShioriColorStyle modes in light and dark', () {
      expect(ShioriColorStyle.values, hasLength(4));

      for (final brightness in Brightness.values) {
        final primaries = <Color>{};
        for (final style in ShioriColorStyle.values) {
          final scheme = ShioriColorScheme.fromSeed(
            seedColor: seed,
            brightness: brightness,
            style: style,
          );
          expect(scheme.brightness, brightness);
          expect(scheme.isDark, brightness == Brightness.dark);
          expect(scheme.ring, scheme.primary);
          primaries.add(scheme.primary);

          final theme = ShioriThemeData.fromSeed(
            seedColor: seed,
            brightness: brightness,
            style: style,
          );
          expect(theme.colorScheme, scheme);
        }
        expect(
          primaries.length,
          greaterThanOrEqualTo(3),
          reason: 'Styles should produce visibly differentiated primary tones',
        );
      }
    });

    test('monochrome style keeps generated surfaces and accents grayscale', () {
      for (final brightness in Brightness.values) {
        final mono = ShioriColorScheme.fromSeed(
          seedColor: const Color(0xFFE03131),
          brightness: brightness,
          style: ShioriColorStyle.monochrome,
        );

        _expectGrayscale(mono.background, 'background');
        _expectGrayscale(mono.backgroundSecondary, 'backgroundSecondary');
        _expectGrayscale(mono.card, 'card');
        _expectGrayscale(mono.muted, 'muted');
        _expectGrayscale(mono.inset, 'inset');
        _expectGrayscale(mono.foreground, 'foreground');
        _expectGrayscale(mono.mutedForeground, 'mutedForeground');
        _expectGrayscale(mono.faintForeground, 'faintForeground');
        _expectGrayscale(mono.primary, 'primary');
        _expectGrayscale(mono.onPrimary, 'onPrimary');
        _expectGrayscale(mono.primarySoft, 'primarySoft');
        _expectGrayscale(mono.primaryLine, 'primaryLine');
        _expectGrayscale(mono.secondary, 'secondary');
        _expectGrayscale(mono.onSecondary, 'onSecondary');
        _expectGrayscale(mono.secondarySoft, 'secondarySoft');
        _expectGrayscale(mono.border, 'border');
        _expectGrayscale(mono.input, 'input');
        _expectGrayscale(mono.ring, 'ring');
      }
    });
  });

  group('ShioriColorScheme lerp, copyWith, equality & hashCode', () {
    final light = ShioriColorScheme.fromPreset(
      ShioriThemePreset.washi,
      brightness: Brightness.light,
    );
    final dark = ShioriColorScheme.fromPreset(
      ShioriThemePreset.atri,
      brightness: Brightness.dark,
    );

    test('lerp returns endpoints, interpolates midpoint, and clamps t', () {
      expect(ShioriColorScheme.lerp(light, dark, 0.0), light);
      expect(ShioriColorScheme.lerp(light, dark, 1.0), dark);
      expect(ShioriColorScheme.lerp(light, dark, -0.5), light);
      expect(ShioriColorScheme.lerp(light, dark, 1.5), dark);

      final early = ShioriColorScheme.lerp(light, dark, 0.25);
      expect(early.brightness, Brightness.light);
      expect(early.background, Color.lerp(light.background, dark.background, 0.25));

      final mid = ShioriColorScheme.lerp(light, dark, 0.5);
      expect(mid.brightness, Brightness.dark);
      expect(mid.primary, Color.lerp(light.primary, dark.primary, 0.5));
      expect(mid.card, Color.lerp(light.card, dark.card, 0.5));
    });

    test('copyWith overrides requested tokens while preserving others', () {
      expect(light.copyWith(), light);

      const customPrimary = Color(0xFF112233);
      const customCard = Color(0xFFFAF0E6);
      final updated = light.copyWith(
        primary: customPrimary,
        card: customCard,
      );

      expect(updated.primary, customPrimary);
      expect(updated.card, customCard);
      expect(updated.background, light.background);
      expect(updated.secondary, light.secondary);
      expect(updated.foreground, light.foreground);
      expect(updated.destructive, light.destructive);
    });

    test('equality and hashCode reflect semantic color fields', () {
      final duplicate = ShioriColorScheme.fromPreset(
        ShioriThemePreset.washi,
        brightness: Brightness.light,
      );
      expect(light, equals(duplicate));
      expect(light.hashCode, equals(duplicate.hashCode));

      final modified = light.copyWith(primary: const Color(0xFF123456));
      expect(light, isNot(equals(modified)));
      expect(light, isNot(equals(dark)));
    });
  });

  group('ShioriSurfaceLevel auto-stepping & ShioriSurfaceScope', () {
    test('next follows page -> card -> block -> inset -> inset', () {
      expect(ShioriSurfaceLevel.page.next, ShioriSurfaceLevel.card);
      expect(ShioriSurfaceLevel.card.next, ShioriSurfaceLevel.block);
      expect(ShioriSurfaceLevel.block.next, ShioriSurfaceLevel.inset);
      expect(ShioriSurfaceLevel.inset.next, ShioriSurfaceLevel.inset);
    });

    testWidgets('nested ShioriSurface widgets step automatically', (
      WidgetTester tester,
    ) async {
      final levels = <String, ShioriSurfaceLevel>{};

      Widget probe(String id) => Builder(
        builder: (BuildContext context) {
          levels[id] = ShioriSurfaceScope.of(context);
          return const SizedBox.shrink();
        },
      );

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ShioriTheme(
            data: ShioriThemeData.fromPreset(ShioriThemePreset.washi),
            child: Column(
              children: <Widget>[
                probe('root'),
                ShioriSurfaceScope(
                  level: ShioriSurfaceLevel.page,
                  child: Column(
                    children: <Widget>[
                      probe('page'),
                      ShioriSurface(
                        child: Column(
                          children: <Widget>[
                            probe('depth1'),
                            ShioriSurface(
                              child: Column(
                                children: <Widget>[
                                  probe('depth2'),
                                  ShioriSurface(
                                    child: Column(
                                      children: <Widget>[
                                        probe('depth3'),
                                        ShioriSurface(
                                          child: probe('depth4'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      ShioriSurface(
                        level: ShioriSurfaceLevel.page,
                        child: probe('explicitPage'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(levels['root'], ShioriSurfaceLevel.page);
      expect(levels['page'], ShioriSurfaceLevel.page);
      expect(levels['depth1'], ShioriSurfaceLevel.card);
      expect(levels['depth2'], ShioriSurfaceLevel.block);
      expect(levels['depth3'], ShioriSurfaceLevel.inset);
      expect(levels['depth4'], ShioriSurfaceLevel.inset);
      expect(levels['explicitPage'], ShioriSurfaceLevel.page);
    });
  });

  group('ShioriCorner.fit', () {
    test('selects largest corner token <= shortestSide / 3', () {
      expect(ShioriCorner.fit(-10), ShioriCorner.none);
      expect(ShioriCorner.fit(0), ShioriCorner.none);
      expect(ShioriCorner.fit(17.9), ShioriCorner.none);
      expect(ShioriCorner.fit(18), ShioriCorner.xs);
      expect(ShioriCorner.fit(29.9), ShioriCorner.xs);
      expect(ShioriCorner.fit(30), ShioriCorner.sm);
      expect(ShioriCorner.fit(41.9), ShioriCorner.sm);
      expect(ShioriCorner.fit(42), ShioriCorner.md);
      expect(ShioriCorner.fit(53.9), ShioriCorner.md);
      expect(ShioriCorner.fit(54), ShioriCorner.lg);
      expect(ShioriCorner.fit(71.9), ShioriCorner.lg);
      expect(ShioriCorner.fit(72), ShioriCorner.xl);
      expect(ShioriCorner.fit(83.9), ShioriCorner.xl);
      expect(ShioriCorner.fit(84), ShioriCorner.xxl);
      expect(ShioriCorner.fit(600), ShioriCorner.xxl);
    });
  });
}
