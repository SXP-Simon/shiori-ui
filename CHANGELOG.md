# Changelog

## 0.3.0-pre.16

- Add optional `infoTrailer` slot to `NouveauDetailHeroHeader` so air date, watch status, and score can sit directly beneath the title beside the poster.
- Add `NouveauStarRating`, `NouveauDetailMetricsBar`, and `NouveauDetailActionBar` for actionable above-the-fold detail layouts.
- Extend `NouveauEpisodeItem` with optional `thumbnailUrl`, `subtitle`, and `hasDub`, and add `NouveauEpisodeCard`, `NouveauEpisodeStrip`, and `showNouveauEpisodeSheet` with graceful botanical fallbacks, watched badges, active playing highlight, and optional `DUB` tags.
- Add `NouveauRecommendationRow` displaying thumbnail, title, air date, and collection/score stats.
- Add `NouveauRelationTimeline` and `NouveauRelationTimelineNode` for vertical multi-season series relation graphs.

## 0.3.0-pre.15

- Add optional `brightness`, `onBrightnessChanged`, `lightLabel`, and `darkLabel` parameters to `NouveauShareDialog` so users can switch between light and dark artwork previews and export the selected appearance directly. The toggle disables automatically while `busy`.
- Upgrade `NouveauBookmarkMascot` with a lively mochi squash-stretch-hop-wobble animation on tap and mood changes, subtle haptic feedback, automatic wink reset after the bounce (so tapping never leaves the mascot stuck on `> <`), and reduced-motion support.

## 0.3.0-pre.14

- Make `NouveauMatrixCode` alpha-transparent and theme-synced by default (with a subtle rounded hairline quiet-zone frame and crisp high-contrast module ink), with optional color overrides for opaque exports.
- Add optional `repoLabel` (monochrome GitHub icon + repository link beneath the brand mark) and `codeCaption` (clear source label beneath the QR code) on `NouveauShareCard`, and default `codeSize` to `60`.
- Add optional `footerLink` on `NouveauTasteShareCard` and refine `footerNote` sizing with clean vertical breathing room above the GitHub link.

## 0.3.0-pre.13

- Align `NouveauBookmarkMascot`'s dual-petal botanical side clip to the upper-right temple (matching `ShioriBookmark`'s signature upper-right leaf silhouette) and mirror the gloss highlight pill and floating mood charm to the upper-left.
- Swap `NouveauTasteShareCard`'s footer so the prompt note (`footerNote` / `privacyBadge`) sits left-aligned and the `ShioriWordmark` anchors the bottom-right corner for stronger visual balance.

## 0.3.0-pre.12

- Simplify `NouveauBookmarkMascot` (栞灵) into a clean, modern squishy mochi/mendako-style bookmark blob with zero internal line clutter, a soft ruffled base, low-set expressive eyes (including cheeky `> <` squeeze eyes on tap/nostalgic), and one signature dual-petal botanical side clip.

## 0.3.0-pre.11

- Restore the plump, rounded `NouveauBookmarkMascot` (栞灵) silhouette with stubby waving arms, swallowtail feet, and crown botanical sprout, while subtly weaving **栞** inside the body as twin rounded `干干` gold-foil hairpin clips (`幵`) on the forehead and a delicate gold-stitched `木` ribbon trim hugging the lower belly and swallowtail hem.

## 0.3.0-pre.10

- Redesign `NouveauBookmarkMascot` (栞灵) directly from the calligraphy anatomy of **栞**: twin `干` hairpin-ears forming `幵` on top, a glass-vellum face window in the center, and the `木` horizontal arm-bar, central golden tassel stem, and flared brush-stroke feet below.
- Refine `NouveauTasteShareCard` bottom-right `footerNote` typography so short poster prompts visually balance `ShioriWordmark`.

## 0.3.0-pre.9

- Prevent narrow boosted pebble overflow in `NouveauTasteMap` using `Flexible` stage chip labels and safe `FittedBox` scaling, and allow clean two-line wrapping for multi-word English labels inside taller stones.
- Tighten `NouveauCompositionRing` ingredient pills so four slices fit on one row on 390–412px phones and arrange as a centered symmetrical 2×2 grid on stacked share posters.

## 0.3.0-pre.8

- Add `NouveauMascotMood` and interactive `NouveauBookmarkMascot` bookmark-sprout spirit evolved from `ShioriBookmark`.
- Add interactive `NouveauCompositionRing` cradling `NouveauBookmarkMascot` with rounded 1/3/6 arcs and botanical petal-pip ingredient pills.
- Redesign `NouveauTasteMap` into a weighted organic river-pebble mosaic (Laguerre–Voronoi Power Diagram packed inside a rounded superellipse cushion with pressed botanical watermarks and zero left colored stripes), falling back cleanly to wrapping organic capsules on narrow screens or large text.
- Upgrade `NouveauTasteShareCard` to feature `NouveauBookmarkMascot`, the organic `NouveauTasteMap` mosaic, and a compact `NouveauCompositionRing`.

