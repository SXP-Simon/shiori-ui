import 'package:flutter/widgets.dart';

/// Bundled Latin display serif (`Playfair Display`).
const String shioriDisplayFontFamily = 'packages/shiori_ui/Playfair Display';

/// Bundled Latin editorial serif (`Cormorant Garamond`).
const String shioriEditorialFontFamily =
    'packages/shiori_ui/Cormorant Garamond';

/// Bundled CJK high-contrast Mincho/Songti serif (`LXGW Neo ZhiSong`, 霞鹜新致宋).
const String shioriCjkDisplayFontFamily = 'packages/shiori_ui/LXGW Neo ZhiSong';

/// Bundled CJK lyrical Fangsong serif (`Zhuque Fangsong`, 朱雀仿宋).
const String shioriCjkEditorialFontFamily =
    'packages/shiori_ui/Zhuque Fangsong';

/// Fallback chain for display headings, titles, labels, and rubrics:
/// pairs `Playfair Display` with `LXGW Neo ZhiSong` (霞鹜新致宋).
const List<String> shioriDisplayFallback = <String>[
  shioriCjkDisplayFontFamily,
  shioriCjkEditorialFontFamily,
  'LXGW Neo ZhiSong',
  'Zhuque Fangsong',
  'Noto Serif CJK SC',
  'Songti SC',
  'Georgia',
  'serif',
];

/// Fallback chain for editorial prose, subheadings, and italic captions:
/// pairs `Cormorant Garamond` / body Latin with `Zhuque Fangsong` (朱雀仿宋).
const List<String> shioriEditorialFallback = <String>[
  shioriCjkEditorialFontFamily,
  shioriCjkDisplayFontFamily,
  'Zhuque Fangsong',
  'LXGW Neo ZhiSong',
  'LXGW WenKai',
  'Noto Serif CJK SC',
  'Songti SC',
  'Georgia',
  'serif',
];

/// Backwards-compatible alias for the primary CJK serif fallback chain.
const List<String> shioriCjkSerifFallback = shioriDisplayFallback;

/// Editorial Art Nouveau dual-layered typography scale pairing:
/// - **Headings / Titles / Labels / Rubrics**: `Playfair Display` × 霞鹜新致宋 (`LXGW Neo ZhiSong`)
/// - **Subheadings / Prose / Captions**: `Cormorant Garamond` × 朱雀仿宋 (`Zhuque Fangsong`)
///
/// NOTE: `package:` is intentionally omitted from individual [TextStyle]
/// declarations because Flutter prefixes every entry of `fontFamilyFallback`
/// when `package:` is set. Instead, bundled package families carry the
/// explicit `'packages/shiori_ui/'` prefix while system fallbacks remain bare.
@immutable
class ShioriTypography {
  const ShioriTypography({
    required this.display,
    required this.headingLg,
    required this.heading,
    required this.headingSm,
    required this.subheading,
    required this.title,
    required this.bodyLg,
    required this.body,
    required this.bodySm,
    required this.label,
    required this.rubric,
    required this.captionItalic,
  });

  /// Constructs the standard editorial type scale, optionally tinted with [ink]
  /// and [muted] colors.
  factory ShioriTypography.standard({Color? ink, Color? muted}) {
    return ShioriTypography(
      display: TextStyle(
        fontFamily: shioriDisplayFontFamily,
        fontFamilyFallback: shioriDisplayFallback,
        fontSize: 60,
        fontWeight: FontWeight.w700,
        height: 1.1,
        letterSpacing: 0.6,
        color: ink,
      ),
      headingLg: TextStyle(
        fontFamily: shioriDisplayFontFamily,
        fontFamilyFallback: shioriDisplayFallback,
        fontSize: 48,
        fontWeight: FontWeight.w700,
        height: 1.15,
        color: ink,
      ),
      heading: TextStyle(
        fontFamily: shioriDisplayFontFamily,
        fontFamilyFallback: shioriDisplayFallback,
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: ink,
      ),
      headingSm: TextStyle(
        fontFamily: shioriDisplayFontFamily,
        fontFamilyFallback: shioriDisplayFallback,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.28,
        color: ink,
      ),
      subheading: TextStyle(
        fontFamily: shioriEditorialFontFamily,
        fontFamilyFallback: shioriEditorialFallback,
        fontSize: 24,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: muted ?? ink,
      ),
      title: TextStyle(
        fontFamily: shioriDisplayFontFamily,
        fontFamilyFallback: shioriDisplayFallback,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: ink,
      ),
      bodyLg: TextStyle(
        fontFamily: shioriEditorialFontFamily,
        fontFamilyFallback: shioriEditorialFallback,
        fontSize: 18,
        fontWeight: FontWeight.w400,
        height: 1.75,
        color: ink,
      ),
      body: TextStyle(
        fontFamily: shioriDisplayFontFamily,
        fontFamilyFallback: shioriEditorialFallback,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.8,
        color: ink,
      ),
      bodySm: TextStyle(
        fontFamily: shioriDisplayFontFamily,
        fontFamilyFallback: shioriEditorialFallback,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.65,
        color: ink,
      ),
      label: TextStyle(
        fontFamily: shioriDisplayFontFamily,
        fontFamilyFallback: shioriDisplayFallback,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.45,
        letterSpacing: 1.6,
        color: ink,
      ),
      rubric: TextStyle(
        fontFamily: shioriDisplayFontFamily,
        fontFamilyFallback: shioriDisplayFallback,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        height: 1.4,
        letterSpacing: 2.2,
        color: ink,
      ),
      captionItalic: TextStyle(
        fontFamily: shioriEditorialFontFamily,
        fontFamilyFallback: shioriEditorialFallback,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        fontStyle: FontStyle.italic,
        height: 1.55,
        color: muted ?? ink,
      ),
    );
  }

