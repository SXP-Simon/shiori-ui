import 'dart:ui' show Brightness, Color, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show HSLColor;

/// Built-in artistic cover presets inspired by Washi editorial craft and
/// literary themes.
enum ShioriThemePreset {
  /// Warm Washi paper, Sumi ink, muted stone, and vermilion seal accent.
  washi(
    label: 'Washi 宣纸',
    subtitle: '温润宣纸与松烟墨色，点缀一枚朱砂印。',
    accentPreview: Color(0xFFB83B3B),
    secondaryPreview: Color(0xFFFAFBF7),
  ),

  /// Breezy summer sea blue and soft coral pink.
  atri(
    label: 'ATRI 海风',
    subtitle: '海风一样轻盈的蓝，和柔软的粉。把普通的一天，留在明亮的夏日里。',
    accentPreview: Color(0xFF186DB0),
    secondaryPreview: Color(0xFFE57A90),
  ),

  /// Starry midnight canvas with warm golden sunflower light.
  himawari(
    label: '向日葵之夜',
    subtitle: '没有太阳，有一点点星光，活着就足够了。',
    accentPreview: Color(0xFFE2B46D),
    secondaryPreview: Color(0xFF7C98B6),
  ),

  /// Crisp editorial teal-jade over mint-washed paper.
  miku(
    label: 'Miku 翠玉',
    subtitle: '清透青绿与淡薄荷纸面，保持数字杂志般的利落秩序。',
    accentPreview: Color(0xFF1E9E96),
    secondaryPreview: Color(0xFFE6F4F2),
  ),

  /// Vintage kraft parchment, sepia ink, and terracotta stamps.
  scrapbook(
    label: 'Scrapbook 手账',
    subtitle: '旧牛皮纸与暖棕墨迹，像夹着干花与票根的私人手账。',
    accentPreview: Color(0xFFB85D43),
    secondaryPreview: Color(0xFFF6F0E4),
  ),

  /// Quiet phosphor green terminal minimalism.
  hack(
    label: 'Hack 终端',
    subtitle: '克制的荧光绿与低噪纸面，向深夜命令行致意。',
    accentPreview: Color(0xFF15803D),
    secondaryPreview: Color(0xFF0A0E0B),
  );

  const ShioriThemePreset({
    required this.label,
    required this.subtitle,
    required this.accentPreview,
    required this.secondaryPreview,
  });

  final String label;
  final String subtitle;
  final Color accentPreview;
  final Color secondaryPreview;
}

/// How strongly a custom seed color tints surrounding paper and ink surfaces.
enum ShioriColorStyle {
  /// Restrained Washi neutrals paired with a crisp seed accent.
  editorial,

  /// Surfaces gently absorb the hue of the seed color.
  tinted,

  /// Higher-chroma accent emphasis with luminous soft fills.
  vivid,

  /// Pure tonal grayscale with no chromatic hue.
  monochrome,
}

/// Complete semantic color palette for `shiori_ui`.
@immutable
class ShioriColorScheme {
  const ShioriColorScheme({
    required this.brightness,
    required this.background,
    required this.backgroundSecondary,
    required this.card,
    required this.muted,
    required this.inset,
    required this.foreground,
    required this.mutedForeground,
    required this.faintForeground,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.primaryLine,
    required this.secondary,
    required this.onSecondary,
    required this.secondarySoft,
    required this.border,
    required this.input,
    required this.ring,
    required this.surfaceHighlight,
    required this.surfaceShadow,
    required this.info,
    required this.infoSoft,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.destructive,
    required this.onDestructive,
    required this.destructiveSoft,
  });

  final Brightness brightness;
  final Color background;
  final Color backgroundSecondary;
  final Color card;
  final Color muted;
  final Color inset;
  final Color foreground;
  final Color mutedForeground;
  final Color faintForeground;
  final Color primary;
  final Color onPrimary;
  final Color primarySoft;
  final Color primaryLine;
  final Color secondary;
  final Color onSecondary;
  final Color secondarySoft;
  final Color border;
  final Color input;
  final Color ring;
  final Color surfaceHighlight;
  final Color surfaceShadow;
  final Color info;
  final Color infoSoft;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color destructive;
  final Color onDestructive;
  final Color destructiveSoft;

  bool get isDark => brightness == Brightness.dark;

