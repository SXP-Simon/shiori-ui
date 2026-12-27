# Shiori UI（栞）

> The Flutter component library for [Shiori](https://github.com/SXP-Simon/shiori). Mobile and desktop layouts share the same palette and controls.

**English** · [简体中文](README.zh-CN.md) · [Changelog](CHANGELOG.md) · [MIT License](LICENSE)

---

Shiori UI pairs a hand-lettered wordmark with botanical line art, translucent selections and four palettes. The host app supplies navigation, data, media playback and storage.

- `NouveauAdaptiveShell` moves navigation from a floating dock to a compact rail or an expanded sidebar as the window grows.
- `NouveauPosterLayout` keeps grids and loading placeholders aligned. The spotlight switches between portrait and landscape art.
- Keyboard focus, mouse dragging and reduced motion work across controls and carousels.
- Built-in labels and tooltips follow the host’s Flutter locale. Chinese locales use Simplified Chinese, with English as the default. Pass a label explicitly to keep it unchanged when the locale switches.
- The library bundles Playfair Display and [Shiori Text](assets/fonts/README.md), derived from LXGW WenKai Lite. Its only runtime dependency is the Flutter SDK.

## Installation

See [pubspec.yaml](pubspec.yaml) for the supported SDKs.

```yaml
dependencies:
  shiori_ui:
    git:
      url: https://github.com/SXP-Simon/shiori-ui.git
      ref: main
```

For a local checkout use a relative path.

```yaml
dependencies:
  shiori_ui:
    path: ../shiori-ui
```

Import the library from a single entry point.

```dart
import 'package:shiori_ui/shiori_ui.dart';
```

## Quick Start

```dart
MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.defaultPalette, Brightness.light),
  darkTheme: buildNouveauTheme(BotanicalPalette.defaultPalette, Brightness.dark),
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
    labels: const ['Home', 'Schedule', 'Browse', 'Library'],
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
| **Prism Primitives** | `PrismPress`, `PrismGlassSurface`, `PrismGlassDock`, `NouveauGlassCircleButton`, `PillOption`, `PrismSegmentedPill`, `PrismGlyphBadge`, `PrismSectionHeader`, `PrismGroupedCard`, `PrismListRow`, `PlayingWaveBars`, `NouveauDragScroll`, `NouveauNetworkImage`, `NouveauNetworkImageScope`, `NouveauStreamingShimmer`, `NouveauEmptyImageFrame`, `NouveauBotanicalPlaceholder` |
| **Pills & Day Strip** | `NouveauTokenPill`, `NouveauFactPill`, `NouveauSectionLinkPill`, `NouveauSelectablePill`, `NouveauDayPillItem`, `NouveauDayPillStrip` |
| **Navigation & Search** | `NouveauAdaptiveShell`, `NouveauSearchBar`, `NouveauCapsuleIconButton`, `NouveauFilterCapsuleButton`, `NouveauGoldSpinActionButton`, `NouveauFilterOption`, `NouveauFilterGroupData`, `NouveauLabeledFilterRow`, `NouveauFilterPanel` |
| **Cards & Timeline** | `NouveauPosterLayout`, `NouveauPosterCard` (`AnimePosterCard`), `NouveauAudioDualBadge`, `ResumeBackdropCard` (`NouveauResumeCard`), `NouveauHeroSlide`, `NouveauHeroSpotlightCarousel`, `RankMedallion`, `NouveauRankingRowCard`, `NouveauVineTimelineRow` |
| **Detail** | `NouveauDetailHeroHeader`, `NouveauSeasonItem`, `NouveauSeasonStrip`, `NouveauExpandableText`, `NouveauEpisodeItem`, `NouveauEpisodePillGrid` |
| **Overlays & States** | `NouveauGlassBottomSheet`, `showNouveauGlassBottomSheet`, `NouveauEditorSurface`, `NouveauPillFieldSurface`, `NouveauSelectOption`, `NouveauSelectOptionTile`, `showNouveauSelectOptionSheet`, `NouveauCrestEmptyState`, `NouveauHomeSkeleton`, `NouveauPosterGridSkeleton`, `NouveauTimelineSkeleton` |
| **Theater Chrome** | `NouveauTheaterWorkbench`, `NouveauTheaterConsoleCard`, `NouveauTheaterConsoleRow`, `NouveauTheaterRoutePill`, `NouveauTheaterPrimaryPill`, `NouveauCinemaTopBar`, `NouveauCinemaSkipButton`, `NouveauCinemaSpeedPopupButton`, `NouveauCinemaSubtitleTrack`, `NouveauCinemaSubtitlePopupButton`, `NouveauCinemaNextButton`, `NouveauCinemaLoadingOverlay`, `NouveauCinemaRetryPill`, `NouveauCinemaSeekHud` |

Wrap the navigator in `NouveauNetworkImageScope` to customize loading for selected hosts. Return the original provider for other images. Thumbnails, fallback artwork and Hero transitions use the same resolver.

Use `NouveauCinemaSeekHud` to show how far a swipe moves through a video. Pass the starting time, the clamped destination and the duration. Set `cancelling` when a swipe will be discarded and `committed` while briefly showing the final position.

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
