import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'nouveau_palette.dart';
import 'nouveau_metrics.dart';

/// Bundled package font family for Latin display serif (`PlayfairDisplay`).
///
/// NOTE: `package:` is intentionally omitted on individual [TextStyle]
/// declarations because Flutter prefixes every entry of `fontFamilyFallback`
/// when `package:` is set.
const String kNouveauDisplayFont = 'packages/shiori_ui/PlayfairDisplay';

/// Bundled package font family for CJK serif/handwriting (`LXGWWenKai`).
const String kNouveauCjkFont = 'packages/shiori_ui/LXGWWenKai';

/// Fallback chain ensuring `LXGWWenKai` resolves both when consumed as a
/// package and when loaded directly by the host app.
const List<String> kNouveauCjkFallback = <String>[
  kNouveauCjkFont,
  'LXGWWenKai',
];

abstract final class NouveauMotion {
  static const Duration organic = Duration(milliseconds: 560);
  static const Duration quick = Duration(milliseconds: 260);
  static const Curve curve = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve ease = Curves.easeInOutCubic;
}

@immutable
class NouveauThemeExtension extends ThemeExtension<NouveauThemeExtension> {
  const NouveauThemeExtension({required this.palette, required this.kind});

  final NouveauPalette palette;
  final BotanicalPalette kind;

  @override
  NouveauThemeExtension copyWith({
    NouveauPalette? palette,
    BotanicalPalette? kind,
  }) {
    return NouveauThemeExtension(
      palette: palette ?? this.palette,
      kind: kind ?? this.kind,
    );
  }

  @override
  NouveauThemeExtension lerp(
    covariant ThemeExtension<NouveauThemeExtension>? other,
    double t,
  ) {
    if (other is! NouveauThemeExtension) return this;
    return NouveauThemeExtension(
      palette: palette.lerp(other.palette, t),
      kind: t < 0.5 ? kind : other.kind,
    );
  }
}

extension NouveauContextX on BuildContext {
  NouveauPalette get nouveau {
    final ext = Theme.of(this).extension<NouveauThemeExtension>();
    if (ext != null) return ext.palette;
    return NouveauPalette.of(
      BotanicalPalette.defaultPalette,
      Theme.of(this).brightness,
    );
  }

  BotanicalPalette get nouveauKind {
    final ext = Theme.of(this).extension<NouveauThemeExtension>();
    return ext?.kind ?? BotanicalPalette.defaultPalette;
  }
}

/// Shared text roles for composing a page with the current [TextTheme].
///
/// These roles retain the host's locale, font family, spacing and contrast.
/// For example, set a section title's style to
/// `Theme.of(context).textTheme.sectionHeading`. Apply a semantic color at the
/// point of use when the same role appears on a different surface.
extension NouveauTypography on TextTheme {
  /// A title for an independent section or a sheet.
  TextStyle? get sectionHeading =>
      titleMedium?.copyWith(fontWeight: FontWeight.w700);

  /// A compact heading over a group of rows.
  TextStyle? get groupHeading =>
      titleSmall?.copyWith(fontWeight: FontWeight.w700);

  /// A row title under a group heading.
  TextStyle? get itemTitle => titleSmall?.copyWith(fontWeight: FontWeight.w600);

  /// A short, actionable label inside continuous text.
  TextStyle? get inlineAction =>
      labelLarge?.copyWith(fontWeight: FontWeight.w700);

  /// A small label such as a count or a metadata heading.
  TextStyle? get metadataLabel =>
      labelSmall?.copyWith(fontWeight: FontWeight.w600);

  /// The value aligned to the label in a row of metadata.
  TextStyle? get metadataValue =>
      bodyMedium?.copyWith(fontWeight: FontWeight.w500, height: 1.35);

  /// Multi-line instructions for fields and pickers.
  TextStyle? get helpParagraph => bodySmall?.copyWith(height: 1.5);
}

/// Transparent system bars over the actual surface, including dark media
/// surfaces inside a light app. iOS expects the background brightness, while
/// Android expects the icon brightness for each bar.
SystemUiOverlayStyle nouveauSystemBars(Brightness surfaceBrightness) {
  final icons = surfaceBrightness == Brightness.dark
      ? Brightness.light
      : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarBrightness: surfaceBrightness,
    statusBarIconBrightness: icons,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: icons,
  );
}

/// Platform transitions used for Shiori routes, including Android predictive
/// back and the interactive back gesture on Apple platforms.
const nouveauPageTransitions = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
    TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
    TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
  },
);

/// Build a complete theme from a preset [BotanicalPalette]. Hosts can tune
/// geometry and route transitions without copying palette, component or
/// typography configuration.
ThemeData buildNouveauTheme(
  BotanicalPalette palette,
  Brightness brightness, {
  NouveauMetrics metrics = const NouveauMetrics(),
  PageTransitionsTheme pageTransitions = nouveauPageTransitions,
}) => buildNouveauThemeFromPalette(
  NouveauPalette.of(palette, brightness),
  metrics: metrics,
  pageTransitions: pageTransitions,
);

