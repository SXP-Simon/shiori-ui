import 'package:flutter/widgets.dart';

import 'colors.dart';

/// Stylistic strategy used when generating a palette via [ShioriColorScheme.fromSeed].
enum ShioriPaletteStyle {
  /// Balanced parchment/conservatory grounds with organic botanical accents.
  botanical,

  /// Richer stained-glass jewel accents and warmer gilded lighting.
  illuminated,

  /// Grounds gently infused with the seed pigment's hue.
  tintedVellum,

  /// Restrained ink-and-paper engraving palette with hushed accents.
  monochromeInk,
}

/// Semantic color tokens for a complete Shiori UI theme.
@immutable
class ShioriColorScheme {
  const ShioriColorScheme({
    required this.brightness,
    required this.name,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.gold,
    required this.onGold,
    required this.goldContainer,
    required this.wisteria,
    required this.onWisteria,
    required this.wisteriaContainer,
    required this.leaf,
    required this.onLeaf,
    required this.leafContainer,
    required this.springBud,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.warning,
    required this.success,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceAlcove,
    required this.surfaceTranslucent,
    required this.ink,
    required this.inkMuted,
    required this.inkSubtle,
    required this.borderGold,
    required this.borderGoldHover,
    required this.borderVine,
    required this.auraForest,
    required this.auraGold,
    required this.auraWisteria,
    required this.scrim,
  });

  /// Canonical names of the built-in Art Nouveau palette presets.
  static const List<String> presetNames = <String>[
    'Mucha Garden',
    'Twilight Wisteria',
    'Tiffany Peacock',
    'Autumn Sarah',
  ];

  /// Classic Mucha ivory, forest green, antique gold, and wisteria garden.
  factory ShioriColorScheme.muchaGarden({
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      const Color gold = ShioriGardenTokens.gildedBrass;
      const Color wisteria = ShioriGardenTokens.moonIris;
      const Color sage = ShioriGardenTokens.nightSage;
      return ShioriColorScheme(
        brightness: Brightness.dark,
        name: 'Mucha Garden',
        primary: sage,
        onPrimary: ShioriGardenTokens.absintheNight,
        primaryContainer: const Color(0xFF263327),
        onPrimaryContainer: sage,
        gold: gold,
        onGold: ShioriGardenTokens.absintheNight,
        goldContainer: const Color(0xFF342C17),
        wisteria: wisteria,
        onWisteria: const Color(0xFF1A142B),
        wisteriaContainer: const Color(0xFF2C2640),
        leaf: sage,
        onLeaf: ShioriGardenTokens.absintheNight,
        leafContainer: const Color(0xFF243025),
        springBud: const Color(0xFF6DDD65),
        error: const Color(0xFFE58A96),
        onError: const Color(0xFF2B0E14),
        errorContainer: const Color(0xFF3C1C22),
        warning: const Color(0xFFE6B55E),
        success: const Color(0xFF83D47E),
        background: ShioriGardenTokens.absintheNight,
        surface: ShioriGardenTokens.conservatoryMoss,
        surfaceElevated: ShioriGardenTokens.pavilionNight,
        surfaceAlcove: const Color(0xFF0C100D),
        surfaceTranslucent:
            ShioriGardenTokens.conservatoryMoss.withValues(alpha: 0.80),
        ink: ShioriGardenTokens.ivory,
        inkMuted: const Color(0xFFB5BFAB),
        inkSubtle: const Color(0xFF8F9A86),
        borderGold: gold.withValues(alpha: 0.34),
        borderGoldHover: gold.withValues(alpha: 0.68),
        borderVine: sage.withValues(alpha: 0.28),
        auraForest: const Color(0xFF4F7A48).withValues(alpha: 0.24),
        auraGold: gold.withValues(alpha: 0.32),
        auraWisteria: wisteria.withValues(alpha: 0.24),
        scrim: const Color(0xFF060907).withValues(alpha: 0.66),
      );
    }

    const Color gold = ShioriGardenTokens.gold;
    const Color leaf = ShioriGardenTokens.leaf;
    const Color wisteria = ShioriGardenTokens.wisteria;
    const Color forest = ShioriGardenTokens.forest;
    return ShioriColorScheme(
      brightness: Brightness.light,
      name: 'Mucha Garden',
      primary: forest,
      onPrimary: ShioriGardenTokens.softIvory,
      primaryContainer: const Color(0xFFE1E9D5),
      onPrimaryContainer: forest,
      gold: gold,
      onGold: ShioriGardenTokens.absintheNight,
      goldContainer: const Color(0xFFF3E9C6),
      wisteria: wisteria,
      onWisteria: const Color(0xFF0B0712),
      wisteriaContainer: const Color(0xFFECE6F5),
      leaf: leaf,
      onLeaf: ShioriGardenTokens.softIvory,
      leafContainer: const Color(0xFFDFEADF),
      springBud: ShioriGardenTokens.springShoot,
      error: ShioriGardenTokens.berryRose,
      onError: ShioriGardenTokens.softIvory,
      errorContainer: const Color(0xFFF5E1E4),
      warning: ShioriGardenTokens.amberSap,
      success: leaf,
      background: ShioriGardenTokens.ivory,
      surface: ShioriGardenTokens.softIvory,
      surfaceElevated: const Color(0xFFFFFDF8),
      surfaceAlcove: const Color(0xFFEDE6D3),
      surfaceTranslucent:
          ShioriGardenTokens.softIvory.withValues(alpha: 0.78),
      ink: forest,
      inkMuted: const Color(0xFF4D6439),
      inkSubtle: const Color(0xFF5D704C),
      borderGold: gold.withValues(alpha: 0.35),
      borderGoldHover: gold.withValues(alpha: 0.68),
      borderVine: leaf.withValues(alpha: 0.30),
      auraForest: forest.withValues(alpha: 0.20),
      auraGold: gold.withValues(alpha: 0.42),
      auraWisteria: wisteria.withValues(alpha: 0.24),
      scrim: ShioriGardenTokens.absintheNight.withValues(alpha: 0.45),
    );
  }

