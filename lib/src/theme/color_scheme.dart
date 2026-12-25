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

  /// Restrained celadon & gallery-stone palette (青瓷 · Celadon).
  factory ShioriColorScheme.muchaGarden({
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      return ShioriColorScheme(
        brightness: Brightness.dark,
        name: 'Mucha Garden',
        primary: const Color(0xFF4AE3B5),
        onPrimary: const Color(0xFF042117),
        primaryContainer: const Color(0xFF132B23),
        onPrimaryContainer: const Color(0xFF7CECC9),
        gold: const Color(0xFFD8C3A5),
        onGold: const Color(0xFF1C160D),
        goldContainer: const Color(0xFF24211B),
        wisteria: const Color(0xFF88B3C8),
        onWisteria: const Color(0xFF091B24),
        wisteriaContainer: const Color(0xFF172329),
        leaf: const Color(0xFF68C7AA),
        onLeaf: const Color(0xFF052118),
        leafContainer: const Color(0xFF142822),
        springBud: const Color(0xFF4AE3B5),
        error: const Color(0xFFEB7B89),
        onError: const Color(0xFF29080E),
        errorContainer: const Color(0xFF32181E),
        warning: const Color(0xFFD8C3A5),
        success: const Color(0xFF4AE3B5),
        background: const Color(0xFF0E1110),
        surface: const Color(0xFF151A18),
        surfaceElevated: const Color(0xFF1D2421),
        surfaceAlcove: const Color(0xFF0A0D0C),
        surfaceTranslucent: const Color(0xFF151A18).withValues(alpha: 0.82),
        ink: const Color(0xFFF2F5F4),
        inkMuted: const Color(0xFF96A39E),
        inkSubtle: const Color(0xFF6F7D78),
        borderGold: const Color(0xFFFFFFFF).withValues(alpha: 0.075),
        borderGoldHover: const Color(0xFF4AE3B5).withValues(alpha: 0.45),
        borderVine: const Color(0xFF4AE3B5).withValues(alpha: 0.20),
        auraForest: const Color(0xFF000000).withValues(alpha: 0.32),
        auraGold: const Color(0xFF4AE3B5).withValues(alpha: 0.22),
        auraWisteria: const Color(0xFF88B3C8).withValues(alpha: 0.16),
        scrim: const Color(0xFF050706).withValues(alpha: 0.62),
      );
    }

    return ShioriColorScheme(
      brightness: Brightness.light,
      name: 'Mucha Garden',
      primary: const Color(0xFF166E52),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFE2F3EC),
      onPrimaryContainer: const Color(0xFF0D4A36),
      gold: const Color(0xFFB59263),
      onGold: const Color(0xFF171005),
      goldContainer: const Color(0xFFF6EFE4),
      wisteria: const Color(0xFF52728C),
      onWisteria: const Color(0xFFFFFFFF),
      wisteriaContainer: const Color(0xFFECF1F5),
      // Nudged from #2E8568 (4.496:1) to #2D8467 (4.557:1) so white onLeaf passes WCAG AA.
      leaf: const Color(0xFF2D8467),
      onLeaf: const Color(0xFFFFFFFF),
      leafContainer: const Color(0xFFE6F4EE),
      springBud: const Color(0xFF1F8060),
      error: const Color(0xFFC83349),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFFBEBEF),
      warning: const Color(0xFFA86A1E),
      success: const Color(0xFF166E52),
      background: const Color(0xFFF7F8F7),
      surface: const Color(0xFFFFFFFF),
      surfaceElevated: const Color(0xFFFFFFFF),
      surfaceAlcove: const Color(0xFFEFF2F0),
      surfaceTranslucent: const Color(0xFFFFFFFF).withValues(alpha: 0.84),
      ink: const Color(0xFF131917),
      inkMuted: const Color(0xFF55635D),
      inkSubtle: const Color(0xFF6B7A73),
      borderGold: const Color(0xFF10241D).withValues(alpha: 0.08),
      borderGoldHover: const Color(0xFF166E52).withValues(alpha: 0.38),
      borderVine: const Color(0xFF166E52).withValues(alpha: 0.20),
      auraForest: const Color(0xFF0D1F18).withValues(alpha: 0.05),
      auraGold: const Color(0xFF166E52).withValues(alpha: 0.18),
      auraWisteria: const Color(0xFF52728C).withValues(alpha: 0.14),
      scrim: const Color(0xFF0E1512).withValues(alpha: 0.34),
    );
  }

  /// Harmonious celadon alias for [ShioriColorScheme.muchaGarden] (青瓷 · Celadon).
  factory ShioriColorScheme.verdantSpring({
    Brightness brightness = Brightness.light,
  }) => ShioriColorScheme.muchaGarden(brightness: brightness);

  /// Moonlit iris & hushed slate palette (月鸢 · Moonlit Iris).
  factory ShioriColorScheme.twilightWisteria({
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      return ShioriColorScheme(
        brightness: Brightness.dark,
        name: 'Twilight Wisteria',
        primary: const Color(0xFF9B8CFF),
        onPrimary: const Color(0xFF0E0A24),
        primaryContainer: const Color(0xFF201D3A),
        onPrimaryContainer: const Color(0xFFC9C0FF),
        gold: const Color(0xFFDAC5A6),
        onGold: const Color(0xFF1B150B),
        goldContainer: const Color(0xFF25221C),
        wisteria: const Color(0xFFC2BAFF),
        onWisteria: const Color(0xFF14102E),
        wisteriaContainer: const Color(0xFF232038),
        leaf: const Color(0xFF7EB8AD),
        onLeaf: const Color(0xFF09201C),
        leafContainer: const Color(0xFF162624),
        springBud: const Color(0xFF9B8CFF),
        error: const Color(0xFFEB7B89),
        onError: const Color(0xFF29080E),
        errorContainer: const Color(0xFF32181E),
        warning: const Color(0xFFDAC5A6),
        success: const Color(0xFF7EB8AD),
        background: const Color(0xFF0E0F15),
        surface: const Color(0xFF161821),
        surfaceElevated: const Color(0xFF1E212E),
        surfaceAlcove: const Color(0xFF0A0B10),
        surfaceTranslucent: const Color(0xFF161821).withValues(alpha: 0.82),
        ink: const Color(0xFFF3F4F8),
        inkMuted: const Color(0xFF9A9CB0),
        inkSubtle: const Color(0xFF707287),
        borderGold: const Color(0xFFFFFFFF).withValues(alpha: 0.075),
        borderGoldHover: const Color(0xFF9B8CFF).withValues(alpha: 0.46),
        borderVine: const Color(0xFF9B8CFF).withValues(alpha: 0.20),
        auraForest: const Color(0xFF000000).withValues(alpha: 0.34),
        auraGold: const Color(0xFF9B8CFF).withValues(alpha: 0.24),
        auraWisteria: const Color(0xFFC2BAFF).withValues(alpha: 0.16),
        scrim: const Color(0xFF05050A).withValues(alpha: 0.62),
      );
    }

    return ShioriColorScheme(
      brightness: Brightness.light,
      name: 'Twilight Wisteria',
      primary: const Color(0xFF584CE6),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFECEAFF),
      onPrimaryContainer: const Color(0xFF362BA8),
      gold: const Color(0xFFB89872),
      onGold: const Color(0xFF171108),
      goldContainer: const Color(0xFFF6F0E7),
      wisteria: const Color(0xFF6C62C9),
      onWisteria: const Color(0xFFFFFFFF),
      wisteriaContainer: const Color(0xFFF0EEFA),
      leaf: const Color(0xFF457F78),
      onLeaf: const Color(0xFFFFFFFF),
      leafContainer: const Color(0xFFE6F2F0),
      springBud: const Color(0xFF584CE6),
      error: const Color(0xFFC83349),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFFBEBEF),
      warning: const Color(0xFFA86A1E),
      success: const Color(0xFF457F78),
      background: const Color(0xFFF7F7FA),
      surface: const Color(0xFFFFFFFF),
      surfaceElevated: const Color(0xFFFFFFFF),
      surfaceAlcove: const Color(0xFFF0F0F6),
      surfaceTranslucent: const Color(0xFFFFFFFF).withValues(alpha: 0.84),
      ink: const Color(0xFF14141F),
      inkMuted: const Color(0xFF58586E),
      inkSubtle: const Color(0xFF6F6F86),
      borderGold: const Color(0xFF161430).withValues(alpha: 0.08),
      borderGoldHover: const Color(0xFF584CE6).withValues(alpha: 0.38),
      borderVine: const Color(0xFF584CE6).withValues(alpha: 0.20),
      auraForest: const Color(0xFF141226).withValues(alpha: 0.05),
      auraGold: const Color(0xFF584CE6).withValues(alpha: 0.18),
      auraWisteria: const Color(0xFF7C72D6).withValues(alpha: 0.14),
      scrim: const Color(0xFF0D0D17).withValues(alpha: 0.34),
    );
  }

  /// Harmonious moonlit iris alias for [ShioriColorScheme.twilightWisteria] (月鸢 · Moonlit Iris).
  factory ShioriColorScheme.irisSakura({
    Brightness brightness = Brightness.light,
  }) => ShioriColorScheme.twilightWisteria(brightness: brightness);

  /// Fjord glass cyan & quiet harbor-slate palette (晴海 · Fjord Glass).
  factory ShioriColorScheme.tiffanyPeacock({
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      return ShioriColorScheme(
        brightness: Brightness.dark,
        name: 'Tiffany Peacock',
        primary: const Color(0xFF52C7F2),
        onPrimary: const Color(0xFF041D29),
        primaryContainer: const Color(0xFF122938),
        onPrimaryContainer: const Color(0xFF8CDCF9),
        gold: const Color(0xFFD8C4A4),
        onGold: const Color(0xFF1C160C),
        goldContainer: const Color(0xFF24211C),
        wisteria: const Color(0xFF8DB2E8),
        onWisteria: const Color(0xFF0B192E),
        wisteriaContainer: const Color(0xFF182230),
        leaf: const Color(0xFF68C7C2),
        onLeaf: const Color(0xFF062120),
        leafContainer: const Color(0xFF132727),
        springBud: const Color(0xFF52C7F2),
        error: const Color(0xFFEB7B89),
        onError: const Color(0xFF29080E),
        errorContainer: const Color(0xFF32181E),
        warning: const Color(0xFFD8C4A4),
        success: const Color(0xFF68C7C2),
        background: const Color(0xFF0D1116),
        surface: const Color(0xFF141A22),
        surfaceElevated: const Color(0xFF1C2430),
        surfaceAlcove: const Color(0xFF090C10),
        surfaceTranslucent: const Color(0xFF141A22).withValues(alpha: 0.82),
        ink: const Color(0xFFF1F5F9),
        inkMuted: const Color(0xFF95A4B3),
        inkSubtle: const Color(0xFF6F7F8E),
        borderGold: const Color(0xFFFFFFFF).withValues(alpha: 0.075),
        borderGoldHover: const Color(0xFF52C7F2).withValues(alpha: 0.46),
        borderVine: const Color(0xFF52C7F2).withValues(alpha: 0.20),
        auraForest: const Color(0xFF000000).withValues(alpha: 0.34),
        auraGold: const Color(0xFF52C7F2).withValues(alpha: 0.22),
        auraWisteria: const Color(0xFF8DB2E8).withValues(alpha: 0.16),
        scrim: const Color(0xFF04070B).withValues(alpha: 0.62),
      );
    }

    return ShioriColorScheme(
      brightness: Brightness.light,
      name: 'Tiffany Peacock',
      primary: const Color(0xFF0D728C),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFE0F2F7),
      onPrimaryContainer: const Color(0xFF074C5E),
      gold: const Color(0xFFB89A72),
      onGold: const Color(0xFF171108),
      goldContainer: const Color(0xFFF6F0E7),
      wisteria: const Color(0xFF4E6E9E),
      onWisteria: const Color(0xFFFFFFFF),
      wisteriaContainer: const Color(0xFFEBF0F7),
      leaf: const Color(0xFF22807A),
      onLeaf: const Color(0xFFFFFFFF),
      leafContainer: const Color(0xFFE3F3F1),
      springBud: const Color(0xFF0D728C),
      error: const Color(0xFFC83349),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFFBEBEF),
      warning: const Color(0xFFA86A1E),
      success: const Color(0xFF22807A),
      background: const Color(0xFFF6F8FA),
      surface: const Color(0xFFFFFFFF),
      surfaceElevated: const Color(0xFFFFFFFF),
      surfaceAlcove: const Color(0xFFEEF2F6),
      surfaceTranslucent: const Color(0xFFFFFFFF).withValues(alpha: 0.84),
      ink: const Color(0xFF111820),
      inkMuted: const Color(0xFF536270),
      inkSubtle: const Color(0xFF6B7B8A),
      borderGold: const Color(0xFF0E2230).withValues(alpha: 0.08),
      borderGoldHover: const Color(0xFF0D728C).withValues(alpha: 0.38),
      borderVine: const Color(0xFF0D728C).withValues(alpha: 0.20),
      auraForest: const Color(0xFF0C1A26).withValues(alpha: 0.05),
      auraGold: const Color(0xFF0D728C).withValues(alpha: 0.18),
      auraWisteria: const Color(0xFF4E6E9E).withValues(alpha: 0.14),
      scrim: const Color(0xFF0A141D).withValues(alpha: 0.34),
    );
  }

  /// Harmonious fjord glass alias for [ShioriColorScheme.tiffanyPeacock] (晴海 · Fjord Glass).
  factory ShioriColorScheme.lagoonCrystal({
    Brightness brightness = Brightness.light,
  }) => ShioriColorScheme.tiffanyPeacock(brightness: brightness);

  /// Cashmere rose & warm mineral-stone palette (山茶 · Cashmere Rose).
  factory ShioriColorScheme.autumnSarah({
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      return ShioriColorScheme(
        brightness: Brightness.dark,
        name: 'Autumn Sarah',
        primary: const Color(0xFFF0829B),
        onPrimary: const Color(0xFF260710),
        primaryContainer: const Color(0xFF331820),
        onPrimaryContainer: const Color(0xFFF7B2C1),
        gold: const Color(0xFFE0C7A8),
        onGold: const Color(0xFF1E160B),
        goldContainer: const Color(0xFF27221D),
        wisteria: const Color(0xFFCCA3B5),
        onWisteria: const Color(0xFF24101A),
        wisteriaContainer: const Color(0xFF2B1F25),
        leaf: const Color(0xFF84B5A4),
        onLeaf: const Color(0xFF092119),
        leafContainer: const Color(0xFF182722),
        springBud: const Color(0xFFF0829B),
        error: const Color(0xFFF490A4),
        onError: const Color(0xFF2B0710),
        errorContainer: const Color(0xFF361820),
        warning: const Color(0xFFE0C7A8),
        success: const Color(0xFF84B5A4),
        background: const Color(0xFF110F12),
        surface: const Color(0xFF19161B),
        surfaceElevated: const Color(0xFF221E25),
        surfaceAlcove: const Color(0xFF0C0A0D),
        surfaceTranslucent: const Color(0xFF19161B).withValues(alpha: 0.82),
        ink: const Color(0xFFF6F2F4),
        inkMuted: const Color(0xFFA89CA2),
        inkSubtle: const Color(0xFF7E7177),
        borderGold: const Color(0xFFFFFFFF).withValues(alpha: 0.075),
        borderGoldHover: const Color(0xFFF0829B).withValues(alpha: 0.46),
        borderVine: const Color(0xFFF0829B).withValues(alpha: 0.20),
        auraForest: const Color(0xFF000000).withValues(alpha: 0.34),
        auraGold: const Color(0xFFF0829B).withValues(alpha: 0.22),
        auraWisteria: const Color(0xFFCCA3B5).withValues(alpha: 0.16),
        scrim: const Color(0xFF060407).withValues(alpha: 0.62),
      );
    }

    return ShioriColorScheme(
      brightness: Brightness.light,
      name: 'Autumn Sarah',
      primary: const Color(0xFFB83B59),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFFCE8ED),
      onPrimaryContainer: const Color(0xFF7D1D35),
      gold: const Color(0xFFBC9670),
      onGold: const Color(0xFF181108),
      goldContainer: const Color(0xFFF7EFE7),
      wisteria: const Color(0xFF8F5B72),
      onWisteria: const Color(0xFFFFFFFF),
      wisteriaContainer: const Color(0xFFF4ECEF),
      leaf: const Color(0xFF4B7D6D),
      onLeaf: const Color(0xFFFFFFFF),
      leafContainer: const Color(0xFFE6F1ED),
      springBud: const Color(0xFFB83B59),
      error: const Color(0xFFA82339),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFFBEBEF),
      warning: const Color(0xFFA86A1E),
      success: const Color(0xFF4B7D6D),
      background: const Color(0xFFF9F7F8),
      surface: const Color(0xFFFFFFFF),
      surfaceElevated: const Color(0xFFFFFFFF),
      surfaceAlcove: const Color(0xFFF3EEEF),
      surfaceTranslucent: const Color(0xFFFFFFFF).withValues(alpha: 0.84),
      ink: const Color(0xFF1B1517),
      inkMuted: const Color(0xFF625459),
      inkSubtle: const Color(0xFF79696F),
      borderGold: const Color(0xFF2B121A).withValues(alpha: 0.08),
      borderGoldHover: const Color(0xFFB83B59).withValues(alpha: 0.38),
      borderVine: const Color(0xFFB83B59).withValues(alpha: 0.20),
      auraForest: const Color(0xFF240F16).withValues(alpha: 0.05),
      auraGold: const Color(0xFFB83B59).withValues(alpha: 0.18),
      auraWisteria: const Color(0xFF946278).withValues(alpha: 0.14),
      scrim: const Color(0xFF180E12).withValues(alpha: 0.34),
    );
  }

  /// Harmonious cashmere rose alias for [ShioriColorScheme.autumnSarah] (山茶 · Cashmere Rose).
  factory ShioriColorScheme.camelliaRose({
    Brightness brightness = Brightness.light,
  }) => ShioriColorScheme.autumnSarah(brightness: brightness);

  /// Derives a complete, contrast-checked harmonious 85/12/3 scheme from [seedColor].
  factory ShioriColorScheme.fromSeed({
    required Color seedColor,
    Color? floralAccent,
    Brightness brightness = Brightness.light,
    ShioriPaletteStyle style = ShioriPaletteStyle.botanical,
  }) {
    Color ensureOn(Color background) {
      final Color candidate = shioriOnSolidColor(background);
      return shioriEnsureContrast(
        candidate,
        background,
        minContrast: 4.5,
        preferLighter: candidate.computeLuminance() > 0.5,
      );
    }

    final bool isDark = brightness == Brightness.dark;
    final HSLColor seedHsl = HSLColor.fromColor(seedColor);
    final double baseHue = seedHsl.hue;
    final double floralHue = floralAccent != null
        ? HSLColor.fromColor(floralAccent).hue
        : (baseHue + 28.0) % 360.0;

    final double groundSaturation = switch (style) {
      ShioriPaletteStyle.botanical => isDark ? 0.035 : 0.025,
      ShioriPaletteStyle.illuminated => isDark ? 0.04 : 0.03,
      ShioriPaletteStyle.tintedVellum => isDark ? 0.10 : 0.08,
      ShioriPaletteStyle.monochromeInk => isDark ? 0.02 : 0.015,
    };

    final double accentSaturation = switch (style) {
      ShioriPaletteStyle.botanical => seedHsl.saturation.clamp(0.45, 0.68),
      ShioriPaletteStyle.illuminated =>
        (seedHsl.saturation * 1.1).clamp(0.56, 0.78),
      ShioriPaletteStyle.tintedVellum => seedHsl.saturation.clamp(0.38, 0.60),
      ShioriPaletteStyle.monochromeInk =>
        (seedHsl.saturation * 0.14).clamp(0.02, 0.12),
    };

    final double goldHue = style == ShioriPaletteStyle.monochromeInk
        ? baseHue
        : (isDark ? 36.0 : 34.0);
    final double goldSat = switch (style) {
      ShioriPaletteStyle.botanical => isDark ? 0.30 : 0.32,
      ShioriPaletteStyle.illuminated => 0.32,
      ShioriPaletteStyle.tintedVellum => isDark ? 0.28 : 0.30,
      ShioriPaletteStyle.monochromeInk => 0.26,
    };

    final double floralSat = switch (style) {
      ShioriPaletteStyle.botanical => isDark ? 0.32 : 0.28,
      ShioriPaletteStyle.illuminated => isDark ? 0.42 : 0.38,
      ShioriPaletteStyle.tintedVellum => isDark ? 0.28 : 0.24,
      ShioriPaletteStyle.monochromeInk => 0.08,
    };

    final Color background = HSLColor.fromAHSL(
      1.0,
      baseHue,
      groundSaturation,
      isDark ? 0.065 : 0.972,
    ).toColor();
    final Color surface = isDark
        ? HSLColor.fromAHSL(
            1.0,
            baseHue,
            groundSaturation,
            0.096,
          ).toColor()
        : ShioriGardenTokens.pureWhite;
    final Color surfaceElevated = isDark
        ? HSLColor.fromAHSL(
            1.0,
            baseHue,
            groundSaturation,
            0.130,
          ).toColor()
        : ShioriGardenTokens.pureWhite;
    final Color surfaceAlcove = HSLColor.fromAHSL(
      1.0,
      baseHue,
      isDark
          ? groundSaturation
          : (groundSaturation * 1.12).clamp(0.0, 0.12),
      isDark ? 0.048 : 0.94,
    ).toColor();

    final Color rawPrimary = HSLColor.fromAHSL(
      1.0,
      baseHue,
      accentSaturation,
      isDark ? 0.68 : 0.36,
    ).toColor();
    final Color primary = shioriEnsureContrast(
      rawPrimary,
      surface,
      minContrast: 4.5,
      preferLighter: isDark,
    );
    final Color onPrimary = ensureOn(primary);
    final Color primaryContainer = HSLColor.fromAHSL(
      1.0,
      baseHue,
      (accentSaturation * 0.45).clamp(0.0, 0.48),
      isDark ? 0.14 : 0.93,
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
      isDark ? 0.75 : 0.55,
    ).toColor();
    final Color onGold = ensureOn(gold);
    final Color goldContainer = HSLColor.fromAHSL(
      1.0,
      goldHue,
      isDark ? 0.14 : 0.36,
      isDark ? 0.13 : 0.93,
    ).toColor();

    final Color wisteria = floralAccent != null &&
            style != ShioriPaletteStyle.monochromeInk
        ? shioriEnsureContrast(
            HSLColor.fromColor(floralAccent)
                .withSaturation(floralSat)
                .toColor(),
            surface,
            minContrast: isDark ? 4.5 : 3.2,
            preferLighter: isDark,
          )
        : HSLColor.fromAHSL(
            1.0,
            floralHue,
            floralSat,
            isDark ? 0.72 : 0.46,
          ).toColor();
    final Color onWisteria = ensureOn(wisteria);
    final Color wisteriaContainer = HSLColor.fromAHSL(
      1.0,
      floralHue,
      isDark ? (floralSat * 0.55).clamp(0.0, 0.28) : (floralSat * 0.90).clamp(0.0, 0.38),
      isDark ? 0.15 : 0.94,
    ).toColor();

    final double leafHue = style == ShioriPaletteStyle.monochromeInk
        ? baseHue
        : (baseHue - 18.0 + 360.0) % 360.0;
    final double leafSat = style == ShioriPaletteStyle.monochromeInk
        ? 0.08
        : (style == ShioriPaletteStyle.illuminated ? 0.40 : 0.32);
    final Color leaf = HSLColor.fromAHSL(
      1.0,
      leafHue,
      leafSat,
      isDark ? 0.65 : 0.36,
    ).toColor();
    final Color onLeaf = ensureOn(leaf);
    final Color leafContainer = HSLColor.fromAHSL(
      1.0,
      leafHue,
      isDark ? (leafSat * 0.55).clamp(0.0, 0.26) : (leafSat * 0.85).clamp(0.0, 0.36),
      isDark ? 0.14 : 0.93,
    ).toColor();

    final Color springBud = HSLColor.fromAHSL(
      1.0,
      baseHue,
      style == ShioriPaletteStyle.monochromeInk
          ? 0.10
          : (isDark ? 0.52 : 0.48),
      isDark ? 0.62 : 0.38,
    ).toColor();

    final Color error = isDark
        ? ShioriGardenTokens.roseErrorGlow
        : ShioriGardenTokens.crimsonError;
    final Color onError = ensureOn(error);
    final Color errorContainer = isDark
        ? const Color(0xFF32181E)
        : const Color(0xFFFBEBEF);
    final Color warning = isDark
        ? ShioriGardenTokens.champagneGold
        : ShioriGardenTokens.amberSap;
    final Color success = isDark
        ? ShioriGardenTokens.emeraldGlow
        : ShioriGardenTokens.emerald;

    final Color rawInk = HSLColor.fromAHSL(
      1.0,
      baseHue,
      style == ShioriPaletteStyle.monochromeInk ? 0.02 : (isDark ? 0.08 : 0.10),
      isDark ? 0.95 : 0.09,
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
      style == ShioriPaletteStyle.monochromeInk ? 0.02 : 0.07,
      isDark ? 0.65 : 0.38,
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
      style == ShioriPaletteStyle.monochromeInk ? 0.02 : 0.06,
      isDark ? 0.50 : 0.47,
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
      ShioriPaletteStyle.illuminated => 1.18,
      ShioriPaletteStyle.tintedVellum => 0.92,
      ShioriPaletteStyle.monochromeInk => 0.40,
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
      surfaceTranslucent: surface.withValues(alpha: isDark ? 0.82 : 0.84),
      ink: ink,
      inkMuted: inkMuted,
      inkSubtle: inkSubtle,
      borderGold: (isDark ? ShioriGardenTokens.pureWhite : ink)
          .withValues(alpha: isDark ? 0.075 : 0.08),
      borderGoldHover: primary.withValues(alpha: isDark ? 0.45 : 0.38),
      borderVine: primary.withValues(alpha: 0.20),
      auraForest: isDark
          ? const Color(0xFF000000).withValues(alpha: 0.34)
          : ink.withValues(alpha: 0.05),
      auraGold: primary.withValues(
        alpha: ((isDark ? 0.22 : 0.18) * auraScale).clamp(0.0, 0.40),
      ),
      auraWisteria: wisteria.withValues(
        alpha: ((isDark ? 0.16 : 0.14) * auraScale).clamp(0.0, 0.36),
      ),
      scrim: (isDark ? const Color(0xFF050608) : ink)
          .withValues(alpha: isDark ? 0.62 : 0.34),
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
