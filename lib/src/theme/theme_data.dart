import 'package:flutter/widgets.dart';

import 'color_scheme.dart';
import 'typography.dart';

/// Controls how richly flourishes, borders, and filigrees are rendered.
enum ShioriOrnamentDensity {
  /// Minimal hairline rules and quiet corners for dense interfaces.
  subtle,

  /// Harmonious Art Nouveau framing suited to most screens.
  balanced,

  /// Full illuminated borders, flourishes, and gilded embellishments.
  opulent,
}

/// Aggregate configuration defining the visual language of a Shiori UI subtree.
@immutable
class ShioriThemeData {
  factory ShioriThemeData({
    ShioriColorScheme? colorScheme,
    ShioriTypography? typography,
    ShioriOrnamentDensity ornamentDensity = ShioriOrnamentDensity.subtle,
    bool enableShaders = true,
  }) {
    final ShioriColorScheme resolvedColors =
        colorScheme ?? ShioriColorScheme.muchaGarden();
    final ShioriTypography resolvedTypography =
        typography ??
        ShioriTypography.standard(
          ink: resolvedColors.ink,
          muted: resolvedColors.inkMuted,
        );
    return ShioriThemeData._(
      colorScheme: resolvedColors,
      typography: resolvedTypography,
      ornamentDensity: ornamentDensity,
      enableShaders: enableShaders,
    );
  }

  const ShioriThemeData._({
    required this.colorScheme,
    required this.typography,
    required this.ornamentDensity,
    required this.enableShaders,
  });

  /// Daylight Mucha Garden preset.
  factory ShioriThemeData.muchaLight() {
    return ShioriThemeData(
      colorScheme: ShioriColorScheme.muchaGarden(brightness: Brightness.light),
      ornamentDensity: ShioriOrnamentDensity.subtle,
    );
  }

  /// Moonlight Conservatory dark Mucha Garden preset.
  factory ShioriThemeData.muchaDark() {
    return ShioriThemeData(
      colorScheme: ShioriColorScheme.muchaGarden(brightness: Brightness.dark),
      ornamentDensity: ShioriOrnamentDensity.subtle,
    );
  }

  final ShioriColorScheme colorScheme;
  final ShioriTypography typography;
  final ShioriOrnamentDensity ornamentDensity;
  final bool enableShaders;

  /// Convenience getter reflecting [ShioriColorScheme.isDark].
  bool get isDark => colorScheme.isDark;

  ShioriThemeData copyWith({
    ShioriColorScheme? colorScheme,
    ShioriTypography? typography,
    ShioriOrnamentDensity? ornamentDensity,
    bool? enableShaders,
  }) {
    return ShioriThemeData._(
      colorScheme: colorScheme ?? this.colorScheme,
      typography: typography ?? this.typography,
      ornamentDensity: ornamentDensity ?? this.ornamentDensity,
      enableShaders: enableShaders ?? this.enableShaders,
    );
  }

  /// Linearly interpolates between two [ShioriThemeData] instances.
  static ShioriThemeData lerp(
    ShioriThemeData a,
    ShioriThemeData b,
    double t,
  ) {
    if (identical(a, b) || t == 0.0) return a;
    if (t == 1.0) return b;
    return ShioriThemeData._(
      colorScheme: ShioriColorScheme.lerp(a.colorScheme, b.colorScheme, t),
      typography: ShioriTypography.lerp(a.typography, b.typography, t),
      ornamentDensity: t < 0.5 ? a.ornamentDensity : b.ornamentDensity,
      enableShaders: t < 0.5 ? a.enableShaders : b.enableShaders,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShioriThemeData &&
        other.colorScheme == colorScheme &&
        other.typography == typography &&
        other.ornamentDensity == ornamentDensity &&
        other.enableShaders == enableShaders;
  }

  @override
  int get hashCode =>
      Object.hash(colorScheme, typography, ornamentDensity, enableShaders);
}
