import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Named botanical and modern neo-nouveau pigments forming the foundation of Shiori UI.
abstract final class ShioriGardenTokens {
  // Modern core neutrals & ink
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color obsidianInk = Color(0xFF0B0E14);
  static const Color snowCanvas = Color(0xFFF7F8F7);
  static const Color mistAlcove = Color(0xFFEFF2F0);
  static const Color slateCanvas = Color(0xFF0E1110);
  static const Color slateSurface = Color(0xFF151A18);
  static const Color slateElevated = Color(0xFF1D2421);

  // Restrained focal accents & brushed champagne (85 / 12 / 3 tonal discipline)
  static const Color emerald = Color(0xFF166E52);
  static const Color emeraldGlow = Color(0xFF4AE3B5);
  static const Color honeyGold = Color(0xFFB59263);
  static const Color champagneGold = Color(0xFFD8C3A5);
  static const Color irisViolet = Color(0xFF584CE6);
  static const Color sakuraPink = Color(0xFF6C62C9);
  static const Color lagoonCyan = Color(0xFF0D728C);
  static const Color skyGlow = Color(0xFF52C7F2);
  static const Color camelliaRose = Color(0xFFB83B59);
  static const Color roseGlow = Color(0xFFF0829B);
  static const Color crimsonError = Color(0xFFC83349);
  static const Color roseErrorGlow = Color(0xFFEB7B89);

  // Verdant Spring / Mucha Garden (Daylight) — legacy names mapped to modern hues
  static const Color forest = emerald;
  static const Color ivory = snowCanvas;
  static const Color softIvory = pureWhite;
  static const Color gold = honeyGold;
  static const Color wisteria = Color(0xFF52728C);
  static const Color leaf = Color(0xFF2D8467);
  static const Color springShoot = Color(0xFF1F8060);
  static const Color berryRose = crimsonError;
  static const Color amberSap = Color(0xFFA86A1E);

  // Moonlight Slate (Dark) — legacy names mapped to modern hues
  static const Color absintheNight = slateCanvas;
  static const Color conservatoryMoss = slateSurface;
  static const Color pavilionNight = slateElevated;
  static const Color gildedBrass = champagneGold;
  static const Color moonIris = Color(0xFF9B8CFF);
  static const Color nightSage = emeraldGlow;

  // Lagoon Crystal / Tiffany Peacock — legacy names mapped to modern hues
  static const Color peacockTeal = lagoonCyan;
  static const Color favrileGold = honeyGold;
  static const Color opalVellum = Color(0xFFF6F8FA);
  static const Color dragonflyViolet = Color(0xFF4E6E9E);

  // Camellia Rose / Autumn Sarah — legacy names mapped to modern hues
  static const Color sarahBurgundy = camelliaRose;
  static const Color burnishedCopper = Color(0xFFBC9670);
  static const Color champagneParchment = Color(0xFFF9F7F8);
  static const Color oliveVine = Color(0xFF4B7D6D);
  static const Color sepiaInk = Color(0xFF1B1517);
}

/// Computes the symmetric WCAG 2.1 contrast ratio between [a] and [b].
///
/// Returned values range from `1.0` (identical luminance) to `21.0` (black vs white).
double shioriContrastRatio(Color a, Color b) {
  final double l1 = a.computeLuminance();
  final double l2 = b.computeLuminance();
  final double lighter = math.max(l1, l2);
  final double darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

/// Adjusts the HSL lightness of [candidate] while preserving its hue and
/// saturation so that its WCAG contrast ratio against [background] is at least
/// [minContrast].
///
/// When [preferLighter] is `true`, the solver searches upward in lightness
/// first; otherwise it searches downward first, automatically switching to the
/// opposite direction if the preferred extreme cannot reach [minContrast].
Color shioriEnsureContrast(
  Color candidate,
  Color background, {
  double minContrast = 4.5,
  bool preferLighter = false,
}) {
  if (shioriContrastRatio(candidate, background) >= minContrast) {
    return candidate;
  }

  final HSLColor hsl = HSLColor.fromColor(candidate);
  final Color lightest = hsl.withLightness(1.0).toColor();
  final Color darkest = hsl.withLightness(0.0).toColor();
  final double lightestRatio = shioriContrastRatio(lightest, background);
  final double darkestRatio = shioriContrastRatio(darkest, background);

  final bool canLighten = lightestRatio >= minContrast;
  final bool canDarken = darkestRatio >= minContrast;

  if (!canLighten && !canDarken) {
    return lightestRatio >= darkestRatio ? lightest : darkest;
  }

  final bool searchLighter;
  if (preferLighter) {
    searchLighter = canLighten;
  } else {
    searchLighter = !canDarken;
  }

  double near = hsl.lightness;
  double far = searchLighter ? 1.0 : 0.0;
  Color best = searchLighter ? lightest : darkest;

  for (int i = 0; i < 20; i++) {
    final double mid = (near + far) * 0.5;
    final Color probe = hsl.withLightness(mid.clamp(0.0, 1.0)).toColor();
    if (shioriContrastRatio(probe, background) >= minContrast) {
      best = probe;
      far = mid;
    } else {
      near = mid;
    }
  }

  // Account for 8-bit sRGB quantization near the boundary.
  if (shioriContrastRatio(best, background) < minContrast) {
    double adjusted = HSLColor.fromColor(best).lightness;
    final double step = searchLighter ? 0.005 : -0.005;
    while (adjusted >= 0.0 && adjusted <= 1.0) {
      adjusted = (adjusted + step).clamp(0.0, 1.0);
      final Color probe = hsl.withLightness(adjusted).toColor();
      if (shioriContrastRatio(probe, background) >= minContrast) {
        return probe;
      }
      if (adjusted == 0.0 || adjusted == 1.0) {
        return probe;
      }
    }
  }

  return best;
}

/// Picks either crisp obsidian ink (`#0B0E14`) or pure white (`#FFFFFF`) for
/// foreground content placed over a solid [background] color, maximizing WCAG
/// contrast.
Color shioriOnSolidColor(Color background) {
  final double darkRatio = shioriContrastRatio(
    ShioriGardenTokens.obsidianInk,
    background,
  );
  final double lightRatio = shioriContrastRatio(
    ShioriGardenTokens.pureWhite,
    background,
  );
  return darkRatio >= lightRatio
      ? ShioriGardenTokens.obsidianInk
      : ShioriGardenTokens.pureWhite;
}
