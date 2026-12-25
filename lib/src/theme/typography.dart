import 'package:flutter/painting.dart';

/// Literary CJK-aware typography system combining serif display headings,
/// calm humanist sans body copy, monospace code, and pixel ticker accents.
class ShioriTypography {
  const ShioriTypography({
    required this.displayLarge,
    required this.displayMedium,
    required this.headlineLarge,
    required this.headlineMedium,
    required this.headlineSmall,
    required this.quote,
    required this.titleLarge,
    required this.titleMedium,
    required this.titleSmall,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
    required this.monoMedium,
    required this.monoSmall,
    required this.pixelDisplay,
    required this.pixelLabel,
    this.serifFontFamily,
    this.sansFontFamily,
    this.monoFontFamily,
    this.pixelFontFamily,
  });

  static const List<String> defaultSerifFallback = <String>[
    'Shippori Mincho B1',
    'Noto Serif SC',
    'Noto Serif CJK SC',
    'Songti SC',
    'Source Han Serif SC',
    'STSong',
    'Georgia',
    'serif',
  ];

  static const List<String> defaultSansFallback = <String>[
    'LXGW WenKai Screen',
    'Noto Sans SC',
    'Noto Sans CJK SC',
    'PingFang SC',
    'Hiragino Sans GB',
    'Microsoft YaHei',
    'sans-serif',
  ];

  static const List<String> defaultMonoFallback = <String>[
    'JetBrains Mono',
    'Cascadia Code',
    'SFMono-Regular',
    'Consolas',
    'Noto Sans Mono CJK SC',
    'Liberation Mono',
    'monospace',
  ];

  static const List<String> defaultPixelFallback = <String>[
    'DotGothic16',
    'JetBrains Mono',
    'Noto Sans Mono CJK SC',
    'monospace',
  ];

  final TextStyle displayLarge;
  final TextStyle displayMedium;
  final TextStyle headlineLarge;
  final TextStyle headlineMedium;
  final TextStyle headlineSmall;
  final TextStyle quote;
  final TextStyle titleLarge;
  final TextStyle titleMedium;
  final TextStyle titleSmall;
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle bodySmall;
  final TextStyle labelLarge;
  final TextStyle labelMedium;
  final TextStyle labelSmall;
  final TextStyle monoMedium;
  final TextStyle monoSmall;
  final TextStyle pixelDisplay;
  final TextStyle pixelLabel;

  final String? serifFontFamily;
  final String? sansFontFamily;
  final String? monoFontFamily;
  final String? pixelFontFamily;

  factory ShioriTypography.standard({
    String? serifFontFamily,
    String? sansFontFamily,
    String? monoFontFamily,
    String? pixelFontFamily,
    Color foreground = const Color(0xFF202124),
    Color muted = const Color(0xFF62666C),
  }) {
    const serifFallback = defaultSerifFallback;
    const sansFallback = defaultSansFallback;
    const monoFallback = defaultMonoFallback;
    const pixelFallback = defaultPixelFallback;

    TextStyle serif(
      double size, {
      FontWeight weight = FontWeight.w700,
      double height = 1.25,
      double letterSpacing = -0.02,
      Color? color,
      FontStyle fontStyle = FontStyle.normal,
    }) => TextStyle(
      fontFamily: serifFontFamily ?? 'Noto Serif SC',
      fontFamilyFallback: serifFallback,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: size * letterSpacing,
      color: color ?? foreground,
      fontStyle: fontStyle,
    );

    TextStyle sans(
      double size, {
      FontWeight weight = FontWeight.w400,
      double height = 1.6,
      double letterSpacing = 0.0,
      Color? color,
    }) => TextStyle(
      fontFamily: sansFontFamily ?? 'Noto Sans SC',
      fontFamilyFallback: sansFallback,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? foreground,
    );

    TextStyle mono(
      double size, {
      FontWeight weight = FontWeight.w400,
      double height = 1.55,
      Color? color,
    }) => TextStyle(
      fontFamily: monoFontFamily ?? 'JetBrains Mono',
      fontFamilyFallback: monoFallback,
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color ?? foreground,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );

    TextStyle pixel(
      double size, {
      double height = 1.3,
      double letterSpacing = 0.6,
      Color? color,
    }) => TextStyle(
      fontFamily: pixelFontFamily ?? 'DotGothic16',
      fontFamilyFallback: pixelFallback,
      fontSize: size,
      fontWeight: FontWeight.w400,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? foreground,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );

    return ShioriTypography(
      serifFontFamily: serifFontFamily,
      sansFontFamily: sansFontFamily,
      monoFontFamily: monoFontFamily,
      pixelFontFamily: pixelFontFamily,
      displayLarge: serif(40, weight: FontWeight.w700, height: 1.18, letterSpacing: -0.025),
      displayMedium: serif(32, weight: FontWeight.w700, height: 1.22, letterSpacing: -0.02),
      headlineLarge: serif(26, weight: FontWeight.w700, height: 1.28, letterSpacing: -0.015),
      headlineMedium: serif(22, weight: FontWeight.w700, height: 1.32, letterSpacing: -0.01),
      headlineSmall: serif(18, weight: FontWeight.w600, height: 1.38, letterSpacing: -0.005),
      quote: serif(17, weight: FontWeight.w600, height: 1.75, letterSpacing: 0.01),
      titleLarge: sans(18, weight: FontWeight.w600, height: 1.38),
      titleMedium: sans(16, weight: FontWeight.w600, height: 1.42),
      titleSmall: sans(14, weight: FontWeight.w600, height: 1.45),
      bodyLarge: sans(16, weight: FontWeight.w400, height: 1.65),
      bodyMedium: sans(14, weight: FontWeight.w400, height: 1.6),
      bodySmall: sans(12.5, weight: FontWeight.w400, height: 1.5, color: muted),
      labelLarge: sans(14, weight: FontWeight.w500, height: 1.25),
      labelMedium: sans(12, weight: FontWeight.w500, height: 1.25),
      labelSmall: sans(11, weight: FontWeight.w500, height: 1.2, letterSpacing: 0.25, color: muted),
      monoMedium: mono(13),
      monoSmall: mono(11.5, color: muted),
      pixelDisplay: pixel(24, height: 1.2, letterSpacing: 1.0),
      pixelLabel: pixel(12, height: 1.3, letterSpacing: 0.5, color: muted),
    );
  }

