# Shiori UI（栞）

> The Flutter component library for [Shiori](https://github.com/SXP-Simon/shiori). Mobile and desktop layouts share the same palette and controls.

**English** · [简体中文](README.zh-CN.md) · [Changelog](CHANGELOG.md) · [MIT License](LICENSE)

---

Four botanical palettes, a ribbon wordmark and line-drawn flowers connect the phone and desktop layouts. The host app supplies navigation callbacks, data, media playback and storage.

- Supply a `railHeader` to use the floating dock, compact rail and expanded sidebar in `NouveauAdaptiveShell`. The default breakpoints are 840 and 1100 logical pixels.
- `NouveauPosterLayout` shares responsive columns, gutters and caption heights across grids and skeletons. The spotlight uses portrait artwork on phones and widescreen artwork on larger displays.
- `PrismPress` supports keyboard activation and visible focus. Drag horizontal shelves with a mouse, use arrow keys on the carousel and respect system preferences for reduced motion.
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
      ref: main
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
    railHeader: const ShioriWordmark(),
    railDecoration: const NouveauSprig(),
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

Read `context.nouveau` inside a themed widget. Use `accentFill` and `accentStroke` for a selected control, `accentInk` for its text and icon, and `accentHighlight` while pressed. Use the opaque `scheme.primaryContainer` over artwork. For theme pickers, pass `NouveauPalette.of(kind, brightness).swatchColor` to each `NouveauBotanicalOrb`.

## Component Catalog

| Category | Exports |
| --- | --- |
| **Theme & Palettes** | `BotanicalPalette`, `BotanicalPaletteLabelX`, `NouveauColors`, `NouveauPalette`, `NouveauMotion`, `NouveauThemeExtension`, `NouveauContextX`, `buildNouveauTheme`, `kNouveauDisplayFont`, `kNouveauCjkFont`, `kNouveauCjkFallback` |
| **Botanical Ornaments** | `NouveauWaveDivider`, `NouveauArchFrame`, `NouveauVineCard`, `NouveauVineButton`, `ShioriCrest`, `ShioriCrestPainter`, `NouveauBotanicalOrb`, `ShioriWordmark`, `NouveauSprig` |
| **Prism Primitives** | `PrismPress`, `PrismGlassSurface`, `PrismGlassDock`, `NouveauGlassCircleButton`, `PillOption`, `PrismSegmentedPill`, `PrismGlyphBadge`, `PrismSectionHeader`, `PrismGroupedCard`, `PrismListRow`, `PlayingWaveBars`, `NouveauDragScroll`, `NouveauNetworkImage`, `NouveauStreamingShimmer`, `NouveauEmptyImageFrame`, `NouveauBotanicalPlaceholder` |
| **Pills & Day Strip** | `NouveauTokenPill`, `NouveauFactPill`, `NouveauSectionLinkPill`, `NouveauSelectablePill`, `NouveauDayPillItem`, `NouveauDayPillStrip` |
| **Navigation & Search** | `NouveauAdaptiveShell`, `NouveauSearchBar`, `NouveauCapsuleIconButton`, `NouveauFilterCapsuleButton`, `NouveauGoldSpinActionButton`, `NouveauFilterOption`, `NouveauFilterGroupData`, `NouveauLabeledFilterRow`, `NouveauFilterPanel` |
| **Cards & Timeline** | `NouveauPosterLayout`, `NouveauPosterCard` (`AnimePosterCard`), `NouveauAudioDualBadge`, `ResumeBackdropCard` (`NouveauResumeCard`), `NouveauHeroSlide`, `NouveauHeroSpotlightCarousel`, `RankMedallion`, `NouveauRankingRowCard`, `NouveauVineTimelineRow` |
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