  /// Dusk-lit wisteria pergola framed in night sage and antique brass.
  factory ShioriColorScheme.twilightWisteria({
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      const Color bg = Color(0xFF14131D);
      const Color surface = Color(0xFF1C1A28);
      const Color elevated = Color(0xFF252236);
      const Color iris = ShioriGardenTokens.moonIris;
      const Color brass = ShioriGardenTokens.gildedBrass;
      const Color sage = ShioriGardenTokens.nightSage;
      return ShioriColorScheme(
        brightness: Brightness.dark,
        name: 'Twilight Wisteria',
        primary: iris,
        onPrimary: const Color(0xFF1A142E),
        primaryContainer: const Color(0xFF2F2848),
        onPrimaryContainer: iris,
        gold: brass,
        onGold: ShioriGardenTokens.absintheNight,
        goldContainer: const Color(0xFF342C19),
        wisteria: const Color(0xFFA890E8),
        onWisteria: const Color(0xFF161028),
        wisteriaContainer: const Color(0xFF2B2342),
        leaf: sage,
        onLeaf: ShioriGardenTokens.absintheNight,
        leafContainer: const Color(0xFF252D26),
        springBud: const Color(0xFF79D888),
        error: const Color(0xFFE78E9D),
        onError: const Color(0xFF2B0E16),
        errorContainer: const Color(0xFF3E1D26),
        warning: const Color(0xFFE7B866),
        success: const Color(0xFF8CD195),
        background: bg,
        surface: surface,
        surfaceElevated: elevated,
        surfaceAlcove: const Color(0xFF0E0D15),
        surfaceTranslucent: surface.withValues(alpha: 0.80),
        ink: const Color(0xFFF3EFFB),
        inkMuted: const Color(0xFFBBB4CF),
        inkSubtle: const Color(0xFF968EAD),
        borderGold: brass.withValues(alpha: 0.30),
        borderGoldHover: brass.withValues(alpha: 0.65),
        borderVine: iris.withValues(alpha: 0.32),
        auraForest: const Color(0xFF566B54).withValues(alpha: 0.22),
        auraGold: brass.withValues(alpha: 0.26),
        auraWisteria: iris.withValues(alpha: 0.34),
        scrim: const Color(0xFF08070D).withValues(alpha: 0.68),
      );
    }

    const Color primary = Color(0xFF563B7E);
    const Color bg = Color(0xFFF4F1F8);
    const Color surface = Color(0xFFFAF8FC);
    const Color gold = ShioriGardenTokens.gold;
    const Color leaf = ShioriGardenTokens.leaf;
    const Color wisteria = ShioriGardenTokens.wisteria;
    return ShioriColorScheme(
      brightness: Brightness.light,
      name: 'Twilight Wisteria',
      primary: primary,
      onPrimary: surface,
      primaryContainer: const Color(0xFFE6DDF3),
      onPrimaryContainer: primary,
      gold: gold,
      onGold: ShioriGardenTokens.absintheNight,
      goldContainer: const Color(0xFFF3E9C9),
      wisteria: wisteria,
      onWisteria: const Color(0xFF0B0712),
      wisteriaContainer: const Color(0xFFEAE2F5),
      leaf: leaf,
      onLeaf: ShioriGardenTokens.softIvory,
      leafContainer: const Color(0xFFDFEADF),
      springBud: const Color(0xFF4FB864),
      error: ShioriGardenTokens.berryRose,
      onError: ShioriGardenTokens.softIvory,
      errorContainer: const Color(0xFFF5E1E4),
      warning: ShioriGardenTokens.amberSap,
      success: leaf,
      background: bg,
      surface: surface,
      surfaceElevated: const Color(0xFFFFFFFF),
      surfaceAlcove: const Color(0xFFEAE4F2),
      surfaceTranslucent: surface.withValues(alpha: 0.78),
      ink: const Color(0xFF2B2040),
      inkMuted: const Color(0xFF5A4E70),
      inkSubtle: const Color(0xFF6B5F82),
      borderGold: gold.withValues(alpha: 0.33),
      borderGoldHover: gold.withValues(alpha: 0.66),
      borderVine: wisteria.withValues(alpha: 0.34),
      auraForest: ShioriGardenTokens.forest.withValues(alpha: 0.16),
      auraGold: gold.withValues(alpha: 0.34),
      auraWisteria: wisteria.withValues(alpha: 0.32),
      scrim: const Color(0xFF161122).withValues(alpha: 0.45),
    );
  }

