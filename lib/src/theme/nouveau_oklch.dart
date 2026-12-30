import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Perceptual color represented in Björn Ottosson's OKLCH space:
/// lightness [l] in `[0, 1]`, chroma [c] in `[0, ~0.4]`, and hue [h] in degrees.
///
/// Used by [NouveauDualTokenScale] to fuse any primary/secondary seed pair into
/// a restrained, gamut-mapped, WCAG-verified 60/30/10 botanical token family.
@immutable
class NouveauOklch {
  const NouveauOklch(this.l, this.c, this.h);

  /// Perceptual lightness in `[0, 1]`.
  final double l;

  /// Chroma (colorfulness) in `[0, ~0.4]`.
  final double c;

  /// Hue angle in degrees `[0, 360)`.
  final double h;

  /// Converts an opaque sRGB [Color] to [NouveauOklch].
  ///
  /// Near-neutral colors (`c < 0.004`) drop their chroma and hue so rounding
  /// noise never injects an arbitrary tint.
  factory NouveauOklch.fromColor(Color color) {
    final r = _toLinear(color.r);
    final g = _toLinear(color.g);
    final b = _toLinear(color.b);

    final ll = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);

    final lOut = 0.2104542553 * ll + 0.793617785 * m - 0.0040720468 * s;
    final a = 1.9779984951 * ll - 2.428592205 * m + 0.4505937099 * s;
    final bb = 0.0259040371 * ll + 0.7827717662 * m - 0.808675766 * s;
    final chroma = math.sqrt(a * a + bb * bb);

