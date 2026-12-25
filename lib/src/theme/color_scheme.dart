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

  /// Crisp snow-alabaster & emerald spring palette (清露新芽).
  factory ShioriColorScheme.muchaGarden({
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      return ShioriColorScheme(
        brightness: Brightness.dark,
        name: 'Mucha Garden',
        primary: const Color(0xFF34D399),
        onPrimary: const Color(0xFF032217),
        primaryContainer: const Color(0xFF112F27),
        onPrimaryContainer: const Color(0xFF6EE7B7),
        gold: const Color(0xFFFBBF24),
        onGold: const Color(0xFF1B1302),
        goldContainer: const Color(0xFF232017),
        wisteria: const Color(0xFFA78BFA),
        onWisteria: const Color(0xFF120C29),
        wisteriaContainer: const Color(0xFF211D3A),
        leaf: const Color(0xFF2DD4BF),
        onLeaf: const Color(0xFF04211E),
        leafContainer: const Color(0xFF112D2B),
        springBud: const Color(0xFF4ADE80),
        error: const Color(0xFFFB7185),
        onError: const Color(0xFF29060D),
        errorContainer: const Color(0xFF361520),
        warning: const Color(0xFFFBBF24),
        success: const Color(0xFF34D399),
        background: const Color(0xFF0A0E13),
        surface: const Color(0xFF121820),
        surfaceElevated: const Color(0xFF19222D),
        surfaceAlcove: const Color(0xFF070A0E),
        surfaceTranslucent: const Color(0xFF121820).withValues(alpha: 0.78),
        ink: const Color(0xFFF2F7F5),
        inkMuted: const Color(0xFF95A8A1),
        inkSubtle: const Color(0xFF738780),
        borderGold: const Color(0xFFE6F4EE).withValues(alpha: 0.09),
        borderGoldHover: const Color(0xFF34D399).withValues(alpha: 0.48),
        borderVine: const Color(0xFF34D399).withValues(alpha: 0.24),
        auraForest: const Color(0xFF03070A).withValues(alpha: 0.36),
        auraGold: const Color(0xFF34D399).withValues(alpha: 0.24),
        auraWisteria: const Color(0xFFA78BFA).withValues(alpha: 0.24),
        scrim: const Color(0xFF03060A).withValues(alpha: 0.60),
      );
    }

    return ShioriColorScheme(
      brightness: Brightness.light,
      name: 'Mucha Garden',
      primary: const Color(0xFF10855D),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFDCF7EC),
      onPrimaryContainer: const Color(0xFF08543A),
      gold: const Color(0xFFE09119),
      onGold: const Color(0xFF170F02),
      goldContainer: const Color(0xFFFFF4E0),
      wisteria: const Color(0xFF7C5CFA),
      onWisteria: const Color(0xFF060312),
      wisteriaContainer: const Color(0xFFEFEAFF),
      leaf: const Color(0xFF18A572),
      onLeaf: const Color(0xFF051710),
      leafContainer: const Color(0xFFE2F8EF),
      springBud: const Color(0xFF16C172),
      error: const Color(0xFFE11D48),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFFFE4E9),
      warning: const Color(0xFFD97706),
      success: const Color(0xFF0F9D6B),
      background: const Color(0xFFF6FAF8),
      surface: const Color(0xFFFFFFFF),
      surfaceElevated: const Color(0xFFFFFFFF),
      surfaceAlcove: const Color(0xFFECF3EF),
      surfaceTranslucent: const Color(0xFFFFFFFF).withValues(alpha: 0.80),
      ink: const Color(0xFF101C17),
      inkMuted: const Color(0xFF4A5E56),
      inkSubtle: const Color(0xFF637870),
      borderGold: const Color(0xFF0F2E22).withValues(alpha: 0.10),
      borderGoldHover: const Color(0xFF10855D).withValues(alpha: 0.44),
      borderVine: const Color(0xFF18A572).withValues(alpha: 0.24),
      auraForest: const Color(0xFF0F241C).withValues(alpha: 0.06),
      auraGold: const Color(0xFF10855D).withValues(alpha: 0.22),
      auraWisteria: const Color(0xFF7C5CFA).withValues(alpha: 0.20),
      scrim: const Color(0xFF0A1410).withValues(alpha: 0.34),
    );
  }

  /// Modern expressive alias for [ShioriColorScheme.muchaGarden] (清露新芽).
  factory ShioriColorScheme.verdantSpring({
    Brightness brightness = Brightness.light,
  }) => ShioriColorScheme.muchaGarden(brightness: brightness);

  /// Luminous iris, sakura pink, and starlight slate palette (星夜鸢尾).
  factory ShioriColorScheme.twilightWisteria({
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      return ShioriColorScheme(
        brightness: Brightness.dark,
        name: 'Twilight Wisteria',
        primary: const Color(0xFF9E86FF),
        onPrimary: const Color(0xFF110A2B),
        primaryContainer: const Color(0xFF231E42),
        onPrimaryContainer: const Color(0xFFC9BCFF),
        gold: const Color(0xFFFCD34D),
        onGold: const Color(0xFF1C1403),
        goldContainer: const Color(0xFF262217),
        wisteria: const Color(0xFFF472B6),
        onWisteria: const Color(0xFF260817),
        wisteriaContainer: const Color(0xFF351A2E),
        leaf: const Color(0xFF34D399),
        onLeaf: const Color(0xFF032217),
        leafContainer: const Color(0xFF112C24),
        springBud: const Color(0xFF4ADE80),
        error: const Color(0xFFFB7185),
        onError: const Color(0xFF29060D),
        errorContainer: const Color(0xFF361520),
        warning: const Color(0xFFFBBF24),
        success: const Color(0xFF34D399),
        background: const Color(0xFF0B0C14),
        surface: const Color(0xFF131522),
        surfaceElevated: const Color(0xFF1B1E30),
        surfaceAlcove: const Color(0xFF07080E),
        surfaceTranslucent: const Color(0xFF131522).withValues(alpha: 0.78),
        ink: const Color(0xFFF4F3FA),
        inkMuted: const Color(0xFF9D9AB8),
        inkSubtle: const Color(0xFF7C7999),
        borderGold: const Color(0xFFEAE7FF).withValues(alpha: 0.09),
        borderGoldHover: const Color(0xFF9E86FF).withValues(alpha: 0.48),
        borderVine: const Color(0xFFF472B6).withValues(alpha: 0.24),
        auraForest: const Color(0xFF04040A).withValues(alpha: 0.38),
        auraGold: const Color(0xFF9E86FF).withValues(alpha: 0.24),
        auraWisteria: const Color(0xFFF472B6).withValues(alpha: 0.22),
        scrim: const Color(0xFF04040B).withValues(alpha: 0.62),
      );
    }

    return ShioriColorScheme(
      brightness: Brightness.light,
      name: 'Twilight Wisteria',
      primary: const Color(0xFF6344F5),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFEAE6FF),
      onPrimaryContainer: const Color(0xFF3F24B8),
      gold: const Color(0xFFE5921A),
      onGold: const Color(0xFF1A1002),
      goldContainer: const Color(0xFFFFF3E0),
      wisteria: const Color(0xFFD9388A),
      onWisteria: const Color(0xFF0A040E),
      wisteriaContainer: const Color(0xFFFCE7F3),
      leaf: const Color(0xFF0FA37F),
      onLeaf: const Color(0xFF041712),
      leafContainer: const Color(0xFFE0F7F1),
      springBud: const Color(0xFF22C55E),
      error: const Color(0xFFE11D48),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFFFE4E9),
      warning: const Color(0xFFD97706),
      success: const Color(0xFF0FA37F),
      background: const Color(0xFFF7F7FC),
      surface: const Color(0xFFFFFFFF),
      surfaceElevated: const Color(0xFFFFFFFF),
      surfaceAlcove: const Color(0xFFEFEFF9),
      surfaceTranslucent: const Color(0xFFFFFFFF).withValues(alpha: 0.80),
      ink: const Color(0xFF131124),
      inkMuted: const Color(0xFF514D6B),
      inkSubtle: const Color(0xFF6B6687),
      borderGold: const Color(0xFF1A153B).withValues(alpha: 0.10),
      borderGoldHover: const Color(0xFF6344F5).withValues(alpha: 0.44),
      borderVine: const Color(0xFFD9388A).withValues(alpha: 0.22),
      auraForest: const Color(0xFF16112E).withValues(alpha: 0.06),
      auraGold: const Color(0xFF6344F5).withValues(alpha: 0.22),
      auraWisteria: const Color(0xFFD9388A).withValues(alpha: 0.20),
      scrim: const Color(0xFF0D0A1D).withValues(alpha: 0.34),
    );
  }

  /// Modern expressive alias for [ShioriColorScheme.twilightWisteria] (星夜鸢尾).
  factory ShioriColorScheme.irisSakura({
    Brightness brightness = Brightness.light,
  }) => ShioriColorScheme.twilightWisteria(brightness: brightness);

  /// Clear lagoon cyan, sky glow, periwinkle, and ice-mist glass palette (琉璃晴海).
  factory ShioriColorScheme.tiffanyPeacock({
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      return ShioriColorScheme(
        brightness: Brightness.dark,
        name: 'Tiffany Peacock',
        primary: const Color(0xFF38BDF8),
        onPrimary: const Color(0xFF041D2B),
        primaryContainer: const Color(0xFF102C3D),
        onPrimaryContainer: const Color(0xFF7DD3FC),
        gold: const Color(0xFFFBBF24),
        onGold: const Color(0xFF1B1302),
        goldContainer: const Color(0xFF242117),
        wisteria: const Color(0xFF818CF8),
        onWisteria: const Color(0xFF0C102B),
        wisteriaContainer: const Color(0xFF1E2142),
        leaf: const Color(0xFF2DD4BF),
        onLeaf: const Color(0xFF04211E),
        leafContainer: const Color(0xFF0F2B2B),
        springBud: const Color(0xFF2DD4BF),
        error: const Color(0xFFFB7185),
        onError: const Color(0xFF29060D),
        errorContainer: const Color(0xFF361520),
        warning: const Color(0xFFFBBF24),
        success: const Color(0xFF2DD4BF),
        background: const Color(0xFF090F16),
        surface: const Color(0xFF101924),
        surfaceElevated: const Color(0xFF172433),
        surfaceAlcove: const Color(0xFF060A0F),
        surfaceTranslucent: const Color(0xFF101924).withValues(alpha: 0.78),
        ink: const Color(0xFFF0F7FA),
        inkMuted: const Color(0xFF93ACB8),
        inkSubtle: const Color(0xFF708B99),
        borderGold: const Color(0xFFE2F2FA).withValues(alpha: 0.09),
        borderGoldHover: const Color(0xFF38BDF8).withValues(alpha: 0.48),
        borderVine: const Color(0xFF2DD4BF).withValues(alpha: 0.24),
        auraForest: const Color(0xFF02060B).withValues(alpha: 0.38),
        auraGold: const Color(0xFF38BDF8).withValues(alpha: 0.24),
        auraWisteria: const Color(0xFF818CF8).withValues(alpha: 0.22),
        scrim: const Color(0xFF03070D).withValues(alpha: 0.62),
      );
    }

    return ShioriColorScheme(
      brightness: Brightness.light,
      name: 'Tiffany Peacock',
      primary: const Color(0xFF037B96),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFD9F3FA),
      onPrimaryContainer: const Color(0xFF025468),
      gold: const Color(0xFFE09119),
      onGold: const Color(0xFF170F02),
      goldContainer: const Color(0xFFFFF4E0),
      wisteria: const Color(0xFF5B5BD6),
      onWisteria: const Color(0xFFFFFFFF),
      wisteriaContainer: const Color(0xFFE8E8FF),
      leaf: const Color(0xFF0D9488),
      onLeaf: const Color(0xFF041413),
      leafContainer: const Color(0xFFDEF7F4),
      springBud: const Color(0xFF14B8A6),
      error: const Color(0xFFE11D48),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFFFE4E9),
      warning: const Color(0xFFD97706),
      success: const Color(0xFF0D9488),
      background: const Color(0xFFF4F9FC),
      surface: const Color(0xFFFFFFFF),
      surfaceElevated: const Color(0xFFFFFFFF),
      surfaceAlcove: const Color(0xFFE8F3F8),
      surfaceTranslucent: const Color(0xFFFFFFFF).withValues(alpha: 0.80),
      ink: const Color(0xFF0E1D26),
      inkMuted: const Color(0xFF46606E),
      inkSubtle: const Color(0xFF607B8A),
      borderGold: const Color(0xFF0B2A38).withValues(alpha: 0.10),
      borderGoldHover: const Color(0xFF037B96).withValues(alpha: 0.44),
      borderVine: const Color(0xFF0D9488).withValues(alpha: 0.24),
      auraForest: const Color(0xFF0B202C).withValues(alpha: 0.06),
      auraGold: const Color(0xFF037B96).withValues(alpha: 0.22),
      auraWisteria: const Color(0xFF5B5BD6).withValues(alpha: 0.20),
      scrim: const Color(0xFF07141C).withValues(alpha: 0.34),
    );
  }

  /// Modern expressive alias for [ShioriColorScheme.tiffanyPeacock] (琉璃晴海).
  factory ShioriColorScheme.lagoonCrystal({
    Brightness brightness = Brightness.light,
  }) => ShioriColorScheme.tiffanyPeacock(brightness: brightness);

  /// Dew-fresh camellia rose, orchid violet, and petal-snow palette (朝露山茶).
  factory ShioriColorScheme.autumnSarah({
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      return ShioriColorScheme(
        brightness: Brightness.dark,
        name: 'Autumn Sarah',
        primary: const Color(0xFFFB7185),
        onPrimary: const Color(0xFF29060E),
        primaryContainer: const Color(0xFF381622),
        onPrimaryContainer: const Color(0xFFFDA4AF),
        gold: const Color(0xFFFBBF6B),
        onGold: const Color(0xFF211303),
        goldContainer: const Color(0xFF282018),
        wisteria: const Color(0xFFC084FC),
        onWisteria: const Color(0xFF1A0B2B),
        wisteriaContainer: const Color(0xFF2B1D3D),
        leaf: const Color(0xFF34D399),
        onLeaf: const Color(0xFF032217),
        leafContainer: const Color(0xFF112D26),
        springBud: const Color(0xFF4ADE80),
        error: const Color(0xFFFDA4AF),
        onError: const Color(0xFF2D0610),
        errorContainer: const Color(0xFF3D1622),
        warning: const Color(0xFFFBBF24),
        success: const Color(0xFF34D399),
        background: const Color(0xFF0E0B12),
        surface: const Color(0xFF17131E),
        surfaceElevated: const Color(0xFF211B2B),
        surfaceAlcove: const Color(0xFF09070C),
        surfaceTranslucent: const Color(0xFF17131E).withValues(alpha: 0.78),
        ink: const Color(0xFFF9F4F7),
        inkMuted: const Color(0xFFB29EA8),
        inkSubtle: const Color(0xFF907A85),
        borderGold: const Color(0xFFF9EAF2).withValues(alpha: 0.09),
        borderGoldHover: const Color(0xFFFB7185).withValues(alpha: 0.48),
        borderVine: const Color(0xFFC084FC).withValues(alpha: 0.24),
        auraForest: const Color(0xFF060309).withValues(alpha: 0.38),
        auraGold: const Color(0xFFFB7185).withValues(alpha: 0.24),
        auraWisteria: const Color(0xFFC084FC).withValues(alpha: 0.22),
        scrim: const Color(0xFF06030A).withValues(alpha: 0.62),
      );
    }

    return ShioriColorScheme(
      brightness: Brightness.light,
      name: 'Autumn Sarah',
      primary: const Color(0xFFD92B5A),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFFFE4EC),
      onPrimaryContainer: const Color(0xFF8F1537),
      gold: const Color(0xFFE58E1A),
      onGold: const Color(0xFF1A1002),
      goldContainer: const Color(0xFFFFF3E0),
      wisteria: const Color(0xFF8B5CF6),
      onWisteria: const Color(0xFF0B0714),
      wisteriaContainer: const Color(0xFFF0E8FF),
      leaf: const Color(0xFF14966E),
      onLeaf: const Color(0xFF041711),
      leafContainer: const Color(0xFFE0F7EF),
      springBud: const Color(0xFF22C55E),
      error: const Color(0xFFBE123C),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFFFE4E9),
      warning: const Color(0xFFD97706),
      success: const Color(0xFF14966E),
      background: const Color(0xFFFCF7F9),
      surface: const Color(0xFFFFFFFF),
      surfaceElevated: const Color(0xFFFFFFFF),
      surfaceAlcove: const Color(0xFFF6ECF0),
      surfaceTranslucent: const Color(0xFFFFFFFF).withValues(alpha: 0.80),
      ink: const Color(0xFF1D1217),
      inkMuted: const Color(0xFF5E4A53),
      inkSubtle: const Color(0xFF7A636E),
      borderGold: const Color(0xFF3B1224).withValues(alpha: 0.10),
      borderGoldHover: const Color(0xFFD92B5A).withValues(alpha: 0.44),
      borderVine: const Color(0xFF14966E).withValues(alpha: 0.22),
      auraForest: const Color(0xFF2D0F1C).withValues(alpha: 0.06),
      auraGold: const Color(0xFFD92B5A).withValues(alpha: 0.22),
      auraWisteria: const Color(0xFF8B5CF6).withValues(alpha: 0.20),
      scrim: const Color(0xFF1A0A11).withValues(alpha: 0.34),
    );
  }

  /// Modern expressive alias for [ShioriColorScheme.autumnSarah] (朝露山茶).
  factory ShioriColorScheme.camelliaRose({
    Brightness brightness = Brightness.light,
  }) => ShioriColorScheme.autumnSarah(brightness: brightness);

  /// Derives a complete, contrast-checked modern neo-nouveau scheme from [seedColor].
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
        : (baseHue + 185.0) % 360.0;

    final double groundSaturation = switch (style) {
      ShioriPaletteStyle.botanical => isDark ? 0.06 : 0.035,
      ShioriPaletteStyle.illuminated => isDark ? 0.06 : 0.04,
      ShioriPaletteStyle.tintedVellum => isDark ? 0.16 : 0.12,
      ShioriPaletteStyle.monochromeInk => isDark ? 0.03 : 0.02,
    };

    final double accentSaturation = switch (style) {
      ShioriPaletteStyle.botanical => seedHsl.saturation.clamp(0.55, 0.78),
      ShioriPaletteStyle.illuminated =>
        (seedHsl.saturation * 1.2).clamp(0.68, 0.88),
      ShioriPaletteStyle.tintedVellum => seedHsl.saturation.clamp(0.48, 0.72),
      ShioriPaletteStyle.monochromeInk =>
        (seedHsl.saturation * 0.18).clamp(0.03, 0.14),
    };

    final double goldHue = style == ShioriPaletteStyle.monochromeInk
        ? baseHue
        : (isDark ? 43.0 : 36.0);
    final double goldSat = switch (style) {
      ShioriPaletteStyle.botanical => isDark ? 0.94 : 0.80,
      ShioriPaletteStyle.illuminated => isDark ? 0.96 : 0.88,
      ShioriPaletteStyle.tintedVellum => isDark ? 0.86 : 0.76,
      ShioriPaletteStyle.monochromeInk => 0.12,
    };

    final double floralSat = switch (style) {
      ShioriPaletteStyle.botanical => 0.68,
      ShioriPaletteStyle.illuminated => 0.78,
      ShioriPaletteStyle.tintedVellum => 0.58,
      ShioriPaletteStyle.monochromeInk => 0.08,
    };

    final Color background = HSLColor.fromAHSL(
      1.0,
      baseHue,
      groundSaturation,
      isDark ? 0.075 : 0.975,
    ).toColor();
    final Color surface = isDark
        ? HSLColor.fromAHSL(
            1.0,
            baseHue,
            groundSaturation * 0.95,
            0.105,
          ).toColor()
        : ShioriGardenTokens.pureWhite;
    final Color surfaceElevated = isDark
        ? HSLColor.fromAHSL(
            1.0,
            baseHue,
            groundSaturation * 0.9,
            0.145,
          ).toColor()
        : ShioriGardenTokens.pureWhite;
    final Color surfaceAlcove = HSLColor.fromAHSL(
      1.0,
      baseHue,
      isDark
          ? groundSaturation
          : (groundSaturation * 1.12).clamp(0.0, 0.16),
      isDark ? 0.06 : 0.93,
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
      (accentSaturation * 0.78).clamp(0.0, 0.85),
      isDark ? 0.15 : 0.93,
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
      isDark ? 0.56 : 0.49,
    ).toColor();
    final Color onGold = ensureOn(gold);
    final Color goldContainer = HSLColor.fromAHSL(
      1.0,
      goldHue,
      isDark ? (goldSat * 0.28).clamp(0.0, 0.32) : 0.92,
      isDark ? 0.13 : 0.94,
    ).toColor();

    final Color wisteria = floralAccent != null &&
            style != ShioriPaletteStyle.monochromeInk
        ? shioriEnsureContrast(
            floralAccent,
            surface,
            minContrast: isDark ? 4.5 : 3.2,
            preferLighter: isDark,
          )
        : HSLColor.fromAHSL(
            1.0,
            floralHue,
            floralSat,
            isDark ? 0.72 : 0.48,
          ).toColor();
    final Color onWisteria = ensureOn(wisteria);
    final Color wisteriaContainer = HSLColor.fromAHSL(
      1.0,
      floralHue,
      isDark ? (floralSat * 0.46).clamp(0.0, 0.42) : 0.82,
      isDark ? 0.16 : 0.94,
    ).toColor();

    final double leafHue = style == ShioriPaletteStyle.monochromeInk
        ? baseHue
        : 160.0;
    final double leafSat = style == ShioriPaletteStyle.monochromeInk
        ? 0.08
        : (style == ShioriPaletteStyle.illuminated ? 0.76 : 0.64);
    final Color leaf = HSLColor.fromAHSL(
      1.0,
      leafHue,
      leafSat,
      isDark ? 0.64 : 0.34,
    ).toColor();
    final Color onLeaf = ensureOn(leaf);
    final Color leafContainer = HSLColor.fromAHSL(
      1.0,
      leafHue,
      isDark ? (leafSat * 0.58).clamp(0.0, 0.48) : 0.68,
      isDark ? 0.14 : 0.93,
    ).toColor();

    final Color springBud = HSLColor.fromAHSL(
      1.0,
      style == ShioriPaletteStyle.monochromeInk ? baseHue : 146.0,
      style == ShioriPaletteStyle.monochromeInk ? 0.12 : 0.74,
      isDark ? 0.58 : 0.42,
    ).toColor();

    final Color error = isDark
        ? ShioriGardenTokens.roseErrorGlow
        : ShioriGardenTokens.crimsonError;
    final Color onError = ensureOn(error);
    final Color errorContainer = isDark
        ? const Color(0xFF361520)
        : const Color(0xFFFFE4E9);
    final Color warning = isDark
        ? ShioriGardenTokens.champagneGold
        : ShioriGardenTokens.amberSap;
    final Color success = isDark
        ? ShioriGardenTokens.emeraldGlow
        : const Color(0xFF0F9D6B);

    final Color rawInk = HSLColor.fromAHSL(
      1.0,
      baseHue,
      style == ShioriPaletteStyle.monochromeInk ? 0.04 : (isDark ? 0.14 : 0.18),
      isDark ? 0.96 : 0.09,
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
      style == ShioriPaletteStyle.monochromeInk ? 0.04 : 0.10,
      isDark ? 0.68 : 0.35,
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
      style == ShioriPaletteStyle.monochromeInk ? 0.03 : 0.09,
      isDark ? 0.56 : 0.44,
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
      surfaceTranslucent: surface.withValues(alpha: isDark ? 0.78 : 0.80),
      ink: ink,
      inkMuted: inkMuted,
      inkSubtle: inkSubtle,
      borderGold: (isDark ? const Color(0xFFE8EEF5) : ink)
          .withValues(alpha: isDark ? 0.09 : 0.10),
      borderGoldHover: primary.withValues(alpha: isDark ? 0.48 : 0.44),
      borderVine: leaf.withValues(alpha: isDark ? 0.24 : 0.22),
      auraForest: isDark
          ? const Color(0xFF03070B).withValues(alpha: 0.38)
          : ink.withValues(alpha: 0.06),
      auraGold:
          primary.withValues(alpha: ((isDark ? 0.24 : 0.22) * auraScale).clamp(0.0, 0.45)),
      auraWisteria:
          wisteria.withValues(alpha: ((isDark ? 0.22 : 0.20) * auraScale).clamp(0.0, 0.45)),
      scrim: (isDark ? const Color(0xFF03060A) : ink)
          .withValues(alpha: isDark ? 0.60 : 0.34),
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
