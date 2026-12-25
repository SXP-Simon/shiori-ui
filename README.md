# Shiori UI (栞)

> *A pressed botanical bookmark between the pages of Flutter — a modern Neo-Nouveau UI component library blending Alphonse Mucha curves, iridescent crystal prism glass, and luminous East–West editorial typography.*

**English** · [简体中文](README.zh-CN.md) · [Design Philosophy & Engineering Handbook](doc/DESIGN_PHILOSOPHY.md) · [Changelog](CHANGELOG.md) · [License (MIT)](LICENSE)

---

**Shiori** (*栞*, Japanese for *bookmark*) softens sterile flat rectangles with undulating sinusoidal vines, de-brassed single/double hairline frames (density-aware via `ShioriOrnamentDensity`), dual-layered East–West serif typography, iridescent crystal prism shaders, airy aurora silk canvases, and calm botanical motion. Every widget is built purely on `package:flutter/widgets.dart` with **zero** Material or Cupertino dependencies.

### Aesthetic Synthesis & Attribution

Shiori UI synthesizes three design inspirations into a unified modern Flutter design system:

- **Modern Neo-Nouveau (Art Nouveau × 2026 Clarity)** — Alphonse Mucha arch geometry and `120px / 8px` sinusoidal vine dividers paired with crisp snow-alabaster daylight surfaces, sleek midnight-slate dark modes, vibrant botanical/crystal accents, `32px` rounded cards, and `48px` poster frames with restrained hairline borders.
- **[`SXP-Simon/Panache`](https://github.com/SXP-Simon/Panache)** — Twin-leaf icon medallions, delicate botanical editorial pacing, and airy bookish craftsmanship.
- **Architectural Inspiration from [`chen08209/prism_ui`](https://github.com/chen08209/prism_ui)** — Layered design-system discipline: semantic surface-level propagation, contrast-checked seed palette generation, modular pure-`widgets.dart` barrels, and shader-backed decorative surfaces.

> **Clean-Room Notice:** `shiori_ui` is a 100% original, clean-room **MIT-licensed** implementation authored from scratch on `package:flutter/widgets.dart`. No source code or proprietary assets were copied from `prism_ui` or external UI kits.

---

## Highlights

- **Dual-Layered East–West Open-Source Typography** — Bundled Latin display and editorial serifs harmoniously paired with classical CJK serifs:
  - `Playfair Display` × **霞鹜新致宋 (`LXGW Neo ZhiSong`)** for monumental headings, titles, tracked labels, and rubrics.
  - `Cormorant Garamond` × **朱雀仿宋 (`Zhuque Fangsong`)** for lyrical subheadings, long-form editorial prose (`bodyLg`), and italic captions.
- **5 Palette Modes & Dual Atmospheres** — Four curated presets with modern expressive aliases — `muchaGarden` / `verdantSpring` (清露新芽), `twilightWisteria` / `irisSakura` (星夜鸢尾), `tiffanyPeacock` / `lagoonCrystal` (琉璃晴海), and `autumnSarah` / `camelliaRose` (朝露山茶) — plus procedural `ShioriColorScheme.fromSeed`. Each is crafted for both **Snow Alabaster** (light) and **Midnight Slate** (dark) modes with a built-in **WCAG 2.1 `≥ 4.5:1`** binary-search contrast solver (`shioriEnsureContrast`).
- **2 Custom GLSL Fragment Shaders with Procedural Fallbacks** — [`shaders/tiffany_glass.frag`](shaders/tiffany_glass.frag) (**Iridescent Crystal & Prism Glass**: fluid-warped Voronoi facets, pearl/sky/rose/mint thin-film iridescence, crystal micro-sparkle glints, hover caustics, and ultra-fine champagne-pearl hairline seams) and [`shaders/gilded_parchment.frag`](shaders/gilded_parchment.frag) (**Airy Aurora Silk Canvas & Midnight Bioluminescent Shader**: diffused dual aurora light orbs, silk shimmer micro-grain, and ultra-gentle edge depth), each backed by a pure `CustomPainter` fallback when shaders are disabled or unavailable.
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

Every factory accepts `brightness: Brightness.light` (**Snow Alabaster**) or `brightness: Brightness.dark` (**Midnight Slate**). Modern expressive aliases (`verdantSpring`, `irisSakura`, `lagoonCrystal`, `camelliaRose`) delegate directly to the four preset factories.

| Factory · Modern Alias | Mood & Inspiration | Light (`Snow Alabaster`) Key Pigments | Dark (`Midnight Slate`) Key Pigments | `ink / bg` Contrast (Light · Dark) |
| :--- | :--- | :--- | :--- | :---: |
| `muchaGarden` · **`verdantSpring`** | 清露新芽 · Crisp snow alabaster, emerald, honey gold, iris violet | `#F6FAF8` bg · `#10855D` primary · `#E09119` gold · `#7C5CFA` wisteria | `#0A0E13` bg · `#34D399` primary · `#FBBF24` gold · `#A78BFA` wisteria | `16.62:1` · `17.88:1` |
| `twilightWisteria` · **`irisSakura`** | 星夜鸢尾 · Luminous iris violet, sakura pink, starlight slate | `#F7F7FC` bg · `#6344F5` primary · `#E5921A` gold · `#D9388A` wisteria | `#0B0C14` bg · `#9E86FF` primary · `#FCD34D` gold · `#F472B6` wisteria | `17.35:1` · `17.69:1` |
| `tiffanyPeacock` · **`lagoonCrystal`** | 琉璃晴海 · Clear lagoon cyan, sky glow, periwinkle, ice-mist glass | `#F4F9FC` bg · `#037B96` primary · `#E09119` gold · `#5B5BD6` wisteria | `#090F16` bg · `#38BDF8` primary · `#FBBF24` gold · `#818CF8` wisteria | `16.20:1` · `17.76:1` |
| `autumnSarah` · **`camelliaRose`** | 朝露山茶 · Dew-fresh camellia rose, orchid violet, petal snow | `#FCF7F9` bg · `#D92B5A` primary · `#E58E1A` gold · `#8B5CF6` wisteria | `#0E0B12` bg · `#FB7185` primary · `#FBBF6B` gold · `#C084FC` wisteria | `17.21:1` · `17.96:1` |
| `ShioriColorScheme.fromSeed` | Procedural WCAG-checked palette from any `seedColor` & optional `floralAccent` | 4 `ShioriPaletteStyle` modes: `botanical`, `illuminated`, `tintedVellum`, `monochromeInk` | Same 4 styles with lifted accents & midnight-slate grounds | Enforced `≥ 4.5:1` for `ink`/`inkMuted`/`primary`/`on*` |

> **Verified Accent & Secondary Contrast (WCAG 2.1):** Across all four presets, `ink / surface` ranges from `17.18:1` to `18.53:1` (Light) and `16.34:1` to `16.82:1` (Dark); `inkMuted / bg` ranges from `6.27:1` to `7.68:1` (Light) and `7.19:1` to `8.09:1` (Dark); `primary / surface` passes AA (`4.63:1`–`5.71:1` Light, `6.31:1`–`9.28:1` Dark); and `onPrimary`, `onGold`, `onWisteria` all exceed `4.63:1`.

```dart
final scheme = ShioriColorScheme.fromSeed(
  seedColor: const Color(0xFF10855D),
  floralAccent: const Color(0xFF7C5CFA),
  brightness: Brightness.light,
  style: ShioriPaletteStyle.illuminated,
);
```

### Nested Surface Hierarchy (`ShioriSurfaceLevel`)

Containers inherit and advance elevation automatically through `ShioriSurfaceScope` so nested cards, alcoves, and frosted panels maintain crisp tonal separation with ultra-soft ambient diffusion:

| Level | Color Token | Light (`verdantSpring`) | Dark (`verdantSpring`) | Intended Role |
| :--- | :--- | :---: | :---: | :--- |
| `ground` | `colors.background` | `#F6FAF8` | `#0A0E13` | Full-bleed aurora silk / midnight slate canvas (`ShioriScaffold`) |
| `vellum` | `colors.surface` | `#FFFFFF` | `#121820` | Primary cards, grouped lists, modal bodies |
| `pavilion` | `colors.surfaceElevated` | `#FFFFFF` | `#19222D` | Highlighted raised panels, popovers, active segments |
| `alcove` | `colors.surfaceAlcove` | `#ECF3EF` | `#070A0E` | Recessed input wells, segmented tracks, inset frames |
| `stained` | `colors.surfaceTranslucent` | `#FFFFFF` @ `80%` | `#121820` @ `78%` | Frosted app bars, floating capsule docks, glass overlays |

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
| **Theme & Tokens** | [`theme_barrel.dart`](lib/src/theme/theme_barrel.dart) | `ShioriTheme`, `ShioriAnimatedTheme`, `ShioriThemeData`, `ShioriThemeDataTween`, `ShioriColorScheme`, `ShioriPaletteStyle`, `ShioriGardenTokens`, `ShioriTypography`, `ShioriSpacing`, `ShioriRadius`, `ShioriShadows`, `ShioriMotion`, `BotanicalSpringCurve`, `ShioriSurface`, `ShioriSurfaceLevel`, `ShioriSurfaceScope`, `ShioriOrnamentDensity`, `ShioriLocalizations`, `ShioriLocalizationsScope`, `ShioriBuildContext`, `shioriContrastRatio`, `shioriEnsureContrast`, `shioriOnSolidColor` | Design tokens, 4 curated presets + modern aliases + seed generator, WCAG solver, dual-layered typography, motion physics, nested surface scoping, and EN/ZH copy. |
| **Glyphs** | [`glyphs_barrel.dart`](lib/src/glyphs/glyphs_barrel.dart) | `ShioriGlyphs` (44 glyphs), `ShioriGlyph`, `ShioriGlyphIcon`, `ShioriAnimatedGlyph`, `ShioriGlyphPainter`, `ShioriGlyphLayerRole`, `ShioriGlyphSegment`, `ShioriGlyphCmd` | Two-tone `24×24` botanical and atelier vector iconography with `stem`/`petal`/`stamen` roles and staggered unfurling animations. |
| **Shapes & Shaders** | [`shapes_barrel.dart`](lib/src/shapes/shapes_barrel.dart) | `ShioriArchBorder`, `ShioriArchClipper`, `ShioriMuchaPosterBorder`, `ShioriWhiplashBorder`, `ShioriShaders`, `buildSinusoidalVinePath`, `buildNouveauLeafPath`, `buildBlossomPath`, `buildCornerVinePath`, `buildSecondaryCornerStemPath`, `buildArchClipPath`, `buildCatmullRomPath` | Organic `OutlinedBorder`s, cathedral arch clipper, analytic Hermite-to-Bezier wave & spline builders, and cached GLSL shader loader. |
| **Ornaments** | [`ornaments_barrel.dart`](lib/src/ornaments/ornaments_barrel.dart) | `ShioriWaveDivider`, `ShioriCornerVine`, `ShioriCornerVineFrame`, `ShioriCornerPosition`, `ShioriMuchaFrame`, `ShioriArchFrame`, `ShioriMuchaHalo`, `ShioriTiffanyGlass`, `ShioriParchmentBackdrop`, `ShioriBlossomMark`, `ShioriIconSeal`, `ShioriText`, `ShioriTextRole`, `ShioriRubricLabel`, `ShioriDropCap` | Sinusoidal dividers, four-corner vine overlays, Mucha poster & arch frames, zodiac halos, iridescent crystal prism glass, airy aurora silk backdrops, seals, rubrics, and illuminated drop caps. |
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