  /// Tiffany Favrile glasswork: peacock teal, amber gold, opal vellum, violet.
  factory ShioriColorScheme.tiffanyPeacock({
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      const Color bg = Color(0xFF0D1819);
      const Color surface = Color(0xFF132224);
      const Color elevated = Color(0xFF1A2E30);
      const Color tealLight = Color(0xFF7FD0CE);
      const Color amberGold = Color(0xFFE0B23A);
      const Color violet = Color(0xFFBCA8E8);
      return ShioriColorScheme(
        brightness: Brightness.dark,
        name: 'Tiffany Peacock',
        primary: tealLight,
        onPrimary: const Color(0xFF0B1C1D),
        primaryContainer: const Color(0xFF1B3A3D),
        onPrimaryContainer: tealLight,
        gold: amberGold,
        onGold: const Color(0xFF1B1406),
        goldContainer: const Color(0xFF35290F),
        wisteria: violet,
        onWisteria: const Color(0xFF1B1330),
        wisteriaContainer: const Color(0xFF2B2340),
        leaf: const Color(0xFF8CCFB0),
        onLeaf: const Color(0xFF0D1E17),
        leafContainer: const Color(0xFF1D342A),
        springBud: const Color(0xFF5CD6A8),
        error: const Color(0xFFE88A8E),
        onError: const Color(0xFF2C0E10),
        errorContainer: const Color(0xFF3D1C1E),
        warning: const Color(0xFFE8B959),
        success: const Color(0xFF6DD4AA),
        background: bg,
        surface: surface,
        surfaceElevated: elevated,
        surfaceAlcove: const Color(0xFF081112),
        surfaceTranslucent: surface.withValues(alpha: 0.80),
        ink: ShioriGardenTokens.opalVellum,
        inkMuted: const Color(0xFFA9C3C2),
        inkSubtle: const Color(0xFF81A1A0),
        borderGold: amberGold.withValues(alpha: 0.34),
        borderGoldHover: amberGold.withValues(alpha: 0.68),
        borderVine: tealLight.withValues(alpha: 0.30),
        auraForest: const Color(0xFF2B7A7C).withValues(alpha: 0.28),
        auraGold: amberGold.withValues(alpha: 0.30),
        auraWisteria: violet.withValues(alpha: 0.24),
        scrim: const Color(0xFF040A0B).withValues(alpha: 0.68),
      );
    }

    const Color teal = ShioriGardenTokens.peacockTeal;
    const Color gold = ShioriGardenTokens.favrileGold;
    const Color bg = ShioriGardenTokens.opalVellum;
    const Color violet = ShioriGardenTokens.dragonflyViolet;
    const Color surface = Color(0xFFFAF8F1);
    return ShioriColorScheme(
      brightness: Brightness.light,
      name: 'Tiffany Peacock',
      primary: teal,
      onPrimary: surface,
      primaryContainer: const Color(0xFFD6E9E8),
      onPrimaryContainer: teal,
      gold: gold,
      onGold: ShioriGardenTokens.absintheNight,
      goldContainer: const Color(0xFFF6EAD0),
      wisteria: violet,
      onWisteria: surface,
      wisteriaContainer: const Color(0xFFE9E4F4),
      leaf: const Color(0xFF2F6F5B),
      onLeaf: surface,
      leafContainer: const Color(0xFFD9EAE3),
      springBud: const Color(0xFF39B89A),
      error: ShioriGardenTokens.berryRose,
      onError: surface,
      errorContainer: const Color(0xFFF5E1E4),
      warning: ShioriGardenTokens.amberSap,
      success: const Color(0xFF2F6F5B),
      background: bg,
      surface: surface,
      surfaceElevated: const Color(0xFFFFFEFA),
      surfaceAlcove: const Color(0xFFE9E4D4),
      surfaceTranslucent: surface.withValues(alpha: 0.78),
      ink: const Color(0xFF143C3F),
      inkMuted: const Color(0xFF3B6164),
      inkSubtle: const Color(0xFF4D7275),
      borderGold: gold.withValues(alpha: 0.36),
      borderGoldHover: gold.withValues(alpha: 0.70),
      borderVine: teal.withValues(alpha: 0.28),
      auraForest: teal.withValues(alpha: 0.22),
      auraGold: gold.withValues(alpha: 0.40),
      auraWisteria: violet.withValues(alpha: 0.24),
      scrim: const Color(0xFF0A1D1F).withValues(alpha: 0.46),
    );
  }