  /// Builds one of the six curated editorial presets.
  factory ShioriColorScheme.fromPreset(
    ShioriThemePreset preset, {
    Brightness brightness = Brightness.light,
  }) {
    final dark = brightness == Brightness.dark;
    return switch ((preset, dark)) {
      (ShioriThemePreset.washi, false) => const ShioriColorScheme(
        brightness: Brightness.light,
        background: Color(0xFFFAFBF7),
        backgroundSecondary: Color(0xFFF4F5EF),
        card: Color(0xFFFFFFFF),
        muted: Color(0xFFF1F1EC),
        inset: Color(0xFFE8E9E2),
        foreground: Color(0xFF202124),
        mutedForeground: Color(0xFF62666C),
        faintForeground: Color(0xFF8E9299),
        primary: Color(0xFF24262A),
        onPrimary: Color(0xFFFAFBF7),
        primarySoft: Color(0xFFECEEE8),
        primaryLine: Color(0xFFB8BBB3),
        secondary: Color(0xFFB83B3B),
        onSecondary: Color(0xFFFFFFFF),
        secondarySoft: Color(0xFFF8ECEB),
        border: Color(0xFFDEDFD7),
        input: Color(0xFF858A80),
        ring: Color(0xFF24262A),
        surfaceHighlight: Color(0xFFFFFFFF),
        surfaceShadow: Color(0x14000000),
        info: Color(0xFF1B5878),
        infoSoft: Color(0xFFEAF3F8),
        success: Color(0xFF185D39),
        successSoft: Color(0xFFE9F4EE),
        warning: Color(0xFF794406),
        warningSoft: Color(0xFFFBF2E4),
        destructive: Color(0xFF982633),
        onDestructive: Color(0xFFFFFFFF),
        destructiveSoft: Color(0xFFF9EAEC),
      ),
      (ShioriThemePreset.washi, true) => const ShioriColorScheme(
        brightness: Brightness.dark,
        background: Color(0xFF161618),
        backgroundSecondary: Color(0xFF1A1A1D),
        card: Color(0xFF1E1E21),
        muted: Color(0xFF242427),
        inset: Color(0xFF2C2C30),
        foreground: Color(0xFFE8E8ED),
        mutedForeground: Color(0xFFAAAAB4),
        faintForeground: Color(0xFF72727C),
        primary: Color(0xFFE8E8ED),
        onPrimary: Color(0xFF161618),
        primarySoft: Color(0xFF2A2A2F),
        primaryLine: Color(0xFF56565F),
        secondary: Color(0xFFE06C75),
        onSecondary: Color(0xFF1C0C0E),
        secondarySoft: Color(0xFF312023),
        border: Color(0xFF38383D),
        input: Color(0xFF777780),
        ring: Color(0xFFE8E8ED),
        surfaceHighlight: Color(0x18FFFFFF),
        surfaceShadow: Color(0x3D000000),
        info: Color(0xFFA5D7F7),
        infoSoft: Color(0xFF1A2934),
        success: Color(0xFFA0E7BF),
        successSoft: Color(0xFF182B22),
        warning: Color(0xFFFCD34D),
        warningSoft: Color(0xFF2E2615),
        destructive: Color(0xFFFFB4BC),
        onDestructive: Color(0xFF361512),
        destructiveSoft: Color(0xFF341E22),
      ),
      (ShioriThemePreset.atri, false) => const ShioriColorScheme(
        brightness: Brightness.light,
        background: Color(0xFFEEF7FD),
        backgroundSecondary: Color(0xFFDCEEFB),
        card: Color(0xFFFFFFFF),
        muted: Color(0xFFE3F1FB),
        inset: Color(0xFFD3E7F7),
        foreground: Color(0xFF12233B),
        mutedForeground: Color(0xFF3B5575),
        faintForeground: Color(0xFF6985A6),
        primary: Color(0xFF186DB0),
        onPrimary: Color(0xFFFFFFFF),
        primarySoft: Color(0xFFDCEEFB),
        primaryLine: Color(0xFF8AB9DE),
        secondary: Color(0xFFE57A90),
        onSecondary: Color(0xFFFFFFFF),
        secondarySoft: Color(0xFFFCECEF),
        border: Color(0xFFC4DCF0),
        input: Color(0xFF6D97BE),
        ring: Color(0xFF186DB0),
        surfaceHighlight: Color(0xEEFFFFFF),
        surfaceShadow: Color(0x1612233B),
        info: Color(0xFF155E96),
        infoSoft: Color(0xFFE0F0FC),
        success: Color(0xFF196E52),
        successSoft: Color(0xFFE4F6EF),
        warning: Color(0xFF9A5A0A),
        warningSoft: Color(0xFFFDF2DF),
        destructive: Color(0xFFB4304C),
        onDestructive: Color(0xFFFFFFFF),
        destructiveSoft: Color(0xFFFCE9EE),
      ),
      (ShioriThemePreset.atri, true) => const ShioriColorScheme(
        brightness: Brightness.dark,
        background: Color(0xFF0B131E),
        backgroundSecondary: Color(0xFF101B29),
        card: Color(0xFF142233),
        muted: Color(0xFF1B2C41),
        inset: Color(0xFF22364F),
        foreground: Color(0xFFE6F1FA),
        mutedForeground: Color(0xFF94B3CE),
        faintForeground: Color(0xFF62819E),
        primary: Color(0xFF63B3ED),
        onPrimary: Color(0xFF09131F),
        primarySoft: Color(0xFF193048),
        primaryLine: Color(0xFF3E6C94),
        secondary: Color(0xFFF497AA),
        onSecondary: Color(0xFF2A0F17),
        secondarySoft: Color(0xFF33202A),
        border: Color(0xFF263B54),
        input: Color(0xFF537596),
        ring: Color(0xFF63B3ED),
        surfaceHighlight: Color(0x1AFFFFFF),
        surfaceShadow: Color(0x47020812),
        info: Color(0xFF8FD0FA),
        infoSoft: Color(0xFF132C42),
        success: Color(0xFF86E0B8),
        successSoft: Color(0xFF122C24),
        warning: Color(0xFFF9CF6B),
        warningSoft: Color(0xFF2E2614),
        destructive: Color(0xFFFFA5B5),
        onDestructive: Color(0xFF36121A),
        destructiveSoft: Color(0xFF341C25),
      ),
      (ShioriThemePreset.himawari, false) => const ShioriColorScheme(
        brightness: Brightness.light,
        background: Color(0xFFFCF9F2),
        backgroundSecondary: Color(0xFFF5EFE2),
        card: Color(0xFFFFFFFF),
        muted: Color(0xFFF2ECE0),
        inset: Color(0xFFE8E0D0),
        foreground: Color(0xFF231F18),
        mutedForeground: Color(0xFF665E50),
        faintForeground: Color(0xFF918778),
        primary: Color(0xFFC2852B),
        onPrimary: Color(0xFFFFFFFF),
        primarySoft: Color(0xFFF7ECD6),
        primaryLine: Color(0xFFDAB679),
        secondary: Color(0xFF3C5A78),
        onSecondary: Color(0xFFFFFFFF),
        secondarySoft: Color(0xFFE9EEF4),
        border: Color(0xFFE2D9C8),
        input: Color(0xFF9B8E77),
        ring: Color(0xFFC2852B),
        surfaceHighlight: Color(0xFFFFFFFF),
        surfaceShadow: Color(0x14231F18),
        info: Color(0xFF2F5B7C),
        infoSoft: Color(0xFFEBF2F7),
        success: Color(0xFF246141),
        successSoft: Color(0xFFEAF4EE),
        warning: Color(0xFF8A5207),
        warningSoft: Color(0xFFFBF1DF),
        destructive: Color(0xFFA03239),
        onDestructive: Color(0xFFFFFFFF),
        destructiveSoft: Color(0xFFFAECEC),
      ),
      (ShioriThemePreset.himawari, true) => const ShioriColorScheme(
        brightness: Brightness.dark,
        background: Color(0xFF0C0E14),
        backgroundSecondary: Color(0xFF10131C),
        card: Color(0xFF13161F),
        muted: Color(0xFF191D28),
        inset: Color(0xFF212634),
        foreground: Color(0xFFEAECEF),
        mutedForeground: Color(0xFF9AA1B0),
        faintForeground: Color(0xFF6C7384),
        primary: Color(0xFFE2B46D),
        onPrimary: Color(0xFF12100C),
        primarySoft: Color(0xFF2A2319),
        primaryLine: Color(0xFF6F5936),
        secondary: Color(0xFF7C98B6),
        onSecondary: Color(0xFF0D141C),
        secondarySoft: Color(0xFF1C2530),
        border: Color(0xFF262B38),
        input: Color(0xFF5D657A),
        ring: Color(0xFFE2B46D),
        surfaceHighlight: Color(0x1AFFFFFF),
        surfaceShadow: Color(0x4D000000),
        info: Color(0xFF9BC6E8),
        infoSoft: Color(0xFF172432),
        success: Color(0xFF8EDEB2),
        successSoft: Color(0xFF152920),
        warning: Color(0xFFF6CB73),
        warningSoft: Color(0xFF2B2314),
        destructive: Color(0xFFF59DA5),
        onDestructive: Color(0xFF311116),
        destructiveSoft: Color(0xFF301A1F),
      ),
      (ShioriThemePreset.miku, false) => const ShioriColorScheme(
        brightness: Brightness.light,
        background: Color(0xFFF3FAF9),
        backgroundSecondary: Color(0xFFE6F4F2),
        card: Color(0xFFFFFFFF),
        muted: Color(0xFFE6F2F0),
        inset: Color(0xFFD7EAE7),
        foreground: Color(0xFF132626),
        mutedForeground: Color(0xFF426160),
        faintForeground: Color(0xFF72918F),
        primary: Color(0xFF1E9E96),
        onPrimary: Color(0xFFFFFFFF),
        primarySoft: Color(0xFFDDF3F1),
        primaryLine: Color(0xFF78C7C1),
        secondary: Color(0xFFD65C82),
        onSecondary: Color(0xFFFFFFFF),
        secondarySoft: Color(0xFFFAEAF0),
        border: Color(0xFFC8E0DD),
        input: Color(0xFF6B9995),
        ring: Color(0xFF1E9E96),
        surfaceHighlight: Color(0xFFFFFFFF),
        surfaceShadow: Color(0x14132626),
        info: Color(0xFF196488),
        infoSoft: Color(0xFFE5F2F8),
        success: Color(0xFF166F54),
        successSoft: Color(0xFFE3F5EE),
        warning: Color(0xFF8B5808),
        warningSoft: Color(0xFFFBF2E1),
        destructive: Color(0xFFA92F4B),
        onDestructive: Color(0xFFFFFFFF),
        destructiveSoft: Color(0xFFFBEBEE),
      ),
      (ShioriThemePreset.miku, true) => const ShioriColorScheme(
        brightness: Brightness.dark,
        background: Color(0xFF0F1717),
        backgroundSecondary: Color(0xFF131D1D),
        card: Color(0xFF172323),
        muted: Color(0xFF1E2D2D),
        inset: Color(0xFF263838),
        foreground: Color(0xFFE6F5F4),
        mutedForeground: Color(0xFF93B7B4),
        faintForeground: Color(0xFF628582),
        primary: Color(0xFF4FD1C5),
        onPrimary: Color(0xFF071F1D),
        primarySoft: Color(0xFF143533),
        primaryLine: Color(0xFF2F7570),
        secondary: Color(0xFFF08CB0),
        onSecondary: Color(0xFF260D16),
        secondarySoft: Color(0xFF311E26),
        border: Color(0xFF273B3B),
        input: Color(0xFF537876),
        ring: Color(0xFF4FD1C5),
        surfaceHighlight: Color(0x1AFFFFFF),
        surfaceShadow: Color(0x47000000),
        info: Color(0xFF8AD4F2),
        infoSoft: Color(0xFF132A34),
        success: Color(0xFF83E3BA),
        successSoft: Color(0xFF122C24),
        warning: Color(0xFFF7CE68),
        warningSoft: Color(0xFF2C2414),
        destructive: Color(0xFFFCA5B7),
        onDestructive: Color(0xFF34121B),
        destructiveSoft: Color(0xFF321B22),
      ),
      (ShioriThemePreset.scrapbook, false) => const ShioriColorScheme(
        brightness: Brightness.light,
        background: Color(0xFFF6F0E4),
        backgroundSecondary: Color(0xFFEDE4D4),
        card: Color(0xFFFDFBF6),
        muted: Color(0xFFECE4D6),
        inset: Color(0xFFE2D7C5),
        foreground: Color(0xFF2C221E),
        mutedForeground: Color(0xFF6C5B52),
        faintForeground: Color(0xFF97867C),
        primary: Color(0xFFB85D43),
        onPrimary: Color(0xFFFFFFFF),
        primarySoft: Color(0xFFF5E3DC),
        primaryLine: Color(0xFFD99E8B),
        secondary: Color(0xFF5F7152),
        onSecondary: Color(0xFFFFFFFF),
        secondarySoft: Color(0xFFE9EEE4),
        border: Color(0xFFD9CEBC),
        input: Color(0xFF998778),
        ring: Color(0xFFB85D43),
        surfaceHighlight: Color(0xFFFFFDF9),
        surfaceShadow: Color(0x172C221E),
        info: Color(0xFF3A5F78),
        infoSoft: Color(0xFFE9EFF4),
        success: Color(0xFF3E6340),
        successSoft: Color(0xFFE9F2E9),
        warning: Color(0xFF8D5411),
        warningSoft: Color(0xFFFAF0DE),
        destructive: Color(0xFFA02E2B),
        onDestructive: Color(0xFFFFFFFF),
        destructiveSoft: Color(0xFFF9E9E8),
      ),
      (ShioriThemePreset.scrapbook, true) => const ShioriColorScheme(
        brightness: Brightness.dark,
        background: Color(0xFF1B1714),
        backgroundSecondary: Color(0xFF221D19),
        card: Color(0xFF26201C),
        muted: Color(0xFF302823),
        inset: Color(0xFF3A302A),
        foreground: Color(0xFFEDE4DA),
        mutedForeground: Color(0xFFB2A397),
        faintForeground: Color(0xFF827368),
        primary: Color(0xFFE58E73),
        onPrimary: Color(0xFF24100B),
        primarySoft: Color(0xFF3B241E),
        primaryLine: Color(0xFF8A5140),
        secondary: Color(0xFFA2BA8F),
        onSecondary: Color(0xFF182112),
        secondarySoft: Color(0xFF283022),
        border: Color(0xFF3F352E),
        input: Color(0xFF7B6C61),
        ring: Color(0xFFE58E73),
        surfaceHighlight: Color(0x17FFF5EA),
        surfaceShadow: Color(0x4A000000),
        info: Color(0xFF9EC3DC),
        infoSoft: Color(0xFF1F2A33),
        success: Color(0xFFA7D4A3),
        successSoft: Color(0xFF1F2C1E),
        warning: Color(0xFFF0C273),
        warningSoft: Color(0xFF322716),
        destructive: Color(0xFFF5A39B),
        onDestructive: Color(0xFF361513),
        destructiveSoft: Color(0xFF351D1B),
      ),
      (ShioriThemePreset.hack, false) => const ShioriColorScheme(
        brightness: Brightness.light,
        background: Color(0xFFF3F7F3),
        backgroundSecondary: Color(0xFFE7EFE7),
        card: Color(0xFFFCFEFC),
        muted: Color(0xFFE6EFE6),
        inset: Color(0xFFD8E4D8),
        foreground: Color(0xFF142117),
        mutedForeground: Color(0xFF47604B),
        faintForeground: Color(0xFF738B77),
        primary: Color(0xFF15803D),
        onPrimary: Color(0xFFFFFFFF),
        primarySoft: Color(0xFFDCF2E4),
        primaryLine: Color(0xFF75BE8E),
        secondary: Color(0xFF2563EB),
        onSecondary: Color(0xFFFFFFFF),
        secondarySoft: Color(0xFFE6EEFE),
        border: Color(0xFFC8D8C9),
        input: Color(0xFF6B8A6F),
        ring: Color(0xFF15803D),
        surfaceHighlight: Color(0xFFFFFFFF),
        surfaceShadow: Color(0x14142117),
        info: Color(0xFF155E75),
        infoSoft: Color(0xFFE4F3F7),
        success: Color(0xFF166534),
        successSoft: Color(0xFFE2F4E8),
        warning: Color(0xFF854D0E),
        warningSoft: Color(0xFFFCF3DE),
        destructive: Color(0xFFB91C1C),
        onDestructive: Color(0xFFFFFFFF),
        destructiveSoft: Color(0xFFFCE8E8),
      ),
      (ShioriThemePreset.hack, true) => const ShioriColorScheme(
        brightness: Brightness.dark,
        background: Color(0xFF0A0E0B),
        backgroundSecondary: Color(0xFF0F1510),
        card: Color(0xFF121A14),
        muted: Color(0xFF18221B),
        inset: Color(0xFF202E24),
        foreground: Color(0xFFE2F2E5),
        mutedForeground: Color(0xFF8DAE93),
        faintForeground: Color(0xFF5D7B63),
        primary: Color(0xFF4ADE80),
        onPrimary: Color(0xFF05200F),
        primarySoft: Color(0xFF122E1C),
        primaryLine: Color(0xFF2B6F43),
        secondary: Color(0xFF60A5FA),
        onSecondary: Color(0xFF0B1C36),
        secondarySoft: Color(0xFF16273B),
        border: Color(0xFF243528),
        input: Color(0xFF4E6D55),
        ring: Color(0xFF4ADE80),
        surfaceHighlight: Color(0x1AFFFFFF),
        surfaceShadow: Color(0x52000000),
        info: Color(0xFF7DD3FC),
        infoSoft: Color(0xFF112833),
        success: Color(0xFF6EE7B7),
        successSoft: Color(0xFF102A20),
        warning: Color(0xFFFCD34D),
        warningSoft: Color(0xFF2B2412),
        destructive: Color(0xFFFCA5A5),
        onDestructive: Color(0xFF331111),
        destructiveSoft: Color(0xFF2F1818),
      ),
    };
  }

