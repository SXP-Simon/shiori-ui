import 'package:flutter/painting.dart';

import 'palette.dart';

/// Continuous-curvature corner scale designed for `RoundedSuperellipseBorder`.
abstract final class ShioriCorner {
  static const double none = 0;
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double xxl = 28;
  static const double full = 999;

  /// Selects a harmonious corner radius that never exceeds one third of [shortestSide].
  static double fit(double shortestSide) {
    final limit = shortestSide / 3;
    if (limit >= xxl) return xxl;
    if (limit >= xl) return xl;
    if (limit >= lg) return lg;
    if (limit >= md) return md;
    if (limit >= sm) return sm;
    if (limit >= xs) return xs;
    return none;
  }
}

/// Prebuilt `BorderRadius` tokens corresponding to [ShioriCorner].
abstract final class ShioriRadius {
  static const BorderRadius none = BorderRadius.zero;
  static const BorderRadius xs = BorderRadius.all(Radius.circular(ShioriCorner.xs));
  static const BorderRadius sm = BorderRadius.all(Radius.circular(ShioriCorner.sm));
  static const BorderRadius md = BorderRadius.all(Radius.circular(ShioriCorner.md));
  static const BorderRadius lg = BorderRadius.all(Radius.circular(ShioriCorner.lg));
  static const BorderRadius xl = BorderRadius.all(Radius.circular(ShioriCorner.xl));
  static const BorderRadius xxl = BorderRadius.all(Radius.circular(ShioriCorner.xxl));
  static const BorderRadius full = BorderRadius.all(Radius.circular(ShioriCorner.full));

  static BorderRadius all(double radius) => BorderRadius.circular(radius);

  static BorderRadius vertical({double top = 0, double bottom = 0}) =>
      BorderRadius.vertical(
        top: Radius.circular(top),
        bottom: Radius.circular(bottom),
      );
}

/// Builders for Flutter's native continuous-curvature `RoundedSuperellipseBorder`.
abstract final class ShioriShape {
  static RoundedSuperellipseBorder squircle(
    double radius, {
    BorderSide side = BorderSide.none,
  }) => RoundedSuperellipseBorder(
    borderRadius: BorderRadius.circular(radius),
    side: side,
  );

  static RoundedSuperellipseBorder fromRadius(
    BorderRadius borderRadius, {
    BorderSide side = BorderSide.none,
  }) => RoundedSuperellipseBorder(borderRadius: borderRadius, side: side);

  static RoundedSuperellipseBorder xs({BorderSide side = BorderSide.none}) =>
      RoundedSuperellipseBorder(borderRadius: ShioriRadius.xs, side: side);

  static RoundedSuperellipseBorder sm({BorderSide side = BorderSide.none}) =>
      RoundedSuperellipseBorder(borderRadius: ShioriRadius.sm, side: side);

  static RoundedSuperellipseBorder md({BorderSide side = BorderSide.none}) =>
      RoundedSuperellipseBorder(borderRadius: ShioriRadius.md, side: side);

  static RoundedSuperellipseBorder lg({BorderSide side = BorderSide.none}) =>
      RoundedSuperellipseBorder(borderRadius: ShioriRadius.lg, side: side);

  static RoundedSuperellipseBorder xl({BorderSide side = BorderSide.none}) =>
      RoundedSuperellipseBorder(borderRadius: ShioriRadius.xl, side: side);

  static RoundedSuperellipseBorder xxl({BorderSide side = BorderSide.none}) =>
      RoundedSuperellipseBorder(borderRadius: ShioriRadius.xxl, side: side);

  static RoundedSuperellipseBorder pill({BorderSide side = BorderSide.none}) =>
      RoundedSuperellipseBorder(borderRadius: ShioriRadius.full, side: side);
}

/// Layered editorial paper shadows tuned per brightness.
abstract final class ShioriShadows {
  /// Subtle resting shadow for cards and paper sheets.
  static List<BoxShadow> card(ShioriColorScheme colors) => <BoxShadow>[
    BoxShadow(
      color: colors.surfaceShadow.withValues(alpha: colors.isDark ? 0.28 : 0.06),
      blurRadius: 3,
      offset: const Offset(0, 1),
    ),
    BoxShadow(
      color: colors.surfaceShadow.withValues(alpha: colors.isDark ? 0.36 : 0.07),
      blurRadius: 18,
      spreadRadius: -4,
      offset: const Offset(0, 6),
    ),
  ];

  /// Medium shadow for interactive console panels and toolbars.
  static List<BoxShadow> panel(ShioriColorScheme colors) => <BoxShadow>[
    BoxShadow(
      color: colors.surfaceShadow.withValues(alpha: colors.isDark ? 0.34 : 0.07),
      blurRadius: 6,
      spreadRadius: -2,
      offset: const Offset(0, 2),
    ),
    BoxShadow(
      color: colors.surfaceShadow.withValues(alpha: colors.isDark ? 0.48 : 0.09),
      blurRadius: 24,
      spreadRadius: -8,
      offset: const Offset(0, 10),
    ),
  ];

  /// Elevated shadow for floating docks, toasts, popovers, and command palettes.
  static List<BoxShadow> floating(ShioriColorScheme colors) => <BoxShadow>[
    BoxShadow(
      color: colors.surfaceShadow.withValues(alpha: colors.isDark ? 0.45 : 0.08),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: colors.surfaceShadow.withValues(alpha: colors.isDark ? 0.60 : 0.14),
      blurRadius: 36,
      spreadRadius: -8,
      offset: const Offset(0, 16),
    ),
  ];
}