  /// Theatrical Bernhardt velvet palette: burgundy, burnished copper, champagne.
  factory ShioriColorScheme.autumnSarah({
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      const Color bg = Color(0xFF1A1113);
      const Color surface = Color(0xFF24171A);
      const Color elevated = Color(0xFF301F23);
      const Color roseHighlight = Color(0xFFE6A1AD);
      const Color copper = Color(0xFFE0A948);
      const Color plum = Color(0xFFD2A4CE);
      const Color sageOlive = Color(0xFFBCC99C);
      return ShioriColorScheme(
        brightness: Brightness.dark,
        name: 'Autumn Sarah',
        primary: roseHighlight,
        onPrimary: const Color(0xFF2B1016),
        primaryContainer: const Color(0xFF44222A),
        onPrimaryContainer: roseHighlight,
        gold: copper,
        onGold: const Color(0xFF211508),
        goldContainer: const Color(0xFF3B2814),
        wisteria: plum,
        onWisteria: const Color(0xFF281529),
        wisteriaContainer: const Color(0xFF392338),
        leaf: sageOlive,
        onLeaf: const Color(0xFF1A1F12),
        leafContainer: const Color(0xFF2A3120),
        springBud: const Color(0xFFA7CC66),
        error: const Color(0xFFF28B8B),
        onError: const Color(0xFF2E0D0E),
        errorContainer: const Color(0xFF451D1F),
        warning: const Color(0xFFEDB95E),
        success: const Color(0xFFA0C97E),
        background: bg,
        surface: surface,
        surfaceElevated: elevated,
        surfaceAlcove: const Color(0xFF120B0D),
        surfaceTranslucent: surface.withValues(alpha: 0.80),
        ink: ShioriGardenTokens.champagneParchment,
        inkMuted: const Color(0xFFCCB8B4),
        inkSubtle: const Color(0xFFA68F8C),
        borderGold: copper.withValues(alpha: 0.34),
        borderGoldHover: copper.withValues(alpha: 0.68),
        borderVine: sageOlive.withValues(alpha: 0.28),
        auraForest: const Color(0xFF7D3342).withValues(alpha: 0.28),
        auraGold: copper.withValues(alpha: 0.32),
        auraWisteria: plum.withValues(alpha: 0.22),
        scrim: const Color(0xFF0A0506).withValues(alpha: 0.68),
      );
    }

    const Color burgundy = ShioriGardenTokens.sarahBurgundy;
    const Color copper = ShioriGardenTokens.burnishedCopper;
    const Color bg = ShioriGardenTokens.champagneParchment;
    const Color olive = ShioriGardenTokens.oliveVine;
    const Color sepia = ShioriGardenTokens.sepiaInk;
    const Color surface = Color(0xFFFCF7F0);
    const Color mauve = Color(0xFF7E4F74);
    return ShioriColorScheme(
      brightness: Brightness.light,
      name: 'Autumn Sarah',
      primary: burgundy,
      onPrimary: surface,
      primaryContainer: const Color(0xFFF0DCE0),
      onPrimaryContainer: burgundy,
      gold: copper,
      onGold: ShioriGardenTokens.absintheNight,
      goldContainer: const Color(0xFFF5E6C9),
      wisteria: mauve,
      onWisteria: surface,
      wisteriaContainer: const Color(0xFFEFE3EC),
      leaf: olive,
      onLeaf: surface,
      leafContainer: const Color(0xFFE5E9D6),
      springBud: const Color(0xFF7BA442),
      error: const Color(0xFFA3262F),
      onError: surface,
      errorContainer: const Color(0xFFF7DFE1),
      warning: ShioriGardenTokens.amberSap,
      success: olive,
      background: bg,
      surface: surface,
      surfaceElevated: const Color(0xFFFFFCF7),
      surfaceAlcove: const Color(0xFFEDE2D1),
      surfaceTranslucent: surface.withValues(alpha: 0.78),
      ink: sepia,
      inkMuted: const Color(0xFF634F41),
      inkSubtle: const Color(0xFF766153),
      borderGold: copper.withValues(alpha: 0.36),
      borderGoldHover: copper.withValues(alpha: 0.70),
      borderVine: olive.withValues(alpha: 0.32),
      auraForest: burgundy.withValues(alpha: 0.20),
      auraGold: copper.withValues(alpha: 0.40),
      auraWisteria: mauve.withValues(alpha: 0.24),
      scrim: const Color(0xFF1E1214).withValues(alpha: 0.46),
    );
  }

