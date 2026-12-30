import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'nouveau_oklch.dart';

/// The host stores the enum index. Keep the order stable across upgrades.
enum BotanicalPalette {
  celadon,
  iris,
  coralRose,
  azure;

  static const defaultPalette = coralRose;
}

extension BotanicalPaletteLabelX on BotanicalPalette {
  String get displayLabelZh => switch (this) {
    BotanicalPalette.celadon => '青瓷森林',
    BotanicalPalette.iris => '紫藤鸢尾',
    BotanicalPalette.coralRose => '珊瑚玫瑰',
    BotanicalPalette.azure => '天青蓝',
  };

  String get displayLabelEn => switch (this) {
    BotanicalPalette.celadon => 'Celadon',
    BotanicalPalette.iris => 'Iris',
    BotanicalPalette.coralRose => 'Coral Rose',
    BotanicalPalette.azure => 'Azure',
  };
}

abstract final class NouveauColors {
  static const Color forest = Color(0xFF337461);
  static const Color leaf = Color(0xFF4C8374);
  static const Color brightLeaf = Color(0xFF4BC542);
  static const Color ivory = Color(0xFFFAFBF6);
  static const Color softIvory = Color(0xFFFFFEFA);
  static const Color gold = Color(0xFFC19951);
  static const Color wisteria = Color(0xFF8972AE);
  static const Color moonIris = Color(0xFFC7B9EF);
  static const Color nightSage = Color(0xFF9ED7C6);
  static const Color coralRose = Color(0xFFA45067);
  static const Color roseQuartz = Color(0xFFEDB2C1);
  static const Color azure = Color(0xFF386EA1);
  static const Color moonAzure = Color(0xFF9DC9EF);

  // Pure neutral obsidian & translucent smoked black tokens for Dark Mode
  static const Color obsidian = Color(0xFF08080A);
  static const Color obsidianDeep = Color(0xFF050507);
  static const Color smokedCard = Color(0xDC19191E);
  static const Color smokedControl = Color(0xBD1C1C21);
  static const Color smokedElevated = Color(0xCF25252C);
  static const Color smokedHighest = Color(0xE02F2F38);
  static const Color smokedGlass = Color(0xE617171C);
  static const Color nightMoss = Color(0xFF0A0A0D);
  static const Color nightIris = Color(0xFF0A0A0D);
  static const Color nightWine = Color(0xFF0A0A0D);

  // Theater HUD overlay tokens (extracted from TheaterScreen)
  static const Color cinemaBackground = Colors.black;
  static const Color cinemaForeground = Colors.white;
  static const Color cinemaPopup = Color(0xEE141418);
  static const Color cinemaGold = Color(0xFFE2BE53);
}

@immutable
class NouveauPalette {
  const NouveauPalette({
    required this.kind,
    required this.brightness,
    required this.scheme,
    required this.goldStroke,
    required this.vineStroke,
    required this.blossomFill,
    required this.glassFill,
    required this.glassBorder,
    required this.shadowColor,
    required this.swatchColor,
    required this.tokens,
  });

  final BotanicalPalette kind;
  final Brightness brightness;
  final ColorScheme scheme;
  final Color goldStroke;
  final Color vineStroke;
  final Color blossomFill;
  final Color glassFill;
  final Color glassBorder;
  final Color shadowColor;
  final Color swatchColor;

  /// Complete OKLCH dual-token fusion scale derived from the palette's primary
  /// and secondary seeds, providing restrained 60/30/10 soft surfaces, WCAG
  /// 4.5:1 inks, focal gradients, and harmonious data series.
  final NouveauDualTokenScale tokens;

  /// Translucent tint for selected controls on a surface or card.
  /// Over photos, use [ColorScheme.primaryContainer] for an opaque backing.
  Color get accentFill => swatchColor.withValues(alpha: _fillAlpha);

  /// Opaque text and icon color for [accentFill] and [accentHighlight].
  Color get accentInk => scheme.onPrimaryContainer;

  /// A fine outline that follows the tint of a selected control.
  Color get accentStroke => swatchColor.withValues(alpha: 0.34);

  /// Stronger tint for pressed states or the deeper end of a gradient.
  Color get accentHighlight => swatchColor.withValues(alpha: 0.20);

  /// Fused secondary accent color (30%/10% dual-token partner of [ColorScheme.primary]).
  Color get companionAccent => tokens.series[1];

  /// Readable WCAG 4.5:1+ ink over [companionAccent].
  Color get onCompanionAccent => contrastingInk(companionAccent);