## 0.3.0-pre.7

- Add 1/3/6 semantic composition getters (`compositionAnchor`, `compositionMomentum`, `compositionSupport`, `compositionSpark`) on `NouveauPalette` and align `NouveauVitalityTone` with the active botanical palette plus warm brass spark.
- Add crisp `2.5px` segment gaps in `NouveauCompositionMeter` and an optional `gap` parameter on `NouveauStatusLegend`.
- Add `NouveauTasteOverrideState`, `NouveauTasteTileData`, `NouveauTasteMap`, and `NouveauTasteTagChip` for compact proportional taste maps and interactive tag tuning.
- Add `NouveauScoreBucket` and `NouveauScoreHistogram` for interactive 10-column score distribution charts supporting tap, hover, and keyboard focus.

## 0.3.0-pre.6

- Make `kicker`, `subtitle`, `compositionTitle`, `privacyBadge`, and `footerNote` optional on `NouveauTasteShareCard`, lead with facet bars above the proportion strip, and render a clean signature-only footer when secondary labels are omitted.
- Make `kicker` and `privacyLabel` optional on `NouveauTastePersonaCard`.
- Give `NouveauVitalityRow` slightly more vertical breathing room.

## 0.3.0-pre.5

- Add `NouveauTasteStrip`, `NouveauTastePersonaCard`, `NouveauTasteSeedOption`, `NouveauTasteGuideBanner`, `NouveauTasteFacetSummary`, and `NouveauTasteShareCard` for poetic on-device taste personas, cold-start starter seeding, guardrail recovery banners, and PNG-exportable botanical bookplate share posters.
- Add optional decorative `recommendationBadge` and `recommendationTone` overlays to `NouveauPosterCard` without adding focus stops.

## 0.3.0-pre.4

- Move `NouveauCinemaLayout.noticeInsets` to the bottom-left above the timeline and play/pause button, expose `noticeAlignment`, and add `captionBottomFor` so captions lift cleanly above active skip prompts.
- Add `NouveauVitalityTone`, `NouveauCompositionSlice`, `NouveauCompositionMeter`, and `NouveauVitalityRow` for compositional score breakdowns and interactive taste portrait labs.

## 0.3.0-pre.3

- Center empty states below variable-height headers with `NouveauCrestEmptyState.sliver` or wrap a custom notice in `NouveauSliverRemainingSpace`. Both keep the outer scroll view in charge of pull-to-refresh and large content.
- Reserve the actual bottom obstruction with `NouveauAdaptiveShell.bottomInsetOf(context)`. Empty states now accept a `footer` and wrap long actions using `NouveauVineButton(maxLines: null)`.
- Key `NouveauPosterSpotlight` panels by slide identity so replacing a slide mid-press cannot trigger the new slide's actions, and omit empty heading semantics in `NouveauDetailHeroHeader` when no title is shown.

## 0.3.0-pre.2

- Align poster placeholders with loaded carousels and make poster menus accessible to keyboard and screen reader users. Preserve focus when an action changes.
- Disable pending selections consistently in wide and wrapped controls. Protect pasteable text entry with `NouveauTextField.sensitive` and keep normal Android paste behavior.
- Add `NouveauTypography` roles and `NouveauSelectionArea` for multi-paragraph selections, with keyboard and large-text examples.

- Use the public barrel for shared pages, metrics, buttons, accessible form fields, validations, badges, menus and dialogs. Supply custom metrics to `buildNouveauTheme` and preserve platform transitions or replace them with `pageTransitions`.
- Keep header actions reachable as titles, locale, zoom and rail width change. Add controlled reorderable rows, scoped refresh and keyboard actions, and a searchable license page.
- Reuse branded launches, artwork previews, export cards, the gallery and same-theme toasts. Actionable notices retain keyboard focus and provide result feedback in a single overlay.
- Build media controls without a backend dependency. Use controlled time, seek, playback and fullscreen buttons, episodes, source choices, shortcut and caption editors, and download rows.
- Use the interactive example to search controls and inspect Dart usage. Try disabled and busy states, undo, theme and density changes, sharing and an offline playback clock.
- Link the component development guide from the repository instructions and run library and example checks on pull requests.

- Use `NouveauNetworkImageScope` to customize loading by host across artwork, thumbnails, fallbacks and Hero transitions.
- Show the direction, number of seconds and target time in `NouveauCinemaSeekHud`. Swiping up previews cancellation.
- Add an image search action and a fixed action area for episode selection. Keep menu text readable when the app and system use different themes.
- Hide the detail page ornament once the cover loads. Remove the extra WebView fullscreen button.