  /// Derives a complete, contrast-checked Art Nouveau scheme from [seedColor].
  factory ShioriColorScheme.fromSeed({
    required Color seedColor,
    Color? floralAccent,
    Brightness brightness = Brightness.light,
    ShioriPaletteStyle style = ShioriPaletteStyle.botanical,
  }) {
    final bool isDark = brightness == Brightness.dark;
    final HSLColor seedHsl = HSLColor.fromColor(seedColor);
    final double baseHue = seedHsl.hue;
    final double floralHue = floralAccent != null
        ? HSLColor.fromColor(floralAccent).hue
        : (baseHue + 190.0) % 360.0;

    final double groundSaturation = switch (style) {
      ShioriPaletteStyle.botanical => isDark ? 0.16 : 0.22,
      ShioriPaletteStyle.illuminated => isDark ? 0.20 : 0.28,
      ShioriPaletteStyle.tintedVellum => isDark ? 0.30 : 0.36,
      ShioriPaletteStyle.monochromeInk => isDark ? 0.04 : 0.05,
    };

    final double accentSaturation = switch (style) {
      ShioriPaletteStyle.botanical =>
        seedHsl.saturation.clamp(0.28, 0.62),
      ShioriPaletteStyle.illuminated =>
        (seedHsl.saturation * 1.15).clamp(0.45, 0.78),
      ShioriPaletteStyle.tintedVellum =>
        seedHsl.saturation.clamp(0.26, 0.56),
      ShioriPaletteStyle.monochromeInk =>
        (seedHsl.saturation * 0.22).clamp(0.03, 0.16),
    };

    final double goldHue = style == ShioriPaletteStyle.monochromeInk
        ? baseHue
        : 43.0;
    final double goldSat = switch (style) {
      ShioriPaletteStyle.botanical => isDark ? 0.62 : 0.66,
      ShioriPaletteStyle.illuminated => isDark ? 0.74 : 0.78,
      ShioriPaletteStyle.tintedVellum => isDark ? 0.55 : 0.60,
      ShioriPaletteStyle.monochromeInk => 0.12,
    };

    final double floralSat = switch (style) {
      ShioriPaletteStyle.botanical => 0.36,
      ShioriPaletteStyle.illuminated => 0.54,
      ShioriPaletteStyle.tintedVellum => 0.32,
      ShioriPaletteStyle.monochromeInk => 0.08,
    };

    final double groundHue = style == ShioriPaletteStyle.tintedVellum
        ? baseHue
        : (style == ShioriPaletteStyle.monochromeInk ? baseHue : 46.0);

    final Color background = HSLColor.fromAHSL(
      1.0,
      isDark ? (style == ShioriPaletteStyle.botanical ? baseHue : groundHue) : groundHue,
      groundSaturation,
      isDark ? 0.08 : 0.93,
    ).toColor();
    final Color surface = HSLColor.fromAHSL(
      1.0,
      isDark ? (style == ShioriPaletteStyle.botanical ? baseHue : groundHue) : groundHue,
      groundSaturation * 0.9,
      isDark ? 0.12 : 0.97,
    ).toColor();
    final Color surfaceElevated = HSLColor.fromAHSL(
      1.0,
      isDark ? (style == ShioriPaletteStyle.botanical ? baseHue : groundHue) : groundHue,
      groundSaturation * 0.85,
      isDark ? 0.16 : 0.99,
    ).toColor();
    final Color surfaceAlcove = HSLColor.fromAHSL(
      1.0,
      isDark ? (style == ShioriPaletteStyle.botanical ? baseHue : groundHue) : groundHue,
      groundSaturation,
      isDark ? 0.055 : 0.88,
    ).toColor();

    final Color rawPrimary = HSLColor.fromAHSL(
      1.0,
      baseHue,
      accentSaturation,
      isDark ? 0.74 : 0.28,
    ).toColor();
    final Color primary = shioriEnsureContrast(
      rawPrimary,
      surface,
      minContrast: 4.5,
      preferLighter: isDark,
    );
    final Color onPrimary = shioriOnSolidColor(primary);
    final Color primaryContainer = HSLColor.fromAHSL(
      1.0,
      baseHue,
      accentSaturation * 0.45,
      isDark ? 0.19 : 0.87,
    ).toColor();
    final Color onPrimaryContainer = shioriEnsureContrast(
      primary,
      primaryContainer,
      minContrast: 4.5,
      preferLighter: isDark,
    );

    final Color gold = HSLColor.fromAHSL(
      1.0,
      goldHue,
      goldSat,
      isDark ? 0.60 : 0.47,
    ).toColor();
    final Color onGold = shioriOnSolidColor(gold);
    final Color goldContainer = HSLColor.fromAHSL(
      1.0,
      goldHue,
      goldSat * 0.52,
      isDark ? 0.18 : 0.88,
    ).toColor();

    final Color wisteria = floralAccent != null &&
            style != ShioriPaletteStyle.monochromeInk
        ? shioriEnsureContrast(
            floralAccent,
            surface,
            minContrast: isDark ? 4.5 : 3.0,
            preferLighter: isDark,
          )
        : HSLColor.fromAHSL(
            1.0,
            floralHue,
            floralSat,
            isDark ? 0.76 : 0.48,
          ).toColor();
    final Color onWisteria = shioriOnSolidColor(wisteria);
    final Color wisteriaContainer = HSLColor.fromAHSL(
      1.0,
      floralHue,
      floralSat * 0.65,
      isDark ? 0.19 : 0.90,
    ).toColor();

    final double leafHue = style == ShioriPaletteStyle.monochromeInk
        ? baseHue
        : 108.0;
    final double leafSat = style == ShioriPaletteStyle.monochromeInk
        ? 0.08
        : (style == ShioriPaletteStyle.illuminated ? 0.44 : 0.32);
    final Color leaf = HSLColor.fromAHSL(
      1.0,
      leafHue,
      leafSat,
      isDark ? 0.72 : 0.34,
    ).toColor();
    final Color onLeaf = shioriOnSolidColor(leaf);
    final Color leafContainer = HSLColor.fromAHSL(
      1.0,
      leafHue,
      leafSat * 0.65,
      isDark ? 0.18 : 0.88,
    ).toColor();

    final Color springBud = HSLColor.fromAHSL(
      1.0,
      style == ShioriPaletteStyle.monochromeInk ? baseHue : 116.0,
      style == ShioriPaletteStyle.monochromeInk ? 0.14 : 0.54,
      isDark ? 0.64 : 0.50,
    ).toColor();

    final Color error = isDark
        ? const Color(0xFFE68A96)
        : ShioriGardenTokens.berryRose;
    final Color onError = shioriOnSolidColor(error);
    final Color errorContainer = isDark
        ? const Color(0xFF3C1C22)
        : const Color(0xFFF5E1E4);
    final Color warning = isDark
        ? const Color(0xFFE6B55E)
        : ShioriGardenTokens.amberSap;
    final Color success = isDark
        ? const Color(0xFF83D47E)
        : ShioriGardenTokens.leaf;

    final Color rawInk = HSLColor.fromAHSL(
      1.0,
      baseHue,
      style == ShioriPaletteStyle.monochromeInk ? 0.05 : 0.22,
      isDark ? 0.92 : 0.16,
    ).toColor();
    Color ink = shioriEnsureContrast(
      rawInk,
      background,
      minContrast: 4.5,
      preferLighter: isDark,
    );
    ink = shioriEnsureContrast(
      ink,
      surface,
      minContrast: 4.5,
      preferLighter: isDark,
    );
    ink = shioriEnsureContrast(
      ink,
      surfaceAlcove,
      minContrast: 4.5,
      preferLighter: isDark,
    );

    final Color rawMuted = HSLColor.fromAHSL(
      1.0,
      baseHue,
      style == ShioriPaletteStyle.monochromeInk ? 0.05 : 0.16,
      isDark ? 0.72 : 0.34,
    ).toColor();
    Color inkMuted = shioriEnsureContrast(
      rawMuted,
      background,
      minContrast: 4.5,
      preferLighter: isDark,
    );
    inkMuted = shioriEnsureContrast(
      inkMuted,
      surface,
      minContrast: 4.5,
      preferLighter: isDark,
    );

    final Color rawSubtle = HSLColor.fromAHSL(
      1.0,
      baseHue,
      style == ShioriPaletteStyle.monochromeInk ? 0.04 : 0.12,
      isDark ? 0.58 : 0.44,
    ).toColor();
    Color inkSubtle = shioriEnsureContrast(
      rawSubtle,
      background,
      minContrast: 3.5,
      preferLighter: isDark,
    );
    inkSubtle = shioriEnsureContrast(
      inkSubtle,
      surface,
      minContrast: 3.5,
      preferLighter: isDark,
    );

    final double auraScale = switch (style) {
      ShioriPaletteStyle.botanical => 1.0,
      ShioriPaletteStyle.illuminated => 1.25,
      ShioriPaletteStyle.tintedVellum => 0.95,
      ShioriPaletteStyle.monochromeInk => 0.45,
    };

    return ShioriColorScheme(
      brightness: brightness,
      name: 'Seed (${style.name})',
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      gold: gold,
      onGold: onGold,
      goldContainer: goldContainer,
      wisteria: wisteria,
      onWisteria: onWisteria,
      wisteriaContainer: wisteriaContainer,
      leaf: leaf,
      onLeaf: onLeaf,
      leafContainer: leafContainer,
      springBud: springBud,
      error: error,
      onError: onError,
      errorContainer: errorContainer,
      warning: warning,
      success: success,
      background: background,
      surface: surface,
      surfaceElevated: surfaceElevated,
      surfaceAlcove: surfaceAlcove,
      surfaceTranslucent: surface.withValues(alpha: isDark ? 0.80 : 0.78),
      ink: ink,
      inkMuted: inkMuted,
      inkSubtle: inkSubtle,
      borderGold: gold.withValues(alpha: isDark ? 0.34 : 0.35),
      borderGoldHover: gold.withValues(alpha: 0.68),
      borderVine: leaf.withValues(alpha: 0.30),
      auraForest: primary.withValues(alpha: (0.20 * auraScale).clamp(0.0, 0.45)),
      auraGold: gold.withValues(alpha: (0.36 * auraScale).clamp(0.0, 0.55)),
      auraWisteria:
          wisteria.withValues(alpha: (0.24 * auraScale).clamp(0.0, 0.45)),
      scrim: ShioriGardenTokens.absintheNight
          .withValues(alpha: isDark ? 0.66 : 0.45),
    );
  }

