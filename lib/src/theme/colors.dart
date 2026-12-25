import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Named botanical and Art Nouveau pigments forming the foundation of Shiori UI.
abstract final class ShioriGardenTokens {
  // Mucha Garden (Daylight)
  static const Color forest = Color(0xFF2D5016);
  static const Color ivory = Color(0xFFF5F0E1);
  static const Color softIvory = Color(0xFFFAF7EF);
  static const Color gold = Color(0xFFC9A227);
  static const Color wisteria = Color(0xFF8B6DB5);
  static const Color leaf = Color(0xFF4A7C3F);
  static const Color springShoot = Color(0xFF4BC542);
  static const Color berryRose = Color(0xFF9E3342);
  static const Color amberSap = Color(0xFFB87A1E);

  // Moonlight Conservatory (Dark)
  static const Color absintheNight = Color(0xFF111612);
  static const Color conservatoryMoss = Color(0xFF182019);
  static const Color pavilionNight = Color(0xFF202A21);
  static const Color gildedBrass = Color(0xFFD8B44A);
  static const Color moonIris = Color(0xFFC8BAFF);
  static const Color nightSage = Color(0xFFBDCAAB);

  // Tiffany Peacock
  static const Color peacockTeal = Color(0xFF195B5F);
  static const Color favrileGold = Color(0xFFD4A024);
  static const Color opalVellum = Color(0xFFF4F1E4);
  static const Color dragonflyViolet = Color(0xFF7A62A8);

  // Autumn Sarah
  static const Color sarahBurgundy = Color(0xFF6E2635);
  static const Color burnishedCopper = Color(0xFFC8922A);
  static const Color champagneParchment = Color(0xFFF7EFE2);
  static const Color oliveVine = Color(0xFF566B30);
  static const Color sepiaInk = Color(0xFF2E2218);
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

/// Picks either dark obsidian-forest ink or soft ivory for foreground content
/// placed over a solid [background] color, maximizing WCAG contrast.
Color shioriOnSolidColor(Color background) {
  final double darkRatio = shioriContrastRatio(
    ShioriGardenTokens.absintheNight,
    background,
  );
  final double lightRatio = shioriContrastRatio(
    ShioriGardenTokens.softIvory,
    background,
  );
  return darkRatio >= lightRatio
      ? ShioriGardenTokens.absintheNight
      : ShioriGardenTokens.softIvory;
}
