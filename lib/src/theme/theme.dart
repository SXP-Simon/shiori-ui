import 'package:flutter/widgets.dart';

import 'palette.dart';
import 'typography.dart';

/// Hierarchical surface elevation levels. Nested surfaces automatically step
/// forward via [ShioriSurfaceScope] so dark mode always lifts upward instead
/// of sinking back into shadow.
enum ShioriSurfaceLevel {
  page,
  card,
  block,
  inset;

  ShioriSurfaceLevel get next => switch (this) {
    ShioriSurfaceLevel.page => ShioriSurfaceLevel.card,
    ShioriSurfaceLevel.card => ShioriSurfaceLevel.block,
    ShioriSurfaceLevel.block || ShioriSurfaceLevel.inset => ShioriSurfaceLevel.inset,
  };

  Color colorOf(ShioriColorScheme colors) => switch (this) {
    ShioriSurfaceLevel.page => colors.background,
    ShioriSurfaceLevel.card => colors.card,
    ShioriSurfaceLevel.block => colors.muted,
    ShioriSurfaceLevel.inset => colors.inset,
  };
}

/// Propagates the enclosing [ShioriSurfaceLevel] to descendants.
class ShioriSurfaceScope extends InheritedWidget {
  const ShioriSurfaceScope({
    super.key,
    required this.level,
    required super.child,
  });

  final ShioriSurfaceLevel level;

  static ShioriSurfaceLevel of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShioriSurfaceScope>()?.level ??
      ShioriSurfaceLevel.page;

  @override
  bool updateShouldNotify(ShioriSurfaceScope oldWidget) =>
      level != oldWidget.level;
}

/// Complete theme object consumed across `shiori_ui` components.
@immutable
class ShioriThemeData {
  const ShioriThemeData({
    required this.colorScheme,
    required this.typography,
    this.preset = ShioriThemePreset.washi,
    this.usePaperGrain = true,
    this.useGlassChrome = true,
  });

  final ShioriColorScheme colorScheme;
  final ShioriTypography typography;
  final ShioriThemePreset preset;
  final bool usePaperGrain;
  final bool useGlassChrome;

  Brightness get brightness => colorScheme.brightness;
  bool get isDark => colorScheme.isDark;

  factory ShioriThemeData.fromPreset(
    ShioriThemePreset preset, {
    Brightness brightness = Brightness.light,
    ShioriTypography? typography,
    bool usePaperGrain = true,
    bool useGlassChrome = true,
  }) {
    final scheme = ShioriColorScheme.fromPreset(preset, brightness: brightness);
    final resolvedType =
        (typography ??
                ShioriTypography.standard(
                  foreground: scheme.foreground,
                  muted: scheme.mutedForeground,
                ))
            .applyColor(scheme.foreground, scheme.mutedForeground);
    return ShioriThemeData(
      colorScheme: scheme,
      typography: resolvedType,
      preset: preset,
      usePaperGrain: usePaperGrain,
      useGlassChrome: useGlassChrome,
    );
  }

  factory ShioriThemeData.fromSeed({
    required Color seedColor,
    Brightness brightness = Brightness.light,
    ShioriColorStyle style = ShioriColorStyle.editorial,
    ShioriThemePreset preset = ShioriThemePreset.washi,
    ShioriTypography? typography,
    bool usePaperGrain = true,
    bool useGlassChrome = true,
  }) {
    final scheme = ShioriColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
      style: style,
    );
    final resolvedType =
        (typography ??
                ShioriTypography.standard(
                  foreground: scheme.foreground,
                  muted: scheme.mutedForeground,
                ))
            .applyColor(scheme.foreground, scheme.mutedForeground);
    return ShioriThemeData(
      colorScheme: scheme,
      typography: resolvedType,
      preset: preset,
      usePaperGrain: usePaperGrain,
      useGlassChrome: useGlassChrome,
    );
  }

  ShioriThemeData copyWith({
    ShioriColorScheme? colorScheme,
    ShioriTypography? typography,
    ShioriThemePreset? preset,
    bool? usePaperGrain,
    bool? useGlassChrome,
  }) {
    final scheme = colorScheme ?? this.colorScheme;
    final resolvedType = typography ??
        this.typography.applyColor(scheme.foreground, scheme.mutedForeground);
    return ShioriThemeData(
      colorScheme: scheme,
      typography: resolvedType,
      preset: preset ?? this.preset,
      usePaperGrain: usePaperGrain ?? this.usePaperGrain,
      useGlassChrome: useGlassChrome ?? this.useGlassChrome,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShioriThemeData &&
          colorScheme == other.colorScheme &&
          preset == other.preset &&
          usePaperGrain == other.usePaperGrain &&
          useGlassChrome == other.useGlassChrome &&
          typography.serifFontFamily == other.typography.serifFontFamily &&
          typography.sansFontFamily == other.typography.sansFontFamily &&
          typography.monoFontFamily == other.typography.monoFontFamily &&
          typography.pixelFontFamily == other.typography.pixelFontFamily;

  @override
  int get hashCode => Object.hash(
    colorScheme,
    preset,
    usePaperGrain,
    useGlassChrome,
    typography.serifFontFamily,
    typography.sansFontFamily,
    typography.monoFontFamily,
    typography.pixelFontFamily,
  );
}

final ShioriThemeData _fallbackLightTheme =
    ShioriThemeData.fromPreset(ShioriThemePreset.washi, brightness: Brightness.light);
final ShioriThemeData _fallbackDarkTheme =
    ShioriThemeData.fromPreset(ShioriThemePreset.washi, brightness: Brightness.dark);

/// Inherited theme provider for `shiori_ui`. Falls back gracefully to the
/// `washi` preset so individual widgets can render safely in isolation.
class ShioriTheme extends InheritedWidget {
  const ShioriTheme({
    super.key,
    required this.data,
    required super.child,
  });

  final ShioriThemeData data;

  static ShioriThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShioriTheme>()?.data;

  static ShioriThemeData of(BuildContext context) {
    final theme = maybeOf(context);
    if (theme != null) return theme;
    final brightness =
        MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light;
    return brightness == Brightness.dark
        ? _fallbackDarkTheme
        : _fallbackLightTheme;
  }

  @override
  bool updateShouldNotify(ShioriTheme oldWidget) => data != oldWidget.data;
}

/// Concise theme accessors on [BuildContext].
extension ShioriBuildContext on BuildContext {
  ShioriThemeData get shiori => ShioriTheme.of(this);
  ShioriColorScheme get colors => shiori.colorScheme;
  ShioriTypography get shioriText => shiori.typography;
  ShioriSurfaceLevel get surfaceLevel => ShioriSurfaceScope.of(this);
  ShioriSurfaceLevel get raisedSurfaceLevel => surfaceLevel.next;
}