  /// Soft low-chroma surface derived from the fused secondary token (`c <= 0.06`).
  Color get companionFill => tokens.secondarySoft;

  /// Readable ink paired with [companionFill].
  Color get companionInk => tokens.secondaryInk;

  /// Crisp hairline derived from the fused secondary token.
  Color get companionStroke => tokens.secondaryLine.withValues(
    alpha: brightness == Brightness.dark ? 0.44 : 0.36,
  );

  static const double _fillAlpha = 0.13;

  /// Quiet outlines for surfaces and controls. Keep brass for ornaments.
  Color get hairline => scheme.onSurface.withValues(
    alpha: brightness == Brightness.dark ? 0.12 : 0.10,
  );

  /// Ink for small accent text on a pale or obsidian surface.
  Color get brassInk => brightness == Brightness.dark
      ? const Color(0xFFECCD88)
      : const Color(0xFF825C20);

  /// Luminous accent for dark video stages and cinema HUD overlays,
  /// following the active [BotanicalPalette] in both light and dark modes.
  Color get cinemaAccent => brightness == Brightness.dark
      ? scheme.primary
      : NouveauPalette.of(kind, Brightness.dark).scheme.primary;

  /// Dominant anchor tone (fused primary token) for primary data slices.
  Color get compositionAnchor => tokens.series[0];

  /// Fused dual-token secondary accent for recent momentum slices.
  Color get compositionMomentum => tokens.series[1];

  /// Harmonious OKLCH bridge tone between primary and secondary tokens.
  Color get compositionSupport => tokens.series[2];

  /// Restrained botanical brass/gold spark (10% accent family) for fresh
  /// exploration, wishes, or sprouting highlights across every palette.
  Color get compositionSpark => brightness == Brightness.dark
      ? const Color(0xFFE5C175)
      : const Color(0xFFC89B46);

  /// Derives a complete [NouveauPalette] from any arbitrary [primary] and
  /// [secondary] seed colors using OKLCH dual-token fusion.
  factory NouveauPalette.fromSeeds({
    required Color primary,
    required Color secondary,
    required Brightness brightness,
    BotanicalPalette kind = BotanicalPalette.defaultPalette,
  }) {
    final dark = brightness == Brightness.dark;
    final primaryOklch = NouveauOklch.fromColor(primary);
    final secondaryOklch = NouveauOklch.fromColor(secondary);
    final ambient = NouveauOklch.blend(primaryOklch, secondaryOklch, 0.40);

    final paper = ambient
        .copyWith(l: 0.985, c: math.min(0.012, ambient.c * 0.12))
        .toColor();
    final surface = dark ? NouveauColors.obsidian : paper;
    final card = dark ? const Color(0xFF19191E) : Colors.white;
    final muted = dark
        ? const Color(0xFF25252C)
        : ambient
              .copyWith(l: 0.955, c: math.min(0.018, ambient.c * 0.16))
              .toColor();

    final tokens = NouveauDualTokenScale.derive(
      primarySeed: primary,
      secondarySeed: secondary,
      brightness: brightness,
      background: surface,
      card: card,
      muted: muted,
    );

    final onSurface = dark
        ? const Color(0xFFECECEF)
        : ambient
              .copyWith(l: 0.22, c: math.min(0.032, ambient.c * 0.30))
              .toColor();
    final mutedText = dark
        ? const Color(0xFFB3B3BC)
        : ambient
              .copyWith(l: 0.44, c: math.min(0.028, ambient.c * 0.25))
              .toColor();

    final activePrimary = tokens.series[0];
    final activeSecondary = tokens.series[1];
    final activeTertiary = tokens.series[2];
    final swatch = dark ? activePrimary : tokens.series[0];
    final ink = tokens.primaryInk;

    Color wash(double opacity, Color base) =>
        Color.alphaBlend(swatch.withValues(alpha: opacity), base);

    final surfaceLow = dark
        ? NouveauColors.smokedCard
        : wash(0.018, Colors.white);
    final hairline = onSurface.withValues(alpha: dark ? 0.12 : 0.10);
    final error = dark ? const Color(0xFFE57B7B) : const Color(0xFF9E3333);

    return NouveauPalette(
      kind: kind,
      brightness: brightness,
      scheme: ColorScheme(
        brightness: brightness,
        primary: activePrimary,
        onPrimary: contrastingInk(activePrimary),
        primaryContainer: tokens.primarySoft,
        onPrimaryContainer: ink,
        secondary: activeSecondary,
        onSecondary: contrastingInk(activeSecondary),
        secondaryContainer: tokens.secondarySoft,
        onSecondaryContainer: tokens.secondaryInk,
        tertiary: activeTertiary,
        onTertiary: contrastingInk(activeTertiary),
        tertiaryContainer: tokens.bridgePrimarySoft,
        onTertiaryContainer: tokens.bridgePrimaryInk,
        error: error,
        onError: contrastingInk(error),
        surface: surface,
        onSurface: onSurface,
        surfaceContainerLowest: dark
            ? NouveauColors.obsidianDeep
            : Colors.white,
        surfaceContainerLow: surfaceLow,
        surfaceContainer: dark
            ? NouveauColors.smokedControl
            : wash(0.055, Colors.white),
        surfaceContainerHigh: dark
            ? NouveauColors.smokedElevated
            : wash(0.085, Colors.white),
        surfaceContainerHighest: dark
            ? NouveauColors.smokedHighest
            : wash(0.12, Colors.white),
        onSurfaceVariant: mutedText,
        outline: onSurface.withValues(alpha: 0.56),
        outlineVariant: hairline,
        shadow: dark
            ? const Color(0x8A000000)
            : activePrimary.withValues(alpha: 0.14),
        scrim: Colors.black.withValues(alpha: dark ? 0.75 : 0.55),
        inverseSurface: dark ? NouveauColors.softIvory : NouveauColors.obsidian,
        onInverseSurface: dark ? NouveauColors.obsidian : paper,
        inversePrimary: dark
            ? NouveauOklch.fromColor(
                primary,
              ).copyWith(l: 0.52, c: math.min(primaryOklch.c, 0.15)).toColor()
            : NouveauOklch.fromColor(
                primary,
              ).copyWith(l: 0.80, c: math.min(primaryOklch.c, 0.14)).toColor(),
      ),
      goldStroke: dark
          ? const Color(0x1AFFFFFF)
          : NouveauColors.gold.withValues(alpha: 0.26),
      vineStroke: swatch.withValues(alpha: dark ? 0.24 : 0.46),
      blossomFill: activeSecondary,
      glassFill: dark
          ? NouveauColors.smokedGlass
          : surfaceLow.withValues(alpha: 0.90),
      glassBorder: dark ? const Color(0x21FFFFFF) : hairline,
      shadowColor: dark
          ? const Color(0x73000000)
          : activePrimary.withValues(alpha: 0.075),
      swatchColor: swatch,
      tokens: tokens,
    );
  }