  /// Generates a balanced tonal color scheme from any arbitrary [seedColor].
  factory ShioriColorScheme.fromSeed({
    required Color seedColor,
    Brightness brightness = Brightness.light,
    ShioriColorStyle style = ShioriColorStyle.editorial,
  }) {
    final dark = brightness == Brightness.dark;
    final hsl = HSLColor.fromColor(seedColor);
    final hue = hsl.hue;
    final isMono = style == ShioriColorStyle.monochrome;
    final baseSat = isMono ? 0.0 : hsl.saturation.clamp(0.18, 0.85);

    final double surfaceSat = switch (style) {
      ShioriColorStyle.editorial => dark ? 0.04 : 0.05,
      ShioriColorStyle.tinted => (baseSat * 0.34).clamp(0.08, 0.24),
      ShioriColorStyle.vivid => (baseSat * 0.22).clamp(0.06, 0.18),
      ShioriColorStyle.monochrome => 0.0,
    };

    final double primarySat = switch (style) {
      ShioriColorStyle.editorial => baseSat.clamp(0.28, 0.72),
      ShioriColorStyle.tinted => (baseSat * 0.90).clamp(0.30, 0.76),
      ShioriColorStyle.vivid => (baseSat * 1.15).clamp(0.45, 0.92),
      ShioriColorStyle.monochrome => 0.0,
    };

    Color tone(double s, double l) =>
        HSLColor.fromAHSL(1.0, hue, s.clamp(0.0, 1.0), l.clamp(0.0, 1.0))
            .toColor();

    final background = dark ? tone(surfaceSat, 0.08) : tone(surfaceSat, 0.975);
    final backgroundSecondary =
        dark ? tone(surfaceSat, 0.105) : tone(surfaceSat, 0.945);
    final card = dark ? tone(surfaceSat, 0.125) : tone(surfaceSat * 0.4, 0.996);
    final muted = dark ? tone(surfaceSat, 0.16) : tone(surfaceSat, 0.935);
    final inset = dark ? tone(surfaceSat, 0.205) : tone(surfaceSat, 0.895);

    final foreground =
        dark ? tone(surfaceSat * 0.6, 0.92) : tone(surfaceSat * 0.8, 0.13);
    final mutedForeground =
        dark ? tone(surfaceSat * 0.8, 0.69) : tone(surfaceSat * 0.9, 0.40);
    final faintForeground =
        dark ? tone(surfaceSat * 0.7, 0.49) : tone(surfaceSat * 0.8, 0.58);

    final primary = isMono
        ? (dark ? const Color(0xFFE8E8ED) : const Color(0xFF222326))
        : (dark
            ? tone(primarySat, style == ShioriColorStyle.vivid ? 0.68 : 0.64)
            : tone(primarySat, style == ShioriColorStyle.vivid ? 0.44 : 0.39));

    final onPrimary =
        primary.computeLuminance() > 0.46 ? const Color(0xFF121214) : const Color(0xFFFFFFFF);

    final primarySoft = isMono
        ? (dark ? const Color(0xFF2B2B30) : const Color(0xFFECEDE9))
        : (dark ? tone(primarySat * 0.48, 0.19) : tone(primarySat * 0.42, 0.92));

    final primaryLine = isMono
        ? (dark ? const Color(0xFF56565F) : const Color(0xFFB6B7B2))
        : (dark ? tone(primarySat * 0.55, 0.38) : tone(primarySat * 0.45, 0.72));

    final secondaryHue = (hue + 34) % 360;
    final secondary = isMono
        ? (dark ? const Color(0xFFA0A0AA) : const Color(0xFF5B5D63))
        : HSLColor.fromAHSL(
            1.0,
            secondaryHue,
            (primarySat * 0.75).clamp(0.24, 0.75),
            dark ? 0.68 : 0.46,
          ).toColor();
    final onSecondary = secondary.computeLuminance() > 0.46
        ? const Color(0xFF141210)
        : const Color(0xFFFFFFFF);
    final secondarySoft = isMono
        ? muted
        : HSLColor.fromAHSL(
            1.0,
            secondaryHue,
            (primarySat * 0.38).clamp(0.14, 0.42),
            dark ? 0.19 : 0.93,
          ).toColor();

    final border = dark
        ? tone(surfaceSat * 0.9, 0.23)
        : tone(surfaceSat * 1.1, 0.855);
    final input = dark
        ? tone(surfaceSat * 0.8, 0.44)
        : tone(surfaceSat * 0.9, 0.56);

    final baseSemantics = ShioriColorScheme.fromPreset(
      ShioriThemePreset.washi,
      brightness: brightness,
    );

    return ShioriColorScheme(
      brightness: brightness,
      background: background,
      backgroundSecondary: backgroundSecondary,
      card: card,
      muted: muted,
      inset: inset,
      foreground: foreground,
      mutedForeground: mutedForeground,
      faintForeground: faintForeground,
      primary: primary,
      onPrimary: onPrimary,
      primarySoft: primarySoft,
      primaryLine: primaryLine,
      secondary: secondary,
      onSecondary: onSecondary,
      secondarySoft: secondarySoft,
      border: border,
      input: input,
      ring: primary,
      surfaceHighlight:
          dark ? const Color(0x1AFFFFFF) : const Color(0xFFFFFFFF),
      surfaceShadow:
          dark ? const Color(0x47000000) : const Color(0x14000000),
      info: baseSemantics.info,
      infoSoft: baseSemantics.infoSoft,
      success: baseSemantics.success,
      successSoft: baseSemantics.successSoft,
      warning: baseSemantics.warning,
      warningSoft: baseSemantics.warningSoft,
      destructive: baseSemantics.destructive,
      onDestructive: baseSemantics.onDestructive,
      destructiveSoft: baseSemantics.destructiveSoft,
    );
  }