  final Brightness brightness;
  final String name;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color gold;
  final Color onGold;
  final Color goldContainer;
  final Color wisteria;
  final Color onWisteria;
  final Color wisteriaContainer;
  final Color leaf;
  final Color onLeaf;
  final Color leafContainer;
  final Color springBud;
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color warning;
  final Color success;
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceAlcove;
  final Color surfaceTranslucent;
  final Color ink;
  final Color inkMuted;
  final Color inkSubtle;
  final Color borderGold;
  final Color borderGoldHover;
  final Color borderVine;
  final Color auraForest;
  final Color auraGold;
  final Color auraWisteria;
  final Color scrim;

  /// Whether this palette targets a dark moonlight conservatory canvas.
  bool get isDark => brightness == Brightness.dark;

  ShioriColorScheme copyWith({
    Brightness? brightness,
    String? name,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? gold,
    Color? onGold,
    Color? goldContainer,
    Color? wisteria,
    Color? onWisteria,
    Color? wisteriaContainer,
    Color? leaf,
    Color? onLeaf,
    Color? leafContainer,
    Color? springBud,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? warning,
    Color? success,
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceAlcove,
    Color? surfaceTranslucent,
    Color? ink,
    Color? inkMuted,
    Color? inkSubtle,
    Color? borderGold,
    Color? borderGoldHover,
    Color? borderVine,
    Color? auraForest,
    Color? auraGold,
    Color? auraWisteria,
    Color? scrim,
  }) {
    return ShioriColorScheme(
      brightness: brightness ?? this.brightness,
      name: name ?? this.name,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      gold: gold ?? this.gold,
      onGold: onGold ?? this.onGold,
      goldContainer: goldContainer ?? this.goldContainer,
      wisteria: wisteria ?? this.wisteria,
      onWisteria: onWisteria ?? this.onWisteria,
      wisteriaContainer: wisteriaContainer ?? this.wisteriaContainer,
      leaf: leaf ?? this.leaf,
      onLeaf: onLeaf ?? this.onLeaf,
      leafContainer: leafContainer ?? this.leafContainer,
      springBud: springBud ?? this.springBud,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      errorContainer: errorContainer ?? this.errorContainer,
      warning: warning ?? this.warning,
      success: success ?? this.success,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceAlcove: surfaceAlcove ?? this.surfaceAlcove,
      surfaceTranslucent: surfaceTranslucent ?? this.surfaceTranslucent,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkSubtle: inkSubtle ?? this.inkSubtle,
      borderGold: borderGold ?? this.borderGold,
      borderGoldHover: borderGoldHover ?? this.borderGoldHover,
      borderVine: borderVine ?? this.borderVine,
      auraForest: auraForest ?? this.auraForest,
      auraGold: auraGold ?? this.auraGold,
      auraWisteria: auraWisteria ?? this.auraWisteria,
      scrim: scrim ?? this.scrim,
    );
  }