  final TextStyle display;
  final TextStyle headingLg;
  final TextStyle heading;
  final TextStyle headingSm;
  final TextStyle subheading;
  final TextStyle title;
  final TextStyle bodyLg;
  final TextStyle body;
  final TextStyle bodySm;
  final TextStyle label;
  final TextStyle rubric;
  final TextStyle captionItalic;

  /// Returns a copy with [ink] applied to primary text roles and [muted] applied
  /// to secondary editorial roles ([subheading] and [captionItalic]).
  ShioriTypography applyColor(Color ink, Color muted) {
    return ShioriTypography(
      display: display.copyWith(color: ink),
      headingLg: headingLg.copyWith(color: ink),
      heading: heading.copyWith(color: ink),
      headingSm: headingSm.copyWith(color: ink),
      subheading: subheading.copyWith(color: muted),
      title: title.copyWith(color: ink),
      bodyLg: bodyLg.copyWith(color: ink),
      body: body.copyWith(color: ink),
      bodySm: bodySm.copyWith(color: ink),
      label: label.copyWith(color: ink),
      rubric: rubric.copyWith(color: ink),
      captionItalic: captionItalic.copyWith(color: muted),
    );
  }

  ShioriTypography copyWith({
    TextStyle? display,
    TextStyle? headingLg,
    TextStyle? heading,
    TextStyle? headingSm,
    TextStyle? subheading,
    TextStyle? title,
    TextStyle? bodyLg,
    TextStyle? body,
    TextStyle? bodySm,
    TextStyle? label,
    TextStyle? rubric,
    TextStyle? captionItalic,
  }) {
    return ShioriTypography(
      display: display ?? this.display,
      headingLg: headingLg ?? this.headingLg,
      heading: heading ?? this.heading,
      headingSm: headingSm ?? this.headingSm,
      subheading: subheading ?? this.subheading,
      title: title ?? this.title,
      bodyLg: bodyLg ?? this.bodyLg,
      body: body ?? this.body,
      bodySm: bodySm ?? this.bodySm,
      label: label ?? this.label,
      rubric: rubric ?? this.rubric,
      captionItalic: captionItalic ?? this.captionItalic,
    );
  }

  /// Linearly interpolates between two typography scales.
  static ShioriTypography lerp(
    ShioriTypography a,
    ShioriTypography b,
    double t,
  ) {
    if (identical(a, b) || t == 0.0) return a;
    if (t == 1.0) return b;
    TextStyle l(TextStyle sa, TextStyle sb) =>
        TextStyle.lerp(sa, sb, t) ?? (t < 0.5 ? sa : sb);

    return ShioriTypography(
      display: l(a.display, b.display),
      headingLg: l(a.headingLg, b.headingLg),
      heading: l(a.heading, b.heading),
      headingSm: l(a.headingSm, b.headingSm),
      subheading: l(a.subheading, b.subheading),
      title: l(a.title, b.title),
      bodyLg: l(a.bodyLg, b.bodyLg),
      body: l(a.body, b.body),
      bodySm: l(a.bodySm, b.bodySm),
      label: l(a.label, b.label),
      rubric: l(a.rubric, b.rubric),
      captionItalic: l(a.captionItalic, b.captionItalic),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShioriTypography &&
        other.display == display &&
        other.headingLg == headingLg &&
        other.heading == heading &&
        other.headingSm == headingSm &&
        other.subheading == subheading &&
        other.title == title &&
        other.bodyLg == bodyLg &&
        other.body == body &&
        other.bodySm == bodySm &&
        other.label == label &&
        other.rubric == rubric &&
        other.captionItalic == captionItalic;
  }

  @override
  int get hashCode => Object.hash(
    display,
    headingLg,
    heading,
    headingSm,
    subheading,
    title,
    bodyLg,
    body,
    bodySm,
    label,
    rubric,
    captionItalic,
  );
}