  ShioriColorScheme copyWith({
    Brightness? brightness,
    Color? background,
    Color? backgroundSecondary,
    Color? card,
    Color? muted,
    Color? inset,
    Color? foreground,
    Color? mutedForeground,
    Color? faintForeground,
    Color? primary,
    Color? onPrimary,
    Color? primarySoft,
    Color? primaryLine,
    Color? secondary,
    Color? onSecondary,
    Color? secondarySoft,
    Color? border,
    Color? input,
    Color? ring,
    Color? surfaceHighlight,
    Color? surfaceShadow,
    Color? info,
    Color? infoSoft,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? destructive,
    Color? onDestructive,
    Color? destructiveSoft,
  }) {
    return ShioriColorScheme(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      backgroundSecondary: backgroundSecondary ?? this.backgroundSecondary,
      card: card ?? this.card,
      muted: muted ?? this.muted,
      inset: inset ?? this.inset,
      foreground: foreground ?? this.foreground,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      faintForeground: faintForeground ?? this.faintForeground,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primarySoft: primarySoft ?? this.primarySoft,
      primaryLine: primaryLine ?? this.primaryLine,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      secondarySoft: secondarySoft ?? this.secondarySoft,
      border: border ?? this.border,
      input: input ?? this.input,
      ring: ring ?? this.ring,
      surfaceHighlight: surfaceHighlight ?? this.surfaceHighlight,
      surfaceShadow: surfaceShadow ?? this.surfaceShadow,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      destructive: destructive ?? this.destructive,
      onDestructive: onDestructive ?? this.onDestructive,
      destructiveSoft: destructiveSoft ?? this.destructiveSoft,
    );
  }

