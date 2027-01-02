# Shiori UI（栞）

> The Flutter component library for [Shiori](https://github.com/umbrae-lab/shiori). Mobile and desktop layouts share the same palette and controls.

**English** · [简体中文](https://github.com/umbrae-lab/shiori-ui/blob/main/README.zh-CN.md) · [Changelog](https://github.com/umbrae-lab/shiori-ui/blob/main/CHANGELOG.md) · [MIT License](https://github.com/umbrae-lab/shiori-ui/blob/main/LICENSE)

---

**For contributors** · [Repository guidance](https://github.com/umbrae-lab/shiori-ui/blob/main/AGENTS.md) · [Component standards](https://github.com/umbrae-lab/shiori-ui/blob/main/doc/components.zh-CN.md) · [Offline showcase](https://github.com/umbrae-lab/shiori-ui/blob/main/example/lib/main.dart) · [All exports](https://github.com/umbrae-lab/shiori-ui/blob/main/lib/shiori_ui.dart)

Open “组件体验” from the example home page. Select English and try the four palettes, light or dark mode, larger text and compact density. Open **Try controls** to find a widget by name, change its state and expand **Show usage** for selectable Dart snippets. Bookmark data, reorderable items and the playback clock are simulated locally.

Shiori UI pairs a hand-lettered wordmark with botanical line art, translucent selections and four palettes. The host app supplies navigation, data, media playback and storage.

- `NouveauAdaptiveShell` moves navigation from a floating dock to a compact rail or an expanded sidebar as the window grows.
- `NouveauPosterLayout` keeps grids and loading placeholders aligned. The spotlight switches between portrait and landscape art.
- `NouveauPosterCard.onSecondaryAction` handles long press, right-click, the menu key, Shift+F10 and screen readers. Return the dialog future to avoid opening it twice.
- Set `enabled: false` on a segmented control during an update. For pasteable tokens, `NouveauTextField(sensitive: true)` requests no autocorrection, autofill or keyboard learning. Android keeps the standard keyboard for visible text. Use `obscureText` separately for masking.
- Keyboard focus, mouse dragging and reduced motion work across controls and carousels.
- Built-in labels and tooltips follow the host’s Flutter locale. Chinese locales use Simplified Chinese, with English as the default. Pass a label explicitly to keep it unchanged when the locale switches.
- The library bundles Playfair Display and [Shiori Text](https://github.com/umbrae-lab/shiori-ui/blob/main/assets/fonts/README.md), derived from LXGW WenKai Lite. Its only runtime dependency is the Flutter SDK.

## Installation

See [pubspec.yaml](https://github.com/umbrae-lab/shiori-ui/blob/main/pubspec.yaml) for the supported SDKs.

In the host Flutter project, resolve the current main commit once. Review and commit the resulting `pubspec.yaml` and `pubspec.lock` with the same full Git revision.

```sh
repo=https://github.com/umbrae-lab/shiori-ui.git
rev=$(git ls-remote --exit-code "$repo" refs/heads/main | cut -f1)
test -n "$rev" && flutter pub add "shiori_ui@{git: {url: $repo, ref: '$rev'}}"
```

For local development only, add this to the host’s untracked `pubspec_overrides.yaml`. Restore the previous overrides before testing the pinned Git version.

```yaml
dependency_overrides:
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

## Empty lists and retries

Place `NouveauCrestEmptyState.sliver` last in a vertical `CustomScrollView`. It centers the crest, message, action and optional `footer` together below the header. On short screens the whole page scrolls. In the example, open **书签匣 → 空态与骨架 → 预览加载失败** and tap retry or pull down to return.

```dart
Widget emptyShelf(BuildContext context, Widget header, VoidCallback browse) {
  return CustomScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    slivers: [
      SliverToBoxAdapter(child: header),
      NouveauCrestEmptyState.sliver(
        title: 'No bookmarks yet',
        subtitle: 'Use the bookmark on a show to save it here.',
        actionLabel: 'Explore',
        onAction: browse,
        bottomPadding: NouveauAdaptiveShell.bottomInsetOf(context),
      ),
    ],
  );
}
```

Read the inset inside the shell page. It includes the space covered by the dock and the remaining bottom safe area. If the enclosing layout already reserves this space, leave the sliver’s `bottomPadding` at zero. Regular lists and grids can use `NouveauAdaptiveShell.scrollPaddingOf(context)` for the inset plus 24 logical pixels of spacing.

Use `NouveauSliverRemainingSpace(child: notice)` for a custom notice. In a card or bounded panel, use the box constructor `NouveauCrestEmptyState`. Its original bottom allowance is 96 logical pixels, so set `bottomPadding: 0` inside an already padded card.

## Component Catalog

| Category | Exports |
| --- | --- |
| **Pages and actions** | `NouveauPage`, `NouveauAppBar`, `NouveauButton`, `NouveauButtonVariant`, `NouveauIconButton`, `NouveauMenu`, `NouveauMenuItem`, `NouveauTooltip`, `NouveauBadge`, `NouveauLicensePage` |
| **Metrics** | `NouveauMetrics`, `NouveauTypography`, `NouveauControlSize`, `buildNouveauTheme`, `nouveauSystemBars`, `nouveauPageTransitions` |
| **Input** | `NouveauTextField`, `NouveauFieldStyle`, `NouveauDropdown`, `NouveauSelectableText`, `NouveauSelectionArea`, `NouveauTextRole`, `NouveauFormMessage`, `NouveauSlider` |
| **Rows** | `NouveauCard`, `NouveauListTile`, `NouveauExpansionTile`, `NouveauCheckboxTile`, `NouveauSwitch`, `NouveauSwitchTile`, `NouveauChip`, `NouveauDivider`, `NouveauReorderableList`, `NouveauReorderableRow` |
| **Tabs and actions** | `NouveauTabs`, `NouveauHeadingBar`, `NouveauActionButtons`, `NouveauScrollStrip`, `NouveauSelectPill`, `NouveauOptionPicker`, `NouveauRefreshIndicator` |
| **Feedback** | `NouveauProgressBar`, `NouveauSpinner`, `NouveauToast`, `showNouveauToast`, `dismissNouveauToast`, `NouveauDialog`, `showNouveauConfirmation`, `showNouveauMessage`, `NouveauChoiceCard` |
| **Sharing** | `ShioriBookmark`, `ShioriLaunchScreen`, `NouveauBrandIcon`, `NouveauShareContent`, `NouveauSharePanel`, `NouveauSharePreview`, `NouveauShareDialog`, `NouveauShareCard`, `NouveauMatrixCode` |
| **Catalog and downloads** | `NouveauHistoryCard`, `NouveauPosterSpotlight`, `NouveauDownloadPanel`, `NouveauDownloadTile`, `NouveauDownloadCard`, `NouveauDownloadRow`, `NouveauReleaseNotes` |
| **Profiles and discussion** | `NouveauAvatar`, `NouveauProfileHeader`, `NouveauIdentityCard`, `NouveauPostCard`, `NouveauThreadFeed`, `NouveauActivityCalendar`, `NouveauDistributionRow`, `NouveauStatusLegend`, `NouveauScoreHistogram`, `NouveauCompositionMeter`, `NouveauCompositionRing`, `NouveauMascotMood`, `NouveauBookmarkMascot`, `NouveauVitalityRow`, `NouveauTasteMap`, `NouveauTasteTagChip`, `NouveauTasteStrip`, `NouveauTastePersonaCard`, `NouveauTasteGuideBanner`, `NouveauTasteShareCard`, `NouveauCastRail`, `NouveauCreditCard` |
| **Playback** | `NouveauCinemaTransport`, `NouveauCinemaSeekBar`, `NouveauCinemaPositionIndicator`, `NouveauCinemaPlayPauseButton`, `NouveauCinemaFullscreenButton`, `NouveauCinemaCaption`, `NouveauCinemaCaptionEditor`, `NouveauCinemaShortcutEditor` |
| **Theme & Palettes** | `BotanicalPalette`, `BotanicalPaletteLabelX`, `NouveauColors`, `NouveauPalette`, `NouveauMotion`, `NouveauThemeExtension`, `NouveauContextX`, `buildNouveauTheme`, `kNouveauDisplayFont`, `kNouveauCjkFont`, `kNouveauCjkFallback` |
| **Botanical Ornaments** | `NouveauWaveDivider`, `NouveauArchFrame`, `NouveauVineCard`, `NouveauVineButton`, `ShioriCrest`, `ShioriCrestPainter`, `NouveauBotanicalOrb`, `ShioriWordmark`, `NouveauSprig` |
| **Prism Primitives** | `PrismPress`, `PrismGlassSurface`, `PrismGlassDock`, `NouveauGlassCircleButton`, `PillOption`, `PrismSegmentedPill`, `PrismGlyphBadge`, `PrismSectionHeader`, `PrismGroupedCard`, `PrismListRow`, `PlayingWaveBars`, `NouveauDragScroll`, `NouveauNetworkImage`, `NouveauNetworkImageScope`, `NouveauStreamingShimmer`, `NouveauEmptyImageFrame`, `NouveauBotanicalPlaceholder` |
| **Pills & Day Strip** | `NouveauTokenPill`, `NouveauFactPill`, `NouveauSectionLinkPill`, `NouveauSelectablePill`, `NouveauDayPillItem`, `NouveauDayPillStrip` |
| **Navigation & Search** | `NouveauAdaptiveShell`, `NouveauSearchBar`, `NouveauCapsuleIconButton`, `NouveauFilterCapsuleButton`, `NouveauGoldSpinActionButton`, `NouveauFilterOption`, `NouveauFilterGroupData`, `NouveauLabeledFilterRow`, `NouveauFilterPanel` |
| **Cards & Timeline** | `NouveauPosterLayout`, `NouveauPosterCard` (`AnimePosterCard`), `NouveauAudioDualBadge`, `ResumeBackdropCard` (`NouveauResumeCard`), `NouveauHeroSlide`, `NouveauHeroSpotlightCarousel`, `RankMedallion`, `NouveauRankingRowCard`, `NouveauVineTimelineRow` |
| **Detail** | `NouveauDetailHeroHeader`, `NouveauSeasonItem`, `NouveauSeasonStrip`, `NouveauExpandableText`, `NouveauEpisodeItem`, `NouveauEpisodePillGrid` |
| **Overlays & States** | `NouveauGlassBottomSheet`, `showNouveauGlassBottomSheet`, `NouveauEditorSurface`, `NouveauPillFieldSurface`, `NouveauSelectOption`, `NouveauSelectOptionTile`, `showNouveauSelectOptionSheet`, `NouveauCrestEmptyState`, `NouveauSliverRemainingSpace`, `NouveauHomeSkeleton`, `NouveauPosterGridSkeleton`, `NouveauTimelineSkeleton` |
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