  factory NouveauPalette.of(BotanicalPalette palette, Brightness brightness) {
    final dark = brightness == Brightness.dark;

    // Each palette pairs its signature primary & secondary botanical seeds
    // through OKLCH dual-token fusion while keeping calm paper/obsidian chrome.
    NouveauPalette build({
      required Color paper,
      required Color text,
      required Color mutedText,
      required Color dayPrimary,
      required Color nightPrimary,
      required Color tint,
      required Color secondary,
      required Color tertiary,
      required Color error,
      required Color blossom,
      required Color primarySeed,
      required Color secondarySeed,
    }) {
      final surface = dark ? NouveauColors.obsidian : paper;
      final onSurface = dark ? const Color(0xFFECECEF) : text;
      final primary = dark ? nightPrimary : dayPrimary;
      final swatch = dark ? nightPrimary : tint;
      final ink = Color.lerp(primary, onSurface, dark ? 0.35 : 0.24)!;

      Color wash(double opacity, Color base) =>
          Color.alphaBlend(swatch.withValues(alpha: opacity), base);

      final surfaceLow = dark
          ? NouveauColors.smokedCard
          : wash(0.018, Colors.white);
      final surfaceMuted = dark
          ? const Color(0xFF25252C)
          : wash(0.085, Colors.white);
      final hairline = onSurface.withValues(alpha: dark ? 0.12 : 0.10);

      final tokens = NouveauDualTokenScale.derive(
        primarySeed: primarySeed,
        secondarySeed: secondarySeed,
        brightness: brightness,
        background: surface,
        card: dark ? const Color(0xFF19191E) : Colors.white,
        muted: surfaceMuted,
      );

      return NouveauPalette(
        kind: palette,
        brightness: brightness,
        scheme: ColorScheme(
          brightness: brightness,
          primary: primary,
          onPrimary: contrastingInk(primary),
          primaryContainer: wash(_fillAlpha, surface),
          onPrimaryContainer: ink,
          secondary: tokens.series[1],
          onSecondary: contrastingInk(tokens.series[1]),
          secondaryContainer: tokens.secondarySoft,
          onSecondaryContainer: tokens.secondaryInk,
          tertiary: tokens.series[2],
          onTertiary: contrastingInk(tokens.series[2]),
          tertiaryContainer: tokens.bridgePrimarySoft,
          onTertiaryContainer: tokens.bridgePrimaryInk,
          error: error,
          onError: contrastingInk(error),
          surface: surface,
          onSurface: onSurface,
          // Keep night surfaces neutral even as the accent changes.
          surfaceContainerLowest: dark
              ? NouveauColors.obsidianDeep
              : Colors.white,
          surfaceContainerLow: surfaceLow,
          surfaceContainer: dark
              ? NouveauColors.smokedControl
              : wash(0.055, Colors.white),
          surfaceContainerHigh: dark
              ? NouveauColors.smokedElevated
              : wash(0.085, Colors.white),
          surfaceContainerHighest: dark
              ? NouveauColors.smokedHighest
              : wash(0.12, Colors.white),
          onSurfaceVariant: dark ? const Color(0xFFB3B3BC) : mutedText,
          outline: onSurface.withValues(alpha: 0.56),
          outlineVariant: hairline,
          shadow: dark
              ? const Color(0x8A000000)
              : primary.withValues(alpha: 0.14),
          scrim: Colors.black.withValues(alpha: dark ? 0.75 : 0.55),
          inverseSurface: dark
              ? NouveauColors.softIvory
              : NouveauColors.obsidian,
          onInverseSurface: dark ? NouveauColors.obsidian : paper,
          inversePrimary: dark ? dayPrimary : nightPrimary,
        ),
        goldStroke: dark
            ? const Color(0x1AFFFFFF)
            : NouveauColors.gold.withValues(alpha: 0.26),
        vineStroke: swatch.withValues(alpha: dark ? 0.24 : 0.46),
        blossomFill: dark ? tokens.series[1] : blossom,
        glassFill: dark
            ? NouveauColors.smokedGlass
            : surfaceLow.withValues(alpha: 0.90),
        glassBorder: dark ? const Color(0x21FFFFFF) : hairline,
        shadowColor: dark
            ? const Color(0x73000000)
            : primary.withValues(alpha: 0.075),
        swatchColor: swatch,
        tokens: tokens,
      );
    }

    return switch (palette) {
      // Analogous same-family dual-token pairs (ΔH ≈ 28°–32°): unified, serene,
      // and organically related across surfaces, controls, and data graphics.
      BotanicalPalette.celadon => build(
        paper: NouveauColors.ivory,
        text: const Color(0xFF192E29),
        mutedText: const Color(0xFF536660),
        dayPrimary: NouveauColors.forest,
        nightPrimary: NouveauColors.nightSage,
        tint: const Color(0xFF4FA992),
        secondary: dark ? const Color(0xFF95C798) : NouveauColors.leaf,
        tertiary: dark ? NouveauColors.moonIris : NouveauColors.wisteria,
        error: dark ? const Color(0xFFE57B7B) : const Color(0xFF9E3333),
        blossom: const Color(0xFF3A8F94),
        primarySeed: NouveauColors.forest, // 青瓷深翠
        secondarySeed: const Color(0xFF31878C), // 青岚浅碧 (同色系 ΔH ≈ 28°)
      ),
      BotanicalPalette.iris => build(
        paper: const Color(0xFFFAF9FD),
        text: const Color(0xFF1D1729),
        mutedText: const Color(0xFF524966),
        dayPrimary: const Color(0xFF745B9B),
        nightPrimary: NouveauColors.moonIris,
        tint: const Color(0xFF9B82D6),
        secondary: dark ? const Color(0xFFB5A2E2) : NouveauColors.wisteria,
        tertiary: dark ? NouveauColors.nightSage : NouveauColors.leaf,
        error: dark ? const Color(0xFFE98594) : const Color(0xFF9E3342),
        blossom: const Color(0xFF637EC2),
        primarySeed: const Color(0xFF745B9B), // 紫藤鸢尾
        secondarySeed: const Color(0xFF5272B4), // 矢车菊靛蓝 (同色系 ΔH ≈ 32°)
      ),
      BotanicalPalette.coralRose => build(
        paper: const Color(0xFFFDF9FA),
        text: const Color(0xFF2B171D),
        mutedText: const Color(0xFF664952),
        dayPrimary: NouveauColors.coralRose,
        nightPrimary: NouveauColors.roseQuartz,
        tint: const Color(0xFFDC7B96),
        secondary: dark ? const Color(0xFFE49DB0) : const Color(0xFFB56479),
        tertiary: dark ? NouveauColors.nightSage : NouveauColors.leaf,
        error: dark ? const Color(0xFFFF8A8A) : const Color(0xFF9E2B2B),
        blossom: const Color(0xFF9B5889),
        primarySeed: NouveauColors.coralRose, // 珊瑚玫瑰
        secondarySeed: const Color(
          0xFF934E80,
        ), // 蔷薇梅紫 (同色系 ΔH ≈ 28°，深色呈丝绒梅红不发褐)
      ),
      BotanicalPalette.azure => build(
        paper: const Color(0xFFF7FAFD),
        text: const Color(0xFF14212E),
        mutedText: const Color(0xFF45596D),
        dayPrimary: NouveauColors.azure,
        nightPrimary: NouveauColors.moonAzure,
        tint: const Color(0xFF559FE2),
        secondary: dark ? const Color(0xFF83B5DF) : const Color(0xFF507FAD),
        tertiary: dark ? NouveauColors.moonIris : NouveauColors.wisteria,
        error: dark ? const Color(0xFFFF8A8A) : const Color(0xFF9E3333),
        blossom: const Color(0xFF398FA3),
        primarySeed: NouveauColors.azure, // 天青钴蓝
        secondarySeed: const Color(0xFF2F8A9E), // 晴空湖青 (同色系 ΔH ≈ 32°)
      ),
    };
  }