- Show a compact icon and status during playback loading. The optional `detail` line truncates long source names without shrinking the action. Only the spinner repaints as it rotates.

- Set `NouveauDetailHeroHeader.backdropAlignment` to choose a focal point for portrait artwork while preserving the existing poster and landscape crops.

- Default to Coral Rose in the example and in widgets hosted without a Nouveau theme. The four palette indices remain stable.

- Match loading layouts to the spotlight, posters, timeline, detail header and episode grid. Visible skeletons share a paint-only sweep and respect reduced motion.
- Show a streaming placeholder while images decode, then reveal the first frame. Cache hits appear immediately and failed artwork keeps its own fallback.
- Add responsive caption typography, an export painter and a subtitle style action. Keep the cinema toolbar usable on narrow screens and with large text.

- Package both WenKai Lite weights as Shiori Text with all outlines and layout tables intact. The existing Flutter family key stays available.
- Add `NouveauNetworkImage.decodeToDisplaySize` for fixed-size thumbnails. Poster, ranking, timeline and season cards decode close to their physical size while preserving aspect ratio and animation. Previews and Hero transitions keep their original resolution.
- Register each WenKai font once to avoid loading the same file three times at startup. Both Regular and Medium are still bundled.
- Add theme-aware `accentFill`, `accentInk`, `accentStroke` and `accentHighlight` colors. Navigation, buttons, episode selection, filters and Material controls use the same palette in light and dark modes.
- Redraw the Shiori bookmark and theme swatches. Keep controls legible on posters and on the player.
- Fix wrapping on narrow panels and long playback route labels. Cover large text, reduced motion, keyboard navigation and contrast across all eight theme combinations.

## 0.3.0-pre.1

- Add the `ShioriWordmark` ribbon and `NouveauSprig` ornament. Set `NouveauAdaptiveShell.railHeader` to opt into a two-stage desktop rail, with an optional `railDecoration`.
- Refresh the palettes, press and focus feedback, frosted navigation, segmented controls, search filters, empty states and settings rows.
- Share spacing and type-aware grid metrics through `NouveauPosterLayout`. Improve motion and alignment for loading artwork, titles and resume progress.
- Adapt spotlight and detail artwork to portrait and landscape layouts. Add keyboard paging and `NouveauDragScroll` for mouse-friendly horizontal lists.
- Show dates and accessible labels on the day strip. Improve episode badges and the contrast of timeline states.

## 0.2.0

- Synced `shiori` v0.0.2 visual and responsive improvements:
  - Added `NouveauStreamingShimmer` loading state, `NouveauEmptyImageFrame` empty/error frame, and optional `loadingPlaceholder` on `NouveauNetworkImage` (keeping `NouveauBotanicalPlaceholder` for backwards compatibility).
  - Adjusted `PrismGlassDock` horizontal slot width to `62.0` when displaying 5 or more tabs so 360px screens fit without overflow.
  - Fixed `NouveauSearchBar` clear button so `onChanged('')` is not invoked when `onClear` is provided.
  - Updated `NouveauDetailHeroHeader` with whisper-light corner `IconButton` controls and an optional `actionTrailing` slot next to the primary action button.
  - Upgraded `NouveauEpisodePillGrid` to a responsive 4/6/12-column `GridView` with `maxColumns`, `enableSearch`, `NouveauEpisodeItem.data`, and automatic range sync to `currentEpisodeNumber`.
  - Added `secondaryAction` / `horizontalPadding` to `NouveauCrestEmptyState` and `useSafeArea` to `showNouveauGlassBottomSheet`.
  - Added `portraitConsole` to `NouveauTheaterWorkbench`, icon/highlight/goldAccent variants to `NouveauTheaterRoutePill`, bold label weight to `NouveauTheaterPrimaryPill`, plus `NouveauTheaterDesktopBar` and `NouveauWebFullscreenExitButton`.

## 0.1.0

- Extracted the complete UI component library from `SXP-Simon/shiori` (`main` @ `eb033f9`) with zero visual or aesthetic changes.
- Bundled the 4 original fonts (`PlayfairDisplay-Variable.ttf`, `PlayfairDisplay-Italic-Variable.ttf`, `LXGWWenKaiLite-Regular.ttf`, `LXGWWenKaiLite-Medium.ttf`).
- Included all 4 `BotanicalPalette` themes (`celadon`, `iris`, `coralRose`, `azure`) with light surfaces and obsidian neutral dark mode (`#08080A`).
- Decoupled all inline screen components (hero carousel, ranking cards, vine timeline, detail arch header, season strip, expandable text, episode pill grid, search & filter panel, glass bottom sheets, empty states & skeletons, and responsive theater workbench chrome) into pure UI widgets with zero network/media/storage plugin dependencies.
- Added an offline-ready interactive showcase app in `example/` and comprehensive unit/widget tests.
