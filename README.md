# Shiori UI (栞)

> *A pressed botanical bookmark between the pages of Flutter — an expressive Art Nouveau UI component library inspired by Alphonse Mucha, Tiffany stained glass, and illuminated manuscripts.*

**English** · [简体中文](README.zh-CN.md) · [Design Philosophy & Engineering Handbook](doc/DESIGN_PHILOSOPHY.md) · [Changelog](CHANGELOG.md) · [License (MIT)](LICENSE)

---

**Shiori** (*栞*, Japanese for *bookmark*) replaces sterile flat rectangles with undulating sinusoidal vines, gilded double-ruled hairline frames, dual-layered East–West serif typography, iridescent leaded glass shaders, and calm botanical motion. Every widget is built purely on `package:flutter/widgets.dart` with **zero** Material or Cupertino dependencies.

### Aesthetic Synthesis & Attribution

Shiori UI synthesizes three design inspirations into a unified Flutter design system:

- **StyleKit Art Nouveau** — Alphonse Mucha poster geometry, ivory/forest/gold/wisteria harmonies, `120px / 8px` sinusoidal vine dividers, rounded `32px` cards, and `48px` gilded frames.
- **[`SXP-Simon/Panache`](https://github.com/SXP-Simon/Panache)** — Twin-leaf icon medallions, delicate botanical editorial pacing, and warm paper-and-ink craftsmanship.
- **Architectural Inspiration from [`chen08209/prism_ui`](https://github.com/chen08209/prism_ui)** — Layered design-system discipline: semantic surface-level propagation, contrast-checked seed palette generation, modular pure-`widgets.dart` barrels, and shader-backed decorative surfaces.

> **Clean-Room Notice:** `shiori_ui` is a 100% original, clean-room **MIT-licensed** implementation authored from scratch on `package:flutter/widgets.dart`. No source code or proprietary assets were copied from `prism_ui` or external UI kits.

---

## Highlights

- **Dual-Layered East–West Open-Source Typography** — Bundled Latin display and editorial serifs harmoniously paired with classical CJK serifs:
  - `Playfair Display` × **霞鹜新致宋 (`LXGW Neo ZhiSong`)** for monumental headings, titles, tracked labels, and rubrics.
  - `Cormorant Garamond` × **朱雀仿宋 (`Zhuque Fangsong`)** for lyrical subheadings, long-form editorial prose (`bodyLg`), and italic captions.
- **5 Palette Modes & Dual Atmospheres** — Four curated Art Nouveau presets (`muchaGarden`, `twilightWisteria`, `tiffanyPeacock`, `autumnSarah`) plus procedural `ShioriColorScheme.fromSeed`, each crafted for both **Daylight Vellum** (light) and **Moonlight Conservatory** (dark) modes with a built-in **WCAG 2.1 `≥ 4.5:1`** binary-search contrast solver (`shioriEnsureContrast`).
- **2 Custom GLSL Fragment Shaders with Procedural Fallbacks** — [`shaders/tiffany_glass.frag`](shaders/tiffany_glass.frag) (Voronoi Favrile iridescent leaded glass with hover caustics and antique seed bubbles) and [`shaders/gilded_parchment.frag`](shaders/gilded_parchment.frag) (cotton-rag laid paper fibers, dual diagonal floral blooms, vine watermark, and edge warmth vignette), each backed by a pure `CustomPainter` fallback when shaders are disabled or unavailable.
- **44 Handcrafted Two-Tone Botanical & Atelier Glyphs** — [`ShioriGlyphs`](lib/src/glyphs/glyphs.dart) defines 44 constant vector icons on a `24×24` coordinate grid with semantic `stem`, `petal`, and `stamen` layer roles, RTL mirroring, and staggered path-metric growth animation (`ShioriAnimatedGlyph`).
- **35+ Pure `widgets.dart` Components Across 10 Modules** — Over 50 exported widgets, borders, primitives, and imperative helpers covering theme foundations, glyphs, organic shapes, ornaments, buttons, inputs, cards, data visualization, navigation shells, and overlays — with built-in English & Simplified Chinese copy (`ShioriLocalizations`) and reduced-motion support (`ShioriMotion`).

---

## Installation

`shiori_ui` requires **Dart `^3.10.0`** and **Flutter `>=3.40.0`**.

```yaml
dependencies:
  shiori_ui:
    git:
      url: https://github.com/SXP-Simon/shiori-ui.git
```

Or, when referencing a local checkout:

```yaml
dependencies:
  shiori_ui:
    path: ../shiori-ui
```

Then run `flutter pub get` and import the single entry-point barrel:

```dart
import 'package:shiori_ui/shiori_ui.dart';
```

All bundled fonts and GLSL shaders declared in [`pubspec.yaml`](pubspec.yaml) load automatically through `packages/shiori_ui/...` asset keys. No `MaterialApp` or `CupertinoApp` is required.

---

## Quick Start

```dart
import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() => runApp(const ShioriAtelierApp());

class ShioriAtelierApp extends StatelessWidget {
  const ShioriAtelierApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ShioriApp(
      title: 'Shiori Atelier',
      theme: ShioriThemeData.muchaLight(),
      darkTheme: ShioriThemeData.muchaDark(),
      themeMode: ShioriThemeMode.system,
      home: const ConservatoryHomePage(),
    );
  }
}

class ConservatoryHomePage extends StatelessWidget {
  const ConservatoryHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ShioriScaffold(
      appBar: const ShioriAppBar(
        titleText: 'Shiori UI',
        subtitle: 'Botanical Atelier · 栞',
        ornateCartouche: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Padding(
            padding: const EdgeInsets.all(ShioriSpacing.lg),
            child: ShioriCard(
              hoverable: true,
              header: const ShioriRubricLabel(label: 'Chapter I · Folio'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const ShioriDropCap(
                    initial: 'S',
                    text: 'hiori weaves Alphonse Mucha curves, Tiffany '
                        'Favrile glass, and classical East–West serifs '
                        'into a calm, pure widgets.dart component library.',
                  ),
                  const SizedBox(height: ShioriSpacing.lg),
                  const ShioriWaveDivider(blossom: true),
                  const SizedBox(height: ShioriSpacing.lg),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ShioriButton(
                      label: 'Enter the Conservatory',
                      leadingGlyph: ShioriGlyphs.shioriBookmark,
                      showTrailingTendril: true,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

> **Tip:** Access theme tokens cleanly anywhere beneath `ShioriApp` via `ShioriBuildContext`: `context.shioriColors`, `context.shioriText`, `context.shioriTheme`, `context.shioriL10n`, and `context.shioriSurfaceLevel`.

---

## Palettes & Surface Hierarchy

### Curated Palettes & Procedural Seed Generator

Every factory accepts `brightness: Brightness.light` (**Daylight Vellum**) or `brightness: Brightness.dark` (**Moonlight Conservatory**).

| Factory | Mood & Inspiration | Daylight (`light`) Key Pigments | Moonlight (`dark`) Key Pigments | Ink / Ground Contrast (Light · Dark) |
| :--- | :--- | :--- | :--- | :---: |
| `ShioriColorScheme.muchaGarden` | Classic Mucha poster: sunlit vellum, forest ink, antique gold, wisteria | `#F5F0E1` ground · `#2D5016` primary · `#C9A227` gold · `#8B6DB5` wisteria | `#111612` ground · `#BDCAAB` primary · `#D8B44A` brass · `#C8BAFF` iris | `8.12:1` · `16.07:1` |
| `ShioriColorScheme.twilightWisteria` | Dusk pergola in violet mist, antique brass, and night sage | `#F4F1F8` ground · `#563B7E` primary · `#C9A227` gold · `#8B6DB5` wisteria | `#14131D` ground · `#C8BAFF` primary · `#D8B44A` brass · `#BDCAAB` leaf | `13.58:1` · `16.26:1` |
| `ShioriColorScheme.tiffanyPeacock` | Favrile stained glass: peacock teal, amber gold, opal vellum, dragonfly violet | `#F4F1E4` ground · `#195B5F` primary · `#D4A024` gold · `#7A62A8` violet | `#0D1819` ground · `#7FD0CE` primary · `#E0B23A` gold · `#BCA8E8` violet | `10.61:1` · `15.97:1` |
| `ShioriColorScheme.autumnSarah` | Theatrical Sarah Bernhardt velvet: burgundy, burnished copper, champagne | `#F7EFE2` ground · `#6E2635` primary · `#C8922A` copper · `#2E2218` sepia ink | `#1A1113` ground · `#E6A1AD` primary · `#E0A948` copper · `#D2A4CE` plum | `13.55:1` · `16.23:1` |
| `ShioriColorScheme.fromSeed` | Procedural WCAG-checked palette from any `seedColor` & optional `floralAccent` | Supports 4 `ShioriPaletteStyle` modes: `botanical`, `illuminated`, `tintedVellum`, `monochromeInk` | Same 4 styles with lifted accents & nocturnal grounds | Enforced `≥ 4.5:1` for ink/muted/primary |

```dart
final scheme = ShioriColorScheme.fromSeed(
  seedColor: const Color(0xFF285943),
  floralAccent: const Color(0xFF9B6FA8),
  brightness: Brightness.light,
  style: ShioriPaletteStyle.illuminated,
);
```

### Nested Surface Hierarchy (`ShioriSurfaceLevel`)

Containers inherit and advance elevation automatically through `ShioriSurfaceScope` so nested cards, alcoves, and frosted panels maintain subtle tonal separation without harsh drop shadows:

| Level | Color Token | Daylight (`muchaGarden`) | Moonlight (`muchaGarden`) | Intended Role |
| :--- | :--- | :---: | :---: | :--- |
| `ground` | `colors.background` | `#F5F0E1` | `#111612` | Full-bleed parchment / nocturnal canvas (`ShioriScaffold`) |
| `vellum` | `colors.surface` | `#FAF7EF` | `#182019` | Primary cards, grouped lists, modal bodies |
| `pavilion` | `colors.surfaceElevated` | `#FFFDF8` | `#202A21` | Highlighted raised panels, popovers, active segments |
| `alcove` | `colors.surfaceAlcove` | `#EDE6D3` | `#0C100D` | Recessed input wells, segmented tracks, inset frames |
| `stained` | `colors.surfaceTranslucent` | `#FAF7EF` @ `78%` | `#182019` @ `80%` | Frosted app bars, floating capsule docks, glass overlays |

---

## Dual-Layered Typography

[`ShioriTypography`](lib/src/theme/typography.dart) intentionally omits `package:` on individual `TextStyle` objects and prefixes bundled families explicitly with `'packages/shiori_ui/'` so system fallbacks remain bare and intact.

| Role (`ShioriTextRole`) | Primary Latin Family | CJK Serif Fallback Chain | Size / Weight / Height | Tracking |
| :--- | :--- | :--- | :---: | :---: |
| `display` | `Playfair Display` | `LXGW Neo ZhiSong` → `Zhuque Fangsong` | `60` / `700` / `1.10` | `0.6` |
| `headingLg` | `Playfair Display` | `LXGW Neo ZhiSong` → `Zhuque Fangsong` | `48` / `700` / `1.15` | — |
| `heading` | `Playfair Display` | `LXGW Neo ZhiSong` → `Zhuque Fangsong` | `36` / `700` / `1.25` | — |
| `headingSm` | `Playfair Display` | `LXGW Neo ZhiSong` → `Zhuque Fangsong` | `28` / `700` / `1.28` | — |
| `subheading` | `Cormorant Garamond` | `Zhuque Fangsong` → `LXGW Neo ZhiSong` | `24` / `500` / `1.35` | — |
| `title` | `Playfair Display` | `LXGW Neo ZhiSong` → `Zhuque Fangsong` | `20` / `700` / `1.30` | — |
| `bodyLg` | `Cormorant Garamond` | `Zhuque Fangsong` → `LXGW Neo ZhiSong` | `18` / `400` / `1.75` | — |
| `body` | `Playfair Display` | `Zhuque Fangsong` → `LXGW Neo ZhiSong` | `16` / `400` / `1.80` | — |
| `bodySm` | `Playfair Display` | `Zhuque Fangsong` → `LXGW Neo ZhiSong` | `14` / `400` / `1.65` | — |
| `label` | `Playfair Display` | `LXGW Neo ZhiSong` → `Zhuque Fangsong` | `14` / `600` / `1.45` | `1.6` |
| `rubric` | `Playfair Display` | `LXGW Neo ZhiSong` → `Zhuque Fangsong` | `12` / `700` / `1.40` | `2.2` |
| `captionItalic` | `Cormorant Garamond` *(italic)* | `Zhuque Fangsong` → `LXGW Neo ZhiSong` | `14` / `400` / `1.55` | — |

---

## Component Catalog (10 Modules)

Every module is re-exported from [`lib/shiori_ui.dart`](lib/shiori_ui.dart).

| Module | Barrel File | Exported Widgets, Primitives & Helpers | Description |
| :--- | :--- | :--- | :--- |
| **Theme & Tokens** | [`theme_barrel.dart`](lib/src/theme/theme_barrel.dart) | `ShioriTheme`, `ShioriAnimatedTheme`, `ShioriThemeData`, `ShioriThemeDataTween`, `ShioriColorScheme`, `ShioriPaletteStyle`, `ShioriGardenTokens`, `ShioriTypography`, `ShioriSpacing`, `ShioriRadius`, `ShioriShadows`, `ShioriMotion`, `BotanicalSpringCurve`, `ShioriSurface`, `ShioriSurfaceLevel`, `ShioriSurfaceScope`, `ShioriOrnamentDensity`, `ShioriLocalizations`, `ShioriLocalizationsScope`, `ShioriBuildContext`, `shioriContrastRatio`, `shioriEnsureContrast`, `shioriOnSolidColor` | Design tokens, 4 curated presets + seed generator, WCAG solver, dual-layered typography, motion physics, nested surface scoping, and EN/ZH copy. |
| **Glyphs** | [`glyphs_barrel.dart`](lib/src/glyphs/glyphs_barrel.dart) | `ShioriGlyphs` (44 glyphs), `ShioriGlyph`, `ShioriGlyphIcon`, `ShioriAnimatedGlyph`, `ShioriGlyphPainter`, `ShioriGlyphLayerRole`, `ShioriGlyphSegment`, `ShioriGlyphCmd` | Two-tone `24×24` botanical and atelier vector iconography with `stem`/`petal`/`stamen` roles and staggered unfurling animations. |
| **Shapes & Shaders** | [`shapes_barrel.dart`](lib/src/shapes/shapes_barrel.dart) | `ShioriArchBorder`, `ShioriArchClipper`, `ShioriMuchaPosterBorder`, `ShioriWhiplashBorder`, `ShioriShaders`, `buildSinusoidalVinePath`, `buildNouveauLeafPath`, `buildBlossomPath`, `buildCornerVinePath`, `buildSecondaryCornerStemPath`, `buildArchClipPath`, `buildCatmullRomPath` | Organic `OutlinedBorder`s, cathedral arch clipper, analytic Hermite-to-Bezier wave & spline builders, and cached GLSL shader loader. |
| **Ornaments** | [`ornaments_barrel.dart`](lib/src/ornaments/ornaments_barrel.dart) | `ShioriWaveDivider`, `ShioriCornerVine`, `ShioriCornerVineFrame`, `ShioriCornerPosition`, `ShioriMuchaFrame`, `ShioriArchFrame`, `ShioriMuchaHalo`, `ShioriTiffanyGlass`, `ShioriParchmentBackdrop`, `ShioriBlossomMark`, `ShioriIconSeal`, `ShioriText`, `ShioriTextRole`, `ShioriRubricLabel`, `ShioriDropCap` | Sinusoidal dividers, four-corner vine overlays, Mucha poster & arch frames, zodiac halos, Favrile stained glass, cotton-rag backdrops, seals, rubrics, and illuminated drop caps. |
| **Buttons** | [`buttons_barrel.dart`](lib/src/buttons/buttons_barrel.dart) | `ShioriButton`, `ShioriButtonVariant` (6 variants), `ShioriButtonSize` (`sm`/`md`/`lg`), `ShioriIconButton`, `ShioriFloatingSealButton`, `ShioriPressable`, `ShioriPressableState`, `ShioriSegmentedControl<T>`, `ShioriSegment<T>`, `ShioriConnectedButtonGroup`, `ShioriGroupAction` | Capsule buttons (`primary`, `gilded`, `wisteria`, `sage`, `outline`, `ghost`), scalloped wax-seal FAB, gliding alcove segmented control, and pure interaction wrapper. |
| **Inputs** | [`inputs_barrel.dart`](lib/src/inputs/inputs_barrel.dart) | `ShioriTextField`, `ShioriSearchField`, `ShioriSwitch`, `ShioriCheckbox`, `ShioriRadio<T>`, `ShioriSlider` | Blooming-border text & search fields, 72° blossom toggle switch, path-metric sprouting leaf checkbox, concentric floral radio, and sinusoidal vine slider with rosette thumb. |
| **Cards** | [`cards_barrel.dart`](lib/src/cards/cards_barrel.dart) | `ShioriCard`, `ShioriExhibitionCard`, `ShioriCollapsibleSection`, `ShioriAccordion`, `ShioriAccordionItem` | `32px` climbing-vine cards, arched-artwork exhibition cards with ribbon badges, and smoothly unfurling collapsible sections / accordions. |
| **Data & Editorial** | [`data_barrel.dart`](lib/src/data/data_barrel.dart) | `ShioriListTile`, `ShioriGroupedList`, `ShioriChip`, `ShioriBadge`, `ShioriBadgeVariant`, `ShioriAvatar`, `ShioriTimeline`, `ShioriTimelineEntry`, `ShioriTimelineStatus`, `ShioriEmptyState`, `ShioriBotanicalChart`, `ShioriChartPoint`, `ShioriProportionBar`, `ShioriProportionSegment` | Medallion list tiles, sinusoidal grouped lists, selectable petal chips, sprout/springBud badges, laurel avatars, continuous-stem timelines, botanical area charts, and proportion bars. |
| **Navigation** | [`navigation_barrel.dart`](lib/src/navigation/navigation_barrel.dart) | `ShioriApp`, `ShioriThemeMode`, `ShioriScaffold`, `ShioriAppBar`, `ShioriNavigationDock`, `ShioriNavItem`, `ShioriSidebar`, `ShioriSidebarItem`, `ShioriTabs`, `ShioriTabItem`, `ShioriTabView`, `ShioriBreadcrumb`, `ShioriBreadcrumbItem`, `ShioriScrollBehavior`, `ShioriVineScrollbar` | Pure `WidgetsApp` root, responsive scaffold (`840px` sidebar breakpoint), frosted wave-edged app bar, floating capsule dock, gilded sidebar, whiplash tabs, breadcrumbs, and vine scrollbar. |
| **Overlays & Feedback** | [`overlays_barrel.dart`](lib/src/overlays/overlays_barrel.dart) | `ShioriDialog`, `showShioriDialog`, `ShioriSheet`, `showShioriSheet`, `showShioriSideSheet`, `ShioriSideSheetSide`, `ShioriPopover<T>`, `showShioriPopover`, `ShioriContextMenu<T>`, `ShioriMenuItem<T>`, `ShioriToast`, `ShioriToastScope`, `ShioriBanner`, `ShioriFeedbackVariant`, `ShioriTooltip`, `ShioriVineProgress`, `ShioriRosetteSpinner`, `ShioriSkeleton` | Botanical-crest modals, swipeable bottom & side sheets, `OverlayPortal` popovers/context menus/tooltips, toasts, banners, undulating vine progress bars, rosette spinners, and shimmer skeletons. |

### The 44 `ShioriGlyphs`

| Category | Count | Glyph Identifiers |
| :--- | :---: | :--- |
| `atelier` | 10 | `peacockFeather`, `quill`, `inkwell`, `shioriBookmark`, `manuscriptScroll`, `waxSeal`, `palette`, `monocleSearch`, `conservatoryHome`, `calendarSundial` |
| `botanical` *(default)* | 9 | `lily`, `wisteria`, `ivyLeaf`, `blossomRosette`, `sprout`, `acorn`, `lotus`, `bellflower`, `heartLeaf` |
| `navigation` | 9 | `tendrilArrowRight`, `tendrilArrowLeft`, `tendrilArrowUp`, `tendrilArrowDown`, `chevronLeft`, `chevronRight`, `chevronDown`, `chevronUp`, `compassRose` |
| `action` | 7 | `crossedStemsClose`, `plusBud`, `minusStem`, `rosetteSettings`, `filterFunnel`, `copyLeaves`, `shareTendril` |
| `status` | 5 | `sproutCheck`, `eyeIris`, `locketLock`, `infoMedallion`, `warningThorn` |
| `celestial` | 4 | `sunburst`, `crescentMoon`, `starlight`, `sparkleDew` |

---

## Running the Showcase App & Test Suite

Run static analysis and widget tests from the repository root:

```bash
flutter pub get
flutter analyze
flutter test
```

To regenerate golden gallery boards when visually updating components:

```bash
flutter test --update-goldens
```

To explore the interactive **`L'Atelier Shiori`** showcase application (`example/`):

```bash
cd example
flutter pub get
flutter run
```

> **Note:** `ShioriTiffanyGlass` defaults to `animate: false`, and `ShioriRosetteSpinner` / `ShioriSkeleton` automatically stop tickers when reduced motion is enabled so widget tests and `pumpAndSettle()` settle cleanly.

---

## Font & License Attribution

- **Library Source Code & Shaders:** [MIT License](LICENSE) — Copyright © 2026 SXP-Simon.
- **Bundled Typography Assets:**

| Font Family | Role in Shiori UI | Files | License |
| :--- | :--- | :--- | :--- |
| **Playfair Display** | Display headings, titles, labels, rubrics & default Latin body | `PlayfairDisplay-Regular.ttf`, `PlayfairDisplay-Italic.ttf` | [SIL Open Font License 1.1](assets/fonts/PlayfairDisplay-OFL.txt) *(RFN: "Playfair Display")* |
| **Cormorant Garamond** | Subheadings, `bodyLg` editorial prose & italic captions | `CormorantGaramond-Regular.ttf`, `CormorantGaramond-Italic.ttf` | [SIL Open Font License 1.1](assets/fonts/CormorantGaramond-OFL.txt) |
| **Zhuque Fangsong (朱雀仿宋)** | CJK lyrical Fangsong editorial & prose fallback | `ZhuqueFangsong-Regular.ttf` | [SIL Open Font License 1.1](assets/fonts/ZhuqueFangsong-OFL.txt) |
| **LXGW Neo ZhiSong (霞鹜新致宋)** | CJK high-contrast Songti/Mincho display & heading fallback | `LXGWNeoZhiSong.ttf` | [IPA Font License Agreement v1.0](assets/fonts/LXGWNeoZhiSong-LICENSE.md) |

---

*May your interfaces bloom with ink, glass, and unhurried grace.*