  static ShioriColorScheme lerp(
    ShioriColorScheme a,
    ShioriColorScheme b,
    double t,
  ) {
    final clamped = (lerpDouble(0, 1, t) ?? t).clamp(0.0, 1.0);
    Color lc(Color x, Color y) => Color.lerp(x, y, clamped) ?? y;
    return ShioriColorScheme(
      brightness: clamped < 0.5 ? a.brightness : b.brightness,
      background: lc(a.background, b.background),
      backgroundSecondary: lc(a.backgroundSecondary, b.backgroundSecondary),
      card: lc(a.card, b.card),
      muted: lc(a.muted, b.muted),
      inset: lc(a.inset, b.inset),
      foreground: lc(a.foreground, b.foreground),
      mutedForeground: lc(a.mutedForeground, b.mutedForeground),
      faintForeground: lc(a.faintForeground, b.faintForeground),
      primary: lc(a.primary, b.primary),
      onPrimary: lc(a.onPrimary, b.onPrimary),
      primarySoft: lc(a.primarySoft, b.primarySoft),
      primaryLine: lc(a.primaryLine, b.primaryLine),
      secondary: lc(a.secondary, b.secondary),
      onSecondary: lc(a.onSecondary, b.onSecondary),
      secondarySoft: lc(a.secondarySoft, b.secondarySoft),
      border: lc(a.border, b.border),
      input: lc(a.input, b.input),
      ring: lc(a.ring, b.ring),
      surfaceHighlight: lc(a.surfaceHighlight, b.surfaceHighlight),
      surfaceShadow: lc(a.surfaceShadow, b.surfaceShadow),
      info: lc(a.info, b.info),
      infoSoft: lc(a.infoSoft, b.infoSoft),
      success: lc(a.success, b.success),
      successSoft: lc(a.successSoft, b.successSoft),
      warning: lc(a.warning, b.warning),
      warningSoft: lc(a.warningSoft, b.warningSoft),
      destructive: lc(a.destructive, b.destructive),
      onDestructive: lc(a.onDestructive, b.onDestructive),
      destructiveSoft: lc(a.destructiveSoft, b.destructiveSoft),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShioriColorScheme &&
          brightness == other.brightness &&
          background == other.background &&
          backgroundSecondary == other.backgroundSecondary &&
          card == other.card &&
          muted == other.muted &&
          inset == other.inset &&
          foreground == other.foreground &&
          mutedForeground == other.mutedForeground &&
          faintForeground == other.faintForeground &&
          primary == other.primary &&
          onPrimary == other.onPrimary &&
          primarySoft == other.primarySoft &&
          primaryLine == other.primaryLine &&
          secondary == other.secondary &&
          onSecondary == other.onSecondary &&
          secondarySoft == other.secondarySoft &&
          border == other.border &&
          input == other.input &&
          ring == other.ring &&
          surfaceHighlight == other.surfaceHighlight &&
          surfaceShadow == other.surfaceShadow &&
          info == other.info &&
          infoSoft == other.infoSoft &&
          success == other.success &&
          successSoft == other.successSoft &&
          warning == other.warning &&
          warningSoft == other.warningSoft &&
          destructive == other.destructive &&
          onDestructive == other.onDestructive &&
          destructiveSoft == other.destructiveSoft;

  @override
  int get hashCode => Object.hashAll([
    brightness,
    background,
    backgroundSecondary,
    card,
    muted,
    inset,
    foreground,
    mutedForeground,
    faintForeground,
    primary,
    onPrimary,
    primarySoft,
    primaryLine,
    secondary,
    onSecondary,
    secondarySoft,
    border,
    input,
    ring,
    surfaceHighlight,
    surfaceShadow,
    info,
    infoSoft,
    success,
    successSoft,
    warning,
    warningSoft,
    destructive,
    onDestructive,
    destructiveSoft,
  ]);
}