  /// Linearly interpolates between two color schemes.
  static ShioriColorScheme lerp(
    ShioriColorScheme a,
    ShioriColorScheme b,
    double t,
  ) {
    if (identical(a, b) || t == 0.0) return a;
    if (t == 1.0) return b;
    Color l(Color ca, Color cb) => Color.lerp(ca, cb, t) ?? (t < 0.5 ? ca : cb);

    return ShioriColorScheme(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      name: t < 0.5 ? a.name : b.name,
      primary: l(a.primary, b.primary),
      onPrimary: l(a.onPrimary, b.onPrimary),
      primaryContainer: l(a.primaryContainer, b.primaryContainer),
      onPrimaryContainer: l(a.onPrimaryContainer, b.onPrimaryContainer),
      gold: l(a.gold, b.gold),
      onGold: l(a.onGold, b.onGold),
      goldContainer: l(a.goldContainer, b.goldContainer),
      wisteria: l(a.wisteria, b.wisteria),
      onWisteria: l(a.onWisteria, b.onWisteria),
      wisteriaContainer: l(a.wisteriaContainer, b.wisteriaContainer),
      leaf: l(a.leaf, b.leaf),
      onLeaf: l(a.onLeaf, b.onLeaf),
      leafContainer: l(a.leafContainer, b.leafContainer),
      springBud: l(a.springBud, b.springBud),
      error: l(a.error, b.error),
      onError: l(a.onError, b.onError),
      errorContainer: l(a.errorContainer, b.errorContainer),
      warning: l(a.warning, b.warning),
      success: l(a.success, b.success),
      background: l(a.background, b.background),
      surface: l(a.surface, b.surface),
      surfaceElevated: l(a.surfaceElevated, b.surfaceElevated),
      surfaceAlcove: l(a.surfaceAlcove, b.surfaceAlcove),
      surfaceTranslucent: l(a.surfaceTranslucent, b.surfaceTranslucent),
      ink: l(a.ink, b.ink),
      inkMuted: l(a.inkMuted, b.inkMuted),
      inkSubtle: l(a.inkSubtle, b.inkSubtle),
      borderGold: l(a.borderGold, b.borderGold),
      borderGoldHover: l(a.borderGoldHover, b.borderGoldHover),
      borderVine: l(a.borderVine, b.borderVine),
      auraForest: l(a.auraForest, b.auraForest),
      auraGold: l(a.auraGold, b.auraGold),
      auraWisteria: l(a.auraWisteria, b.auraWisteria),
      scrim: l(a.scrim, b.scrim),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShioriColorScheme &&
        other.brightness == brightness &&
        other.name == name &&
        other.primary == primary &&
        other.onPrimary == onPrimary &&
        other.primaryContainer == primaryContainer &&
        other.onPrimaryContainer == onPrimaryContainer &&
        other.gold == gold &&
        other.onGold == onGold &&
        other.goldContainer == goldContainer &&
        other.wisteria == wisteria &&
        other.onWisteria == onWisteria &&
        other.wisteriaContainer == wisteriaContainer &&
        other.leaf == leaf &&
        other.onLeaf == onLeaf &&
        other.leafContainer == leafContainer &&
        other.springBud == springBud &&
        other.error == error &&
        other.onError == onError &&
        other.errorContainer == errorContainer &&
        other.warning == warning &&
        other.success == success &&
        other.background == background &&
        other.surface == surface &&
        other.surfaceElevated == surfaceElevated &&
        other.surfaceAlcove == surfaceAlcove &&
        other.surfaceTranslucent == surfaceTranslucent &&
        other.ink == ink &&
        other.inkMuted == inkMuted &&
        other.inkSubtle == inkSubtle &&
        other.borderGold == borderGold &&
        other.borderGoldHover == borderGoldHover &&
        other.borderVine == borderVine &&
        other.auraForest == auraForest &&
        other.auraGold == auraGold &&
        other.auraWisteria == auraWisteria &&
        other.scrim == scrim;
  }

  @override
  int get hashCode => Object.hashAll(<Object>[
    brightness,
    name,
    primary,
    onPrimary,
    primaryContainer,
    onPrimaryContainer,
    gold,
    onGold,
    goldContainer,
    wisteria,
    onWisteria,
    wisteriaContainer,
    leaf,
    onLeaf,
    leafContainer,
    springBud,
    error,
    onError,
    errorContainer,
    warning,
    success,
    background,
    surface,
    surfaceElevated,
    surfaceAlcove,
    surfaceTranslucent,
    ink,
    inkMuted,
    inkSubtle,
    borderGold,
    borderGoldHover,
    borderVine,
    auraForest,
    auraGold,
    auraWisteria,
    scrim,
  ]);
}
