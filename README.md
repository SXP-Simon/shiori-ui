# Shiori UI（栞）

> Standalone Flutter UI component library extracted verbatim from [`SXP-Simon/shiori`](https://github.com/SXP-Simon/shiori) (`main` @ `eb033f9`) with zero visual or aesthetic changes.

**English** · [简体中文](README.zh-CN.md) · [Changelog](CHANGELOG.md) · [MIT License](LICENSE)

---

`shiori_ui` extracts every theme token, botanical Art Nouveau ornament, Prism liquid-glass control, card, timeline row, detail header, episode pill grid, frosted sheet, empty/skeleton state, and responsive theater chrome widget from `SXP-Simon/shiori` into a decoupled pure-UI Flutter package.

- **100% Original Aesthetic Fidelity**: Exact colors, alphas, radii (`24` / `28` / `32` / `999`), shadows, `BackdropFilter` blur sigmas, `NouveauMotion` curves, `CustomPainter` Bézier paths, and Material 3 `ThemeData`.
- **4 Botanical Palettes + Obsidian Dark Mode**: `BotanicalPalette.celadon`, `iris`, `coralRose`, and `azure` with warm/tinted daylight surfaces and pure neutral obsidian (`#08080A`) + smoked translucent black dark mode.
- **Bundled Original Typography**: `PlayfairDisplay` (variable + italic) paired with `LXGWWenKai` (regular + medium) using package-prefixed families (`kNouveauDisplayFont`, `kNouveauCjkFont`).
- **Zero Heavy Runtime Plugins**: Depends only on `flutter`. No `dio`, `html`, `shared_preferences`, `media_kit`, `webview_flutter`, or `wakelock_plus`.
- **Drop-In Friendly Names**: Preserves original public names (`buildNouveauTheme`, `NouveauPalette`, `NouveauColors`, `NouveauArchFrame`, `NouveauVineCard`, `NouveauVineButton`, `ShioriCrest`, `PrismGlassDock`, `PrismSegmentedPill`, `PrismGroupedCard`, `PrismListRow`, `AnimePosterCard`, `ResumeBackdropCard`, etc.).

## Installation

Requires Dart `^3.10.0` and Flutter `>=3.40.0`.

```yaml
dependencies:
  shiori_ui:
    git:
      url: https://github.com/SXP-Simon/shiori-ui.git
      ref: feat/shiori-extracted-ui
```

Or locally:

```yaml
dependencies:
  shiori_ui:
    path: ../shiori-ui
```

Import the unified barrel:

```dart
import 'package:shiori_ui/shiori_ui.dart';
```

## Quick Start

```dart
MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.azure, Brightness.light),
  darkTheme: buildNouveauTheme(BotanicalPalette.azure, Brightness.dark),
  themeMode: ThemeMode.system,
  themeAnimationDuration: NouveauMotion.organic,
  themeAnimationCurve: NouveauMotion.ease,
  home: NouveauAdaptiveShell(
    selectedIndex: index,
    onSelect: (i) => setState(() => index = i),
    icons: const [
      Icons.auto_stories_rounded,
      Icons.schedule_rounded,
      Icons.explore_rounded,
      Icons.bookmark_rounded,
    ],
    labels: const ['首页', '放送表', '探索', '书签匣'],
    pages: pages,
  ),
);
```

## Component Catalog

| Category | Exports |
| --- | --- |
| **Theme & Palettes** | `BotanicalPalette`, `BotanicalPaletteLabelX`, `NouveauColors`, `NouveauPalette`, `NouveauMotion`, `NouveauThemeExtension`, `NouveauContextX`, `buildNouveauTheme`, `kNouveauDisplayFont`, `kNouveauCjkFont`, `kNouveauCjkFallback` |
| **Botanical Ornaments** | `NouveauWaveDivider`, `NouveauArchFrame`, `NouveauVineCard`, `NouveauVineButton`, `ShioriCrest`, `ShioriCrestPainter`, `NouveauBotanicalOrb` |
| **Prism Primitives** | `PrismPress`, `PrismGlassSurface`, `PrismGlassDock`, `NouveauGlassCircleButton`, `PillOption`, `PrismSegmentedPill`, `PrismGlyphBadge`, `PrismSectionHeader`, `PrismGroupedCard`, `PrismListRow`, `PlayingWaveBars`, `NouveauNetworkImage`, `NouveauBotanicalPlaceholder` |
| **Pills & Day Strip** | `NouveauTokenPill`, `NouveauFactPill`, `NouveauSectionLinkPill`, `NouveauSelectablePill`, `NouveauDayPillItem`, `NouveauDayPillStrip` |
| **Navigation & Search** | `NouveauAdaptiveShell`, `NouveauSearchBar`, `NouveauCapsuleIconButton`, `NouveauFilterCapsuleButton`, `NouveauGoldSpinActionButton`, `NouveauFilterOption`, `NouveauFilterGroupData`, `NouveauLabeledFilterRow`, `NouveauFilterPanel` |
| **Cards & Timeline** | `NouveauPosterCard` (`AnimePosterCard`), `NouveauAudioDualBadge`, `ResumeBackdropCard` (`NouveauResumeCard`), `NouveauHeroSlide`, `NouveauHeroSpotlightCarousel`, `RankMedallion`, `NouveauRankingRowCard`, `NouveauVineTimelineRow` |
| **Detail** | `NouveauDetailHeroHeader`, `NouveauSeasonItem`, `NouveauSeasonStrip`, `NouveauExpandableText`, `NouveauEpisodeItem`, `NouveauEpisodePillGrid` |
| **Overlays & States** | `NouveauGlassBottomSheet`, `showNouveauGlassBottomSheet`, `NouveauEditorSurface`, `NouveauPillFieldSurface`, `NouveauSelectOption`, `NouveauSelectOptionTile`, `showNouveauSelectOptionSheet`, `NouveauCrestEmptyState`, `NouveauHomeSkeleton`, `NouveauPosterGridSkeleton`, `NouveauTimelineSkeleton` |
| **Theater Chrome** | `NouveauTheaterWorkbench`, `NouveauTheaterConsoleCard`, `NouveauTheaterConsoleRow`, `NouveauTheaterRoutePill`, `NouveauTheaterPrimaryPill`, `NouveauCinemaTopBar`, `NouveauCinemaSkipButton`, `NouveauCinemaSpeedPopupButton`, `NouveauCinemaSubtitleTrack`, `NouveauCinemaSubtitlePopupButton`, `NouveauCinemaNextButton`, `NouveauCinemaLoadingOverlay`, `NouveauCinemaRetryPill` |

## Verification & Example App

```bash
flutter pub get
flutter analyze
flutter test

cd example
flutter pub get
flutter analyze
flutter test
```