  /// Applies foreground and muted colors uniformly across the type scale.
  ShioriTypography applyColor(Color foreground, Color muted) => ShioriTypography(
    serifFontFamily: serifFontFamily,
    sansFontFamily: sansFontFamily,
    monoFontFamily: monoFontFamily,
    pixelFontFamily: pixelFontFamily,
    displayLarge: displayLarge.copyWith(color: foreground),
    displayMedium: displayMedium.copyWith(color: foreground),
    headlineLarge: headlineLarge.copyWith(color: foreground),
    headlineMedium: headlineMedium.copyWith(color: foreground),
    headlineSmall: headlineSmall.copyWith(color: foreground),
    quote: quote.copyWith(color: foreground),
    titleLarge: titleLarge.copyWith(color: foreground),
    titleMedium: titleMedium.copyWith(color: foreground),
    titleSmall: titleSmall.copyWith(color: foreground),
    bodyLarge: bodyLarge.copyWith(color: foreground),
    bodyMedium: bodyMedium.copyWith(color: foreground),
    bodySmall: bodySmall.copyWith(color: muted),
    labelLarge: labelLarge.copyWith(color: foreground),
    labelMedium: labelMedium.copyWith(color: foreground),
    labelSmall: labelSmall.copyWith(color: muted),
    monoMedium: monoMedium.copyWith(color: foreground),
    monoSmall: monoSmall.copyWith(color: muted),
    pixelDisplay: pixelDisplay.copyWith(color: foreground),
    pixelLabel: pixelLabel.copyWith(color: muted),
  );

  /// Overrides one or more font families while retaining all CJK fallbacks.
  ShioriTypography withFontFamilies({
    String? serifFontFamily,
    String? sansFontFamily,
    String? monoFontFamily,
    String? pixelFontFamily,
  }) {
    final srf = serifFontFamily ?? this.serifFontFamily;
    final sns = sansFontFamily ?? this.sansFontFamily;
    final mno = monoFontFamily ?? this.monoFontFamily;
    final pxl = pixelFontFamily ?? this.pixelFontFamily;
    return ShioriTypography(
      serifFontFamily: srf,
      sansFontFamily: sns,
      monoFontFamily: mno,
      pixelFontFamily: pxl,
      displayLarge: displayLarge.copyWith(fontFamily: srf),
      displayMedium: displayMedium.copyWith(fontFamily: srf),
      headlineLarge: headlineLarge.copyWith(fontFamily: srf),
      headlineMedium: headlineMedium.copyWith(fontFamily: srf),
      headlineSmall: headlineSmall.copyWith(fontFamily: srf),
      quote: quote.copyWith(fontFamily: srf),
      titleLarge: titleLarge.copyWith(fontFamily: sns),
      titleMedium: titleMedium.copyWith(fontFamily: sns),
      titleSmall: titleSmall.copyWith(fontFamily: sns),
      bodyLarge: bodyLarge.copyWith(fontFamily: sns),
      bodyMedium: bodyMedium.copyWith(fontFamily: sns),
      bodySmall: bodySmall.copyWith(fontFamily: sns),
      labelLarge: labelLarge.copyWith(fontFamily: sns),
      labelMedium: labelMedium.copyWith(fontFamily: sns),
      labelSmall: labelSmall.copyWith(fontFamily: sns),
      monoMedium: monoMedium.copyWith(fontFamily: mno),
      monoSmall: monoSmall.copyWith(fontFamily: mno),
      pixelDisplay: pixelDisplay.copyWith(fontFamily: pxl),
      pixelLabel: pixelLabel.copyWith(fontFamily: pxl),
    );
  }
}