/// Build a complete theme from any arbitrary dual-token ([primary], [secondary])
/// seed pair via OKLCH color fusion.
ThemeData buildNouveauThemeFromSeeds({
  required Color primary,
  required Color secondary,
  required Brightness brightness,
  BotanicalPalette kind = BotanicalPalette.defaultPalette,
  NouveauMetrics metrics = const NouveauMetrics(),
  PageTransitionsTheme pageTransitions = nouveauPageTransitions,
}) => buildNouveauThemeFromPalette(
  NouveauPalette.fromSeeds(
    primary: primary,
    secondary: secondary,
    brightness: brightness,
    kind: kind,
  ),
  metrics: metrics,
  pageTransitions: pageTransitions,
);

/// Build a complete [ThemeData] from a resolved [NouveauPalette].
ThemeData buildNouveauThemeFromPalette(
  NouveauPalette p, {
  NouveauMetrics metrics = const NouveauMetrics(),
  PageTransitionsTheme pageTransitions = nouveauPageTransitions,
}) {
  final palette = p.kind;
  final brightness = p.brightness;
  final scheme = p.scheme;
  // Standard Material overlays have no backdrop blur. Composite the card
  // against paper once so the text beneath a modal cannot show through it.
  final modalSurface = Color.alphaBlend(
    scheme.surfaceContainerLow,
    scheme.surface,
  );
  // Keep framework snack bars and NouveauToast legible over photos and video.
  final dark = brightness == Brightness.dark;
  final noticeSurface = Color.alphaBlend(
    scheme.primary.withValues(alpha: dark ? .05 : .035),
    (dark ? scheme.surfaceContainerHigh : scheme.surface).withValues(alpha: 1),
  );

  const displayFont = kNouveauDisplayFont;
  const cjkFont = kNouveauCjkFont;
  const cjkFallback = kNouveauCjkFallback;

  final textTheme = TextTheme(
    displaySmall: TextStyle(
      fontFamily: displayFont,
      fontFamilyFallback: cjkFallback,
      fontSize: 30,
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: scheme.onSurface,
    ),
    headlineMedium: TextStyle(
      fontFamily: displayFont,
      fontFamilyFallback: cjkFallback,
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: scheme.onSurface,
    ),
    titleLarge: TextStyle(
      fontFamily: displayFont,
      fontFamilyFallback: cjkFallback,
      fontSize: 26,
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: scheme.onSurface,
    ),
    titleMedium: TextStyle(
      fontFamily: displayFont,
      fontFamilyFallback: cjkFallback,
      fontSize: 16.5,
      fontWeight: FontWeight.w600,
      height: 1.28,
      color: scheme.onSurface,
    ),
    bodyLarge: TextStyle(
      fontFamily: cjkFont,
      fontFamilyFallback: cjkFallback,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.32,
      color: scheme.onSurface,
    ),
    bodyMedium: TextStyle(
      fontFamily: cjkFont,
      fontFamilyFallback: cjkFallback,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.45,
      color: scheme.onSurfaceVariant,
    ),
    labelMedium: TextStyle(
      fontFamily: cjkFont,
      fontFamilyFallback: cjkFallback,
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.04,
      color: scheme.onSurface,
    ),
    labelSmall: TextStyle(
      fontFamily: cjkFont,
      fontFamilyFallback: cjkFallback,
      fontSize: 11.5,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.04,
      color: scheme.onSurfaceVariant,
    ),
  );

  final inputRadius = BorderRadius.circular(metrics.fieldRadius);
  const inputGapPadding = 4.0;
  final inputBorder = OutlineInputBorder(
    borderRadius: inputRadius,
    gapPadding: inputGapPadding,
    borderSide: BorderSide(color: p.hairline, width: 1),
  );

  // A null state lets Material retain the native disabled and error styles.
  WidgetStateProperty<Color?> whenSelected(Color color) =>
      WidgetStateProperty<Color?>.fromMap({
        WidgetState.disabled: null,
        WidgetState.error: null,
        WidgetState.selected: color,
        WidgetState.any: null,
      });

  final accentSide = BorderSide(color: p.accentStroke);
  final focusSide = BorderSide(color: scheme.primary, width: 1.4);
  final actionStyle =
      FilledButton.styleFrom(
        shape: const StadiumBorder(),
        textStyle: textTheme.labelMedium,
        padding: metrics.actionPadding,
        backgroundColor: p.accentFill,
        foregroundColor: p.accentInk,
        shadowColor: p.shadowColor,
      ).copyWith(
        side: WidgetStateProperty<BorderSide?>.fromMap({
          WidgetState.disabled: null,
          WidgetState.focused: focusSide,
          WidgetState.any: accentSide,
        }),
      );

  return ThemeData(
    useMaterial3: true,
    pageTransitionsTheme: pageTransitions,
    fontFamily: cjkFont,
    fontFamilyFallback: cjkFallback,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    textTheme: textTheme,
    extensions: [
      NouveauThemeExtension(palette: p, kind: palette),
      metrics,
    ],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      // A transparent app bar cannot infer the paper color underneath it.
      systemOverlayStyle: nouveauSystemBars(brightness),
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shadowColor: p.shadowColor,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(metrics.cardRadius),
        side: BorderSide(color: p.hairline, width: 1),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: WidgetStateBorderSide.fromMap({
        WidgetState.disabled: BorderSide(color: p.hairline),
        WidgetState.focused: focusSide,
        WidgetState.selected: accentSide,
        WidgetState.any: BorderSide(color: p.hairline),
      }),
      backgroundColor: scheme.surfaceContainerLow,
      selectedColor: p.accentFill,
      secondarySelectedColor: p.accentFill,
      checkmarkColor: p.accentInk,
      labelStyle: textTheme.labelMedium?.copyWith(
        color: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return scheme.onSurface.withValues(alpha: 0.38);
          }
          return states.contains(WidgetState.selected)
              ? p.accentInk
              : scheme.onSurface;
        }),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.accentInk,
      selectionColor: p.accentHighlight,
      selectionHandleColor: p.accentInk,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      contentPadding: metrics.fieldPadding,
      border: inputBorder,
      enabledBorder: inputBorder,
      disabledBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        gapPadding: inputGapPadding,
        borderSide: BorderSide(
          color: p.hairline.withValues(alpha: 0.6),
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        gapPadding: inputGapPadding,
        borderSide: focusSide,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        gapPadding: inputGapPadding,
        borderSide: BorderSide(color: scheme.error, width: 1.1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        gapPadding: inputGapPadding,
        borderSide: BorderSide(color: scheme.error, width: 1.5),
      ),
      hintStyle: textTheme.bodyMedium,
      labelStyle: textTheme.bodyMedium,
      errorStyle: textTheme.labelSmall?.copyWith(color: scheme.error),
      floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
        final base = textTheme.labelMedium ?? const TextStyle(fontSize: 12.5);
        if (states.contains(WidgetState.error)) {
          return base.copyWith(color: scheme.error);
        }
        if (states.contains(WidgetState.focused)) {
          return base.copyWith(color: p.accentInk);
        }
        return base.copyWith(color: scheme.onSurfaceVariant);
      }),
    ),
    popupMenuTheme: PopupMenuThemeData(color: modalSurface),
    tooltipTheme: TooltipThemeData(
      constraints: const BoxConstraints(maxWidth: 360, minHeight: 30),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      textStyle: textTheme.labelMedium?.copyWith(color: scheme.onSurface),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(metrics.fieldRadius),
        border: Border.all(color: p.hairline),
        color: Color.alphaBlend(scheme.surfaceContainerHigh, scheme.surface),
      ),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: textTheme.bodyLarge,
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(modalSurface),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: p.hairline),
          ),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: modalSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(metrics.modalRadius),
        side: BorderSide(color: p.hairline, width: 1),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: modalSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(metrics.modalRadius),
        ),
        side: BorderSide(color: p.hairline, width: 1),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(style: actionStyle),
    elevatedButtonTheme: ElevatedButtonThemeData(style: actionStyle),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: p.accentInk),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        side: BorderSide(color: p.hairline, width: 1),
        foregroundColor: p.accentInk,
        textStyle: textTheme.labelMedium,
        padding: metrics.actionPadding,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        foregroundColor: whenSelected(p.accentInk),
        backgroundColor: whenSelected(p.accentFill),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: p.accentFill,
        selectedForegroundColor: p.accentInk,
        side: accentSide,
      ),
    ),
    listTileTheme: ListTileThemeData(
      selectedColor: p.accentInk,
      selectedTileColor: p.accentFill,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: whenSelected(p.accentInk),
      trackColor: whenSelected(p.accentHighlight),
      trackOutlineColor: whenSelected(p.accentStroke),
      trackOutlineWidth: const WidgetStatePropertyAll(1),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: whenSelected(p.accentHighlight),
      checkColor: whenSelected(p.accentInk),
      side: WidgetStateBorderSide.fromMap({
        WidgetState.disabled: null,
        WidgetState.error: null,
        WidgetState.focused: focusSide,
        WidgetState.selected: accentSide,
        WidgetState.any: BorderSide(color: scheme.outline, width: 1.4),
      }),
    ),
    radioTheme: RadioThemeData(fillColor: whenSelected(p.accentInk)),
    sliderTheme: SliderThemeData(
      activeTrackColor: scheme.primary,
      inactiveTrackColor: p.accentFill,
      thumbColor: p.accentInk,
    ),
    dividerTheme: DividerThemeData(color: p.hairline, thickness: 1, space: 1),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: noticeSurface,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      actionTextColor: p.accentInk,
      closeIconColor: scheme.onSurfaceVariant,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: scheme.primary.withValues(alpha: .22)),
      ),
    ),
  );
}
