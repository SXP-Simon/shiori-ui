import 'package:flutter/widgets.dart';

import 'color_scheme.dart';

/// Generous editorial spacing rhythm for Art Nouveau layouts.
abstract final class ShioriSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double cardPadding = 36.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;
  static const double sectionGap = 96.0;
  static const double grandGap = 128.0;
  static const double pageMaxWidth = 1080.0;
}

/// Organic corner radii inspired by pressed botanicals, arches, and medallions.
abstract final class ShioriRadius {
  static const double pill = 999.0;
  static const double card = 32.0;
  static const double frame = 48.0;
  static const double alcove = 28.0;
  static const double petal = 20.0;
  static const double seed = 10.0;

  static const BorderRadius pillBorder = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius cardBorder = BorderRadius.all(Radius.circular(card));
  static const BorderRadius frameBorder =
      BorderRadius.all(Radius.circular(frame));
  static const BorderRadius alcoveBorder =
      BorderRadius.all(Radius.circular(alcove));
  static const BorderRadius petalBorder =
      BorderRadius.all(Radius.circular(petal));
  static const BorderRadius seedBorder = BorderRadius.all(Radius.circular(seed));
}

/// Luminous shadows and soft botanical blooms calibrated for light and dark themes.
abstract final class ShioriShadows {
  /// Soft diffused ambient float with a subtle crisp contact shadow.
  static List<BoxShadow> softForest(ShioriColorScheme colors) {
    return <BoxShadow>[
      BoxShadow(
        color: colors.auraForest,
        blurRadius: 22.0,
        offset: const Offset(0.0, 6.0),
      ),
      BoxShadow(
        color: colors.auraForest.withValues(
          alpha: (colors.auraForest.a * 0.5).clamp(0.0, 1.0),
        ),
        blurRadius: 4.0,
        offset: const Offset(0.0, 1.0),
      ),
    ];
  }

  /// Clean luminous radial aura for focused and highlighted elements.
  static List<BoxShadow> goldBloom(
    ShioriColorScheme colors, {
    double intensity = 1.0,
  }) {
    final double factor = intensity.clamp(0.0, 2.0);
    return <BoxShadow>[
      BoxShadow(
        color: colors.auraGold.withValues(
          alpha: (colors.auraGold.a * factor).clamp(0.0, 1.0),
        ),
        blurRadius: 24.0,
      ),
      BoxShadow(
        color: colors.auraGold.withValues(
          alpha: (colors.auraGold.a * 0.45 * factor).clamp(0.0, 1.0),
        ),
        blurRadius: 8.0,
      ),
    ];
  }

  /// Crisp radial floral bloom for secondary highlights and selections.
  static List<BoxShadow> wisteriaBloom(
    ShioriColorScheme colors, {
    double intensity = 1.0,
  }) {
    final double factor = intensity.clamp(0.0, 2.0);
    return <BoxShadow>[
      BoxShadow(
        color: colors.auraWisteria.withValues(
          alpha: (colors.auraWisteria.a * factor).clamp(0.0, 1.0),
        ),
        blurRadius: 24.0,
      ),
      BoxShadow(
        color: colors.auraWisteria.withValues(
          alpha: (colors.auraWisteria.a * 0.45 * factor).clamp(0.0, 1.0),
        ),
        blurRadius: 8.0,
      ),
    ];
  }

  /// Deep smooth modern modal elevation for dialogs, popovers, and floating panels.
  static List<BoxShadow> floatingConservatory(ShioriColorScheme colors) {
    return <BoxShadow>[
      BoxShadow(
        color: colors.auraForest,
        blurRadius: 36.0,
        offset: const Offset(0.0, 14.0),
      ),
      BoxShadow(
        color: colors.auraForest.withValues(
          alpha: (colors.auraForest.a * 0.55).clamp(0.0, 1.0),
        ),
        blurRadius: 10.0,
        offset: const Offset(0.0, 3.0),
      ),
    ];
  }

  /// Smoothly interpolates between two shadow lists.
  static List<BoxShadow> lerpList(
    List<BoxShadow> a,
    List<BoxShadow> b,
    double t,
  ) {
    return BoxShadow.lerpList(a, b, t) ?? const <BoxShadow>[];
  }
}