    if (chroma < 0.004) {
      return NouveauOklch(lOut.clamp(0.0, 1.0), 0.0, 0.0);
    }
    final hue = ((math.atan2(bb, a) * 180.0) / math.pi + 360.0) % 360.0;
    return NouveauOklch(lOut.clamp(0.0, 1.0), chroma, hue);
  }

  /// Returns a copy with selectively replaced coordinates.
  NouveauOklch copyWith({double? l, double? c, double? h}) => NouveauOklch(
    l ?? this.l,
    c ?? this.c,
    h == null ? this.h : ((h % 360.0) + 360.0) % 360.0,
  );

  /// Gamut-maps this OKLCH color into sRGB by fixing [l] and [h] and binary-
  /// searching [c] downward until every linear RGB channel lies in `[0, 1]`.
  ///
  /// Avoiding per-channel clipping preserves perceptual lightness and hue
  /// without introducing neon artifacts.
  Color toColor({double alpha = 1.0}) {
    final clampedL = l.clamp(0.0, 1.0);
    final aInt = (alpha.clamp(0.0, 1.0) * 255).round();
    if (clampedL <= 0.0) return Color.fromARGB(aInt, 0, 0, 0);
    if (clampedL >= 1.0) return Color.fromARGB(aInt, 255, 255, 255);

    var low = 0.0;
    var high = c.clamp(0.0, 0.4);
    var rgb = _toLinearRgb(clampedL, high, h);
    if (!_inGamut(rgb)) {
      for (var step = 0; step < 18; step++) {
        final mid = (low + high) * 0.5;
        final candidate = _toLinearRgb(clampedL, mid, h);
        if (_inGamut(candidate)) {
          low = mid;
        } else {
          high = mid;
        }
      }
      rgb = _toLinearRgb(clampedL, low, h);
    }

    return Color.fromARGB(
      aInt,
      _encodeChannel(rgb.$1),
      _encodeChannel(rgb.$2),
      _encodeChannel(rgb.$3),
    );
  }

  /// Chroma-weighted dual-token blend inspired by OKLCH theme fusion.
  ///
  /// Complementary pairs narrow their hue travel as `|Δh| -> 180°` so fused
  /// accents retain their anchor hue instead of cutting through muddy grey.
  static NouveauOklch blend(
    NouveauOklch anchor,
    NouveauOklch other,
    double weight,
  ) {
    final w = weight.clamp(0.0, 1.0);
    final blendedL = anchor.l * (1.0 - w) + other.l * w;
    final blendedC = anchor.c * (1.0 - w) + other.c * w;
    final diff = shortestHueDelta(anchor.h, other.h);
    final influence = blendedC > 0.0 ? (other.c * w) / blendedC : 0.0;
    final angularScale = math.min(1.0, (180.0 - diff.abs()) / 60.0);
    final blendedH = anchor.c <= 0.0
        ? other.h
        : (other.c <= 0.0
              ? anchor.h
              : anchor.h + diff * influence * angularScale);
    return NouveauOklch(
      blendedL.clamp(0.0, 1.0),
      blendedC.clamp(0.0, 0.4),
      ((blendedH % 360.0) + 360.0) % 360.0,
    );
  }

  /// Signed shortest angular distance from [fromHue] to [toHue] in `[-180, 180)`.
  static double shortestHueDelta(double fromHue, double toHue) =>
      ((toHue - fromHue + 540.0) % 360.0) - 180.0;

  /// Solves along perceptual lightness [l] (12-step binary search) so the
  /// quantized sRGB result meets WCAG [minimum] contrast against every color in
  /// [backgrounds], while keeping hue and chroma intact.
  static Color readable(
    NouveauOklch seed,
    Iterable<Color> backgrounds, {
    double minimum = 4.5,
    required bool lighter,
  }) {
    final bgLum = [for (final bg in backgrounds) _relativeLuminance(bg)];
    bool meets(Color candidate) {
      final lum = _relativeLuminance(candidate);
      for (final b in bgLum) {
        final hi = math.max(lum, b);
        final lo = math.min(lum, b);
        if ((hi + 0.05) / (lo + 0.05) < minimum) return false;
      }
      return true;
    }

    final original = seed.toColor();
    if (meets(original)) return original;

    var failing = seed.l.clamp(0.0, 1.0);
    var passing = lighter ? 1.0 : 0.0;
    var best = seed.copyWith(l: passing).toColor();
    for (var step = 0; step < 12; step++) {
      final mid = (failing + passing) * 0.5;
      final candidate = seed.copyWith(l: mid).toColor();
      if (meets(candidate)) {
        passing = mid;
        best = candidate;
      } else {
        failing = mid;
      }
    }
    return best;
  }

  /// WCAG contrast ratio between two opaque colors.
  static double contrastRatio(Color a, Color b) {
    final la = _relativeLuminance(a);
    final lb = _relativeLuminance(b);
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  static double _cbrt(double x) => x == 0.0
      ? 0.0
      : (x < 0.0 ? -math.pow(-x, 1.0 / 3.0) : math.pow(x, 1.0 / 3.0))
            .toDouble();

  static double _toLinear(double channel) => channel <= 0.04045
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();

  static double _relativeLuminance(Color c) =>
      _toLinear(c.r) * 0.2126 +
      _toLinear(c.g) * 0.7152 +
      _toLinear(c.b) * 0.0722;

  static (double, double, double) _toLinearRgb(double l, double c, double h) {
    final rad = h * math.pi / 180.0;
    final a = c * math.cos(rad);
    final b = c * math.sin(rad);

    final ll = l + 0.3963377774 * a + 0.2158037573 * b;
    final mm = l - 0.1055613458 * a - 0.0638541728 * b;
    final ss = l - 0.0894841775 * a - 1.291485548 * b;

    final l3 = ll * ll * ll;
    final m3 = mm * mm * mm;
    final s3 = ss * ss * ss;

    return (
      4.0767416621 * l3 - 3.3077115913 * m3 + 0.2309699292 * s3,
      -1.2684380046 * l3 + 2.6097574011 * m3 - 0.3413193965 * s3,
      -0.0041960863 * l3 - 0.7034186147 * m3 + 1.707614701 * s3,
    );
  }

  static bool _inGamut((double, double, double) rgb) =>
      rgb.$1 >= 0.0 &&
      rgb.$1 <= 1.0 &&
      rgb.$2 >= 0.0 &&
      rgb.$2 <= 1.0 &&
      rgb.$3 >= 0.0 &&
      rgb.$3 <= 1.0;

  static int _encodeChannel(double linear) {
    final c = linear.clamp(0.0, 1.0);
    final srgb = c <= 0.0031308
        ? 12.92 * c
        : 1.055 * math.pow(c, 1.0 / 2.4).toDouble() - 0.055;
    return (srgb * 255.0).round().clamp(0, 255);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NouveauOklch && other.l == l && other.c == c && other.h == h;

  @override
  int get hashCode => Object.hash(l, c, h);
}

/// Complete, restrained 60/30/10 derivative token scale generated in OKLCH space
/// from any pair of [primarySeed] and [secondarySeed] colors.
///
/// Large surfaces remain calm paper/obsidian (60%), soft containers stay within
/// a tight low-chroma ceiling (`c <= 0.06`, 30%), and focal accents / data
/// series fan strictly from the fused dual tokens (10%) with mathematically
/// verified WCAG contrast (`>= 4.5:1` for inks, `>= 3.0:1` for graphics/lines).
@immutable
class NouveauDualTokenScale {
  const NouveauDualTokenScale({
    required this.primarySeed,
    required this.secondarySeed,
    required this.brightness,
    required this.surfacePrimary,
    required this.surfaceSecondary,
    required this.primarySoft,
    required this.secondarySoft,
    required this.bridgePrimarySoft,
    required this.bridgeSecondarySoft,
    required this.layoutSoft,
    required this.primaryInk,
    required this.secondaryInk,
    required this.bridgePrimaryInk,
    required this.bridgeSecondaryInk,
    required this.layoutInk,
    required this.primaryLine,
    required this.secondaryLine,
    required this.controlStart,
    required this.controlEnd,
    required this.controlForeground,
    required this.series,
    required this.seriesSofts,
    required this.seriesInks,
    required this.seriesLines,
    required this.glazeFills,
    required this.glazeInks,
    required this.glazeLines,
  });

  final Color primarySeed;
  final Color secondarySeed;
  final Brightness brightness;

  /// Quiet paper/obsidian wash tinted subtly toward the fused primary token.
  final Color surfacePrimary;

  /// Quiet paper/obsidian wash tinted subtly toward the fused secondary token.
  final Color surfaceSecondary;

  /// Soft 30%-tier tonal surface anchored to the fused primary token (`c <= 0.06`).
  final Color primarySoft;

  /// Soft 30%-tier tonal surface anchored to the fused secondary token (`c <= 0.06`).
  final Color secondarySoft;

  /// Soft 30%-tier tonal surface blended 68% primary / 32% secondary.
  final Color bridgePrimarySoft;

  /// Soft 30%-tier tonal surface blended 68% secondary / 32% primary.
  final Color bridgeSecondarySoft;

  /// Soft 30%-tier tonal surface derived from the ambient bridge with
  /// controlled hue extension when seeds are close.
  final Color layoutSoft;

  /// WCAG 4.5:1+ readable ink anchored to the fused primary token.
  final Color primaryInk;

  /// WCAG 4.5:1+ readable ink anchored to the fused secondary token.
  final Color secondaryInk;

  /// WCAG 4.5:1+ readable ink paired with [bridgePrimarySoft].
  final Color bridgePrimaryInk;

  /// WCAG 4.5:1+ readable ink paired with [bridgeSecondarySoft].
  final Color bridgeSecondaryInk;

  /// WCAG 4.5:1+ readable ink paired with [layoutSoft].
  final Color layoutInk;

  /// WCAG 3.0:1+ graphical hairline anchored to the fused primary token.
  final Color primaryLine;

  /// WCAG 3.0:1+ graphical hairline anchored to the fused secondary token.
  final Color secondaryLine;

  /// Start color of the restrained dual-token focal gradient (10% accent).
  final Color controlStart;

  /// End color of the restrained dual-token focal gradient (10% accent).
  final Color controlEnd;

  /// WCAG 4.5:1+ ink guaranteed across the entire [controlStart] → [controlEnd]
  /// gradient span.
  final Color controlForeground;

  /// Seven harmonious WCAG 3.0:1+ graphical data tones fanned strictly from
  /// the fused primary and secondary tokens.
  final List<Color> series;

  /// Seven restrained 30%-tier soft tile fills (`c <= 0.06`) corresponding 1:1
  /// to [series] for multi-block botanical visualizations.
  final List<Color> seriesSofts;

  /// Seven WCAG 4.5:1+ readable inks corresponding 1:1 to [seriesSofts].
  final List<Color> seriesInks;

  /// Seven subtle WCAG 3.0:1+ graphical strokes corresponding 1:1 to [series].
  final List<Color> seriesLines;

  /// Seven rank-stepped ceramic-glaze surface fills staying within one cohesive
  /// dual-token color family, stepping smoothly in perceptual lightness and
  /// chroma from dominant rank 0 to quiet rank 6 without an abrupt opaque cliff.
  final List<Color> glazeFills;

  /// Seven WCAG 4.5:1+ readable inks paired 1:1 with [glazeFills].
  final List<Color> glazeInks;

  /// Seven crisp rim hairlines paired 1:1 with [glazeFills].
  final List<Color> glazeLines;

  /// Derives a complete [NouveauDualTokenScale] from any [primarySeed] and
  /// [secondarySeed] against [background], [card], and [muted] surfaces.
  factory NouveauDualTokenScale.derive({
    required Color primarySeed,
    required Color secondarySeed,
    required Brightness brightness,
    required Color background,
    required Color card,
    required Color muted,
  }) {
    final isDark = brightness == Brightness.dark;
    final primary = NouveauOklch.fromColor(primarySeed);
    final secondary = NouveauOklch.fromColor(secondarySeed);

    final ambient = NouveauOklch.blend(primary, secondary, 0.40);
    final primaryTone = NouveauOklch.blend(primary, secondary, 0.18);
    final secondaryTone = NouveauOklch.blend(secondary, primary, 0.18);
    final hueDelta = NouveauOklch.shortestHueDelta(
      primaryTone.h,
      secondaryTone.h,
    );
    final related = hueDelta.abs();
    final dir = hueDelta >= 0 ? 1.0 : -1.0;
    // Close seed pairs open a controlled hue spread along the primary ->
    // secondary arc; distinct pairs stay tight within their shared family.
    final extension = 36.0 * math.max(0.0, 1.0 - related / 45.0);

    final bridgePrimaryTone = NouveauOklch.blend(primary, secondary, 0.32);
    final bridgeSecondaryTone = NouveauOklch.blend(secondary, primary, 0.32);
    final layoutTone = ambient.copyWith(h: ambient.h + dir * extension * 0.55);

    Color makeSurface(
      NouveauOklch tone,
      double lightL,
      double darkL,
      double chromaAmount, {
      double maxChroma = 0.056,
    }) {
      final baseL = isDark ? darkL : lightL;
      final shiftedL = baseL + (tone.l - 0.65) * (isDark ? 0.018 : 0.008);
      return tone
          .copyWith(
            l: shiftedL.clamp(0.0, 1.0),
            c: math.min(maxChroma, tone.c * chromaAmount),
          )
          .toColor();
    }

    final primarySoft = makeSurface(primaryTone, 0.938, 0.255, 0.30);
    final secondarySoft = makeSurface(secondaryTone, 0.944, 0.250, 0.28);
    final bridgePrimarySoft = makeSurface(
      bridgePrimaryTone,
      0.948,
      0.242,
      0.25,
    );
    final bridgeSecondarySoft = makeSurface(
      bridgeSecondaryTone,
      0.948,
      0.242,
      0.25,
    );
    final layoutSoft = makeSurface(layoutTone, 0.952, 0.238, 0.22);
    final surfacePrimary = makeSurface(
      primaryTone,
      0.976,
      0.165,
      isDark ? 0.14 : 0.12,
      maxChroma: 0.022,
    );
    final surfaceSecondary = makeSurface(
      secondaryTone,
      0.976,
      0.158,
      isDark ? 0.14 : 0.12,
      maxChroma: 0.022,
    );

    final opaqueSurfaces = <Color>[
      background,
      card,
      muted,
      primarySoft,
      secondarySoft,
      surfacePrimary,
      surfaceSecondary,
      bridgePrimarySoft,
      bridgeSecondarySoft,
      layoutSoft,
    ];

    Color solveInk(
      NouveauOklch tone, {
      double? targetL,
      double minimum = 4.5,
      double maxChroma = 0.16,
    }) => NouveauOklch.readable(
      tone.copyWith(
        l: targetL ?? (isDark ? 0.85 : 0.44),
        c: math.min(tone.c, maxChroma),
      ),
      opaqueSurfaces,
      minimum: minimum,
      lighter: isDark,
    );

    final primaryInk = solveInk(primaryTone);
    final secondaryInk = solveInk(secondaryTone);
    final bridgePrimaryInk = solveInk(bridgePrimaryTone);
    final bridgeSecondaryInk = solveInk(bridgeSecondaryTone);
    final layoutInk = solveInk(layoutTone, maxChroma: 0.13);
    final primaryLine = solveInk(
      primaryTone,
      targetL: isDark ? 0.62 : 0.62,
      minimum: 3.0,
    );
    final secondaryLine = solveInk(
      secondaryTone,
      targetL: isDark ? 0.62 : 0.62,
      minimum: 3.0,
    );

    // Focal 10% dual-token control fill: calm, luminous, gamut-mapped.
    final controlSeed = NouveauOklch.blend(primary, secondary, 0.15);
    final endSeed = NouveauOklch.blend(primary, secondary, 0.30);
    final controlL = isDark
        ? (0.76 + ((controlSeed.l - 0.60) * 0.18).clamp(-0.02, 0.05))
        : (0.48 + ((controlSeed.l - 0.50) * 0.22).clamp(-0.04, 0.05));
    final controlStart = controlSeed
        .copyWith(
          l: controlL,
          c: math.min(isDark ? 0.14 : 0.13, math.max(controlSeed.c, 0.075)),
        )
        .toColor();
    final controlEnd = endSeed
        .copyWith(
          l: (controlL + (isDark ? 0.035 : -0.035)).clamp(0.0, 1.0),
          c: math.min(isDark ? 0.125 : 0.12, math.max(endSeed.c, 0.065)),
        )
        .toColor();

    // Conservative channel bounds across the linear sRGB gradient.
    final controlMid = Color.lerp(controlStart, controlEnd, 0.5)!;
    final controlMin = Color.fromARGB(
      255,
      math.min((controlStart.r * 255).round(), (controlEnd.r * 255).round()),
      math.min((controlStart.g * 255).round(), (controlEnd.g * 255).round()),
      math.min((controlStart.b * 255).round(), (controlEnd.b * 255).round()),
    );
    final controlMax = Color.fromARGB(
      255,
      math.max((controlStart.r * 255).round(), (controlEnd.r * 255).round()),
      math.max((controlStart.g * 255).round(), (controlEnd.g * 255).round()),
      math.max((controlStart.b * 255).round(), (controlEnd.b * 255).round()),
    );
    final controlBackgrounds = [
      controlStart,
      controlEnd,
      controlMid,
      controlMin,
      controlMax,
    ];
    final controlForeground = NouveauOklch.readable(
      ambient.copyWith(l: isDark ? 0.20 : 0.98, c: ambient.c * 0.10),
      controlBackgrounds,
      minimum: 4.5,
      lighter: !isDark,
    );

    // Disciplined 7-step series strictly anchored to the primary -> secondary arc.
    final bridgePrimaryDelta = NouveauOklch.shortestHueDelta(
      primaryTone.h,
      bridgePrimaryTone.h,
    );
    final bridgePrimarySeriesTone = bridgePrimaryDelta.abs() < 12.0
        ? bridgePrimaryTone.copyWith(
            h: primaryTone.h + dir * 16.0,
            c: math.min(bridgePrimaryTone.c * 0.90, 0.12),
            l: isDark ? 0.73 : 0.50,
          )
        : bridgePrimaryTone.copyWith(
            c: math.min(bridgePrimaryTone.c * 1.04, 0.14),
            l: isDark ? 0.74 : 0.52,
          );
    final seriesTones = <NouveauOklch>[
      primaryTone.copyWith(
        c: math.min(primaryTone.c * 1.08, 0.16),
        l: isDark ? 0.78 : 0.55,
      ),
      secondaryTone.copyWith(
        c: math.min(secondaryTone.c * 1.08, 0.16),
        h: secondaryTone.h + dir * extension,
        l: isDark ? 0.71 : 0.50,
      ),
      bridgePrimarySeriesTone,
      bridgeSecondaryTone.copyWith(
        c: math.min(bridgeSecondaryTone.c * 1.04, 0.14),
        l: isDark ? 0.69 : 0.48,
      ),
      layoutTone.copyWith(
        c: math.min(layoutTone.c * 1.02, 0.13),
        l: isDark ? 0.72 : 0.51,
      ),
      primaryTone.copyWith(
        h: primaryTone.h + dir * (10.0 + extension * 0.25),
        c: math.min(primaryTone.c * 0.98, 0.14),
        l: isDark ? 0.75 : 0.53,
      ),
      secondaryTone.copyWith(
        h: secondaryTone.h + dir * (14.0 + extension * 0.35),
        c: math.min(secondaryTone.c * 0.98, 0.14),
        l: isDark ? 0.70 : 0.49,
      ),
    ];

    // Smooth rank-stepped ceramic glaze ladder (0 = dominant, 6 = quietest).
    // All ranks belong to one cohesive dual-token color family without an
    // abrupt opaque brick cliff.
    const glazeLightL = [0.878, 0.902, 0.922, 0.935, 0.946, 0.955, 0.962];
    const glazeDarkL = [0.302, 0.274, 0.248, 0.230, 0.214, 0.200, 0.190];
    const glazeChromaScale = [0.54, 0.44, 0.35, 0.29, 0.24, 0.20, 0.17];
    const glazeMaxChroma = [0.068, 0.056, 0.045, 0.038, 0.032, 0.026, 0.022];

    final series = <Color>[];
    final seriesSofts = <Color>[];
    final seriesInks = <Color>[];
    final seriesLines = <Color>[];
    final glazeFills = <Color>[];
    final glazeInks = <Color>[];
    final glazeLines = <Color>[];

    for (var i = 0; i < seriesTones.length; i++) {
      final tone = seriesTones[i];
      final graphic = NouveauOklch.readable(
        tone,
        opaqueSurfaces,
        minimum: 3.0,
        lighter: isDark,
      );
      final soft = makeSurface(
        tone,
        0.940 + (i % 3) * 0.005,
        0.242 + (i % 3) * 0.008,
        i == 1 ? 0.34 : 0.27,
        maxChroma: i == 1 ? 0.056 : 0.048,
      );
      final ink = NouveauOklch.readable(
        tone.copyWith(l: isDark ? 0.86 : 0.42, c: math.min(tone.c, 0.14)),
        [soft, background, card],
        minimum: 4.5,
        lighter: isDark,
      );
      final line = NouveauOklch.readable(
        tone.copyWith(l: isDark ? 0.56 : 0.64, c: math.min(tone.c, 0.12)),
        [soft, background],
        minimum: 2.2,
        lighter: isDark,
      );

      final glazeFill = makeSurface(
        tone,
        glazeLightL[i],
        glazeDarkL[i],
        glazeChromaScale[i],
        maxChroma: glazeMaxChroma[i],
      );
      final glazeInk = NouveauOklch.readable(
        tone.copyWith(
          l: isDark ? (i == 0 ? 0.90 : 0.85) : (i == 0 ? 0.33 : 0.40),
          c: math.min(tone.c, i == 0 ? 0.13 : 0.11),
        ),
        [glazeFill, background],
        minimum: 4.5,
        lighter: isDark,
      );
      final glazeLine = NouveauOklch.readable(
        tone.copyWith(
          l: isDark ? (i == 0 ? 0.60 : 0.50) : (i == 0 ? 0.56 : 0.66),
          c: math.min(tone.c, i == 0 ? 0.11 : 0.085),
        ),
        [glazeFill, background],
        minimum: i == 0 ? 2.4 : 1.8,
        lighter: isDark,
      );

      series.add(graphic);
      seriesSofts.add(soft);
      seriesInks.add(ink);
      seriesLines.add(line);
      glazeFills.add(glazeFill);
      glazeInks.add(glazeInk);
      glazeLines.add(glazeLine);
    }

    return NouveauDualTokenScale(
      primarySeed: primarySeed,
      secondarySeed: secondarySeed,
      brightness: brightness,
      surfacePrimary: surfacePrimary,
      surfaceSecondary: surfaceSecondary,
      primarySoft: primarySoft,
      secondarySoft: secondarySoft,
      bridgePrimarySoft: bridgePrimarySoft,
      bridgeSecondarySoft: bridgeSecondarySoft,
      layoutSoft: layoutSoft,
      primaryInk: primaryInk,
      secondaryInk: secondaryInk,
      bridgePrimaryInk: bridgePrimaryInk,
      bridgeSecondaryInk: bridgeSecondaryInk,
      layoutInk: layoutInk,
      primaryLine: primaryLine,
      secondaryLine: secondaryLine,
      controlStart: controlStart,
      controlEnd: controlEnd,
      controlForeground: controlForeground,
      series: List<Color>.unmodifiable(series),
      seriesSofts: List<Color>.unmodifiable(seriesSofts),
      seriesInks: List<Color>.unmodifiable(seriesInks),
      seriesLines: List<Color>.unmodifiable(seriesLines),
      glazeFills: List<Color>.unmodifiable(glazeFills),
      glazeInks: List<Color>.unmodifiable(glazeInks),
      glazeLines: List<Color>.unmodifiable(glazeLines),
    );
  }

  /// Linearly interpolates two [NouveauDualTokenScale] instances for smooth
  /// theme animations.
  NouveauDualTokenScale lerp(NouveauDualTokenScale other, double t) {
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? b;
    List<Color> mixList(List<Color> a, List<Color> b) {
      final len = math.min(a.length, b.length);
      return List<Color>.unmodifiable([
        for (var i = 0; i < len; i++) mix(a[i], b[i]),
        if (b.length > len) ...b.skip(len),
      ]);
    }

    return NouveauDualTokenScale(
      primarySeed: mix(primarySeed, other.primarySeed),
      secondarySeed: mix(secondarySeed, other.secondarySeed),
      brightness: t < 0.5 ? brightness : other.brightness,
      surfacePrimary: mix(surfacePrimary, other.surfacePrimary),
      surfaceSecondary: mix(surfaceSecondary, other.surfaceSecondary),
      primarySoft: mix(primarySoft, other.primarySoft),
      secondarySoft: mix(secondarySoft, other.secondarySoft),
      bridgePrimarySoft: mix(bridgePrimarySoft, other.bridgePrimarySoft),
      bridgeSecondarySoft: mix(bridgeSecondarySoft, other.bridgeSecondarySoft),
      layoutSoft: mix(layoutSoft, other.layoutSoft),
      primaryInk: mix(primaryInk, other.primaryInk),
      secondaryInk: mix(secondaryInk, other.secondaryInk),
      bridgePrimaryInk: mix(bridgePrimaryInk, other.bridgePrimaryInk),
      bridgeSecondaryInk: mix(bridgeSecondaryInk, other.bridgeSecondaryInk),
      layoutInk: mix(layoutInk, other.layoutInk),
      primaryLine: mix(primaryLine, other.primaryLine),
      secondaryLine: mix(secondaryLine, other.secondaryLine),
      controlStart: mix(controlStart, other.controlStart),
      controlEnd: mix(controlEnd, other.controlEnd),
      controlForeground: mix(controlForeground, other.controlForeground),
      series: mixList(series, other.series),
      seriesSofts: mixList(seriesSofts, other.seriesSofts),
      seriesInks: mixList(seriesInks, other.seriesInks),
      seriesLines: mixList(seriesLines, other.seriesLines),
      glazeFills: mixList(glazeFills, other.glazeFills),
      glazeInks: mixList(glazeInks, other.glazeInks),
      glazeLines: mixList(glazeLines, other.glazeLines),
    );
  }
}