  /// Picks a WCAG 4.5:1+ readable ink color for [background], inspired by Panache.
  static Color contrastingInk(
    Color background, {
    Color lightInk = NouveauColors.softIvory,
    Color darkInk = const Color(0xFF121316),
  }) {
    final lightRatio = _contrastRatio(background, lightInk);
    final darkRatio = _contrastRatio(background, darkInk);
    if (lightRatio >= 4.5 && lightRatio >= darkRatio) return lightInk;
    if (darkRatio >= 4.5 && darkRatio >= lightRatio) return darkInk;
    // On mid-tones, the preferred off-white may beat the near-black while
    // only pure black has enough contrast. Compare the actual fallback inks.
    return _contrastRatio(background, Colors.white) >=
            _contrastRatio(background, Colors.black)
        ? Colors.white
        : Colors.black;
  }

  static double _contrastRatio(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final lighter = math.max(la, lb);
    final darker = math.min(la, lb);
    return (lighter + 0.05) / (darker + 0.05);
  }

  NouveauPalette copyWith({
    BotanicalPalette? kind,
    Brightness? brightness,
    ColorScheme? scheme,
    Color? goldStroke,
    Color? vineStroke,
    Color? blossomFill,
    Color? glassFill,
    Color? glassBorder,
    Color? shadowColor,
    Color? swatchColor,
    NouveauDualTokenScale? tokens,
  }) {
    return NouveauPalette(
      kind: kind ?? this.kind,
      brightness: brightness ?? this.brightness,
      scheme: scheme ?? this.scheme,
      goldStroke: goldStroke ?? this.goldStroke,
      vineStroke: vineStroke ?? this.vineStroke,
      blossomFill: blossomFill ?? this.blossomFill,
      glassFill: glassFill ?? this.glassFill,
      glassBorder: glassBorder ?? this.glassBorder,
      shadowColor: shadowColor ?? this.shadowColor,
      swatchColor: swatchColor ?? this.swatchColor,
      tokens: tokens ?? this.tokens,
    );
  }

  NouveauPalette lerp(NouveauPalette other, double t) {
    return NouveauPalette(
      kind: t < 0.5 ? kind : other.kind,
      brightness: t < 0.5 ? brightness : other.brightness,
      scheme: ColorScheme.lerp(scheme, other.scheme, t),
      goldStroke:
          Color.lerp(goldStroke, other.goldStroke, t) ?? other.goldStroke,
      vineStroke:
          Color.lerp(vineStroke, other.vineStroke, t) ?? other.vineStroke,
      blossomFill:
          Color.lerp(blossomFill, other.blossomFill, t) ?? other.blossomFill,
      glassFill: Color.lerp(glassFill, other.glassFill, t) ?? other.glassFill,
      glassBorder:
          Color.lerp(glassBorder, other.glassBorder, t) ?? other.glassBorder,
      shadowColor:
          Color.lerp(shadowColor, other.shadowColor, t) ?? other.shadowColor,
      swatchColor:
          Color.lerp(swatchColor, other.swatchColor, t) ?? other.swatchColor,
      tokens: tokens.lerp(other.tokens, t),
    );
  }
}
