# Shiori UI (栞)

> *A pressed botanical bookmark between the pages of Flutter — a quiet Neo-Nouveau UI component library blending Alphonse Mucha curves, subtle etched dichroic glass, and disciplined East–West editorial typography.*

**English** · [简体中文](README.zh-CN.md) · [Design Philosophy & Engineering Handbook](doc/DESIGN_PHILOSOPHY.md) · [Changelog](CHANGELOG.md) · [License (MIT)](LICENSE)

---

**Shiori** (*栞*, Japanese for *bookmark*) softens flat utilitarian UI with whisper-thin sinusoidal hairlines, gallery passe-partout frames, sculpted porcelain controls, dual-layered East–West serif typography, subtle etched architectural glass shaders, and calm botanical motion — governed by **85 / 12 / 3** tonal discipline and defaulting to `ShioriOrnamentDensity.subtle`. Every widget is built purely on `package:flutter/widgets.dart` with **zero** Material or Cupertino dependencies.

### Aesthetic Synthesis & Attribution

Shiori UI synthesizes three design inspirations into a unified modern Flutter design system:

- **Quiet Neo-Nouveau (Art Nouveau × 2026 Restraint)** — Alphonse Mucha arch proportions and subtle `120px / 2.2px` sinusoidal hairline dividers paired with serene porcelain daylight grounds, cohesive obsidian dark modes, **85 / 12 / 3** focal restraint (85% neutral canvas, 12% stepped surfaces & hairlines, 3% single focal accent), `28px` rounded cards, and `32px` passe-partout frames.
- **[`SXP-Simon/Panache`](https://github.com/SXP-Simon/Panache)** — Double-oval cameo icon seals, delicate botanical editorial pacing, and airy bookish craftsmanship.
- **Architectural Inspiration from [`chen08209/prism_ui`](https://github.com/chen08209/prism_ui)** — Layered design-system discipline: semantic surface-level propagation, contrast-checked seed palette generation, modular pure-`widgets.dart` barrels, and shader-backed decorative surfaces.

> **Clean-Room Notice:** `shiori_ui` is a 100% original, clean-room **MIT-licensed** implementation authored from scratch on `package:flutter/widgets.dart`. No source code or proprietary assets were copied from `prism_ui` or external UI kits.

---

## Highlights

- **85 / 12 / 3 Tonal Discipline & `ShioriOrnamentDensity.subtle` Default** — Calm neutral surfaces carry `85%` of the frame, stepped elevations and `1px` low-alpha hairlines carry `12%`, and a single focal primary pigment plus brushed champagne trim carry `3%`. Ornate corner flourishes and double rules stay tucked away unless explicitly requested via `ShioriOrnamentDensity.balanced` or `opulent`.
- **Dual-Layered East–West Open-Source Typography** — Bundled Latin display and editorial serifs harmoniously paired with classical CJK serifs:
  - `Playfair Display` × **霞鹜新致宋 (`LXGW Neo ZhiSong`)** for monumental headings, titles, tracked labels, and rubrics.
  - `Cormorant Garamond` × **朱雀仿宋 (`Zhuque Fangsong`)** for lyrical subheadings, long-form editorial prose (`bodyLg`), and italic captions.
- **5 Palette Modes & Dual Atmospheres** — Four curated presets with expressive aliases — `muchaGarden` / `verdantSpring` (**青瓷 · Celadon**), `twilightWisteria` / `irisSakura` (**月鸢 · Moonlit Iris**), `tiffanyPeacock` / `lagoonCrystal` (**晴海 · Fjord Glass**), and `autumnSarah` / `camelliaRose` (**山茶 · Cashmere Rose**) — plus procedural `ShioriColorScheme.fromSeed`. Each is crafted for both **Porcelain Daylight** (light) and **Obsidian Slate** (dark) with a built-in **WCAG 2.1 `≥ 4.5:1`** binary-search contrast solver (`shioriEnsureContrast`).
- **2 Custom GLSL Fragment Shaders with Procedural Fallbacks** — [`shaders/tiffany_glass.frag`](shaders/tiffany_glass.frag) (**Subtle Etched Architectural Dichroic Glass**: large serene Voronoi glass planes kept within `12%` tonal drift, whisper-soft thin-film dichroic sheen, understated pointer-reactive caustics, and razor-fine `~0.6px` translucent specular hairline seams) and [`shaders/gilded_parchment.frag`](shaders/gilded_parchment.frag) (**Serene Architectural Stage Spotlight Canvas**: unified top-center elliptical stage spotlight, ultra-faint harmonic mist, near-invisible silk micro-grain, and anti-banding dither), each backed by a pure `CustomPainter` fallback when shaders are disabled or unavailable.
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
        subtitle: 'Quiet Neo-Nouveau Atelier · 栞',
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
                    text: 'hiori weaves Alphonse Mucha proportions, etched '
                        'dichroic glass, and classical East–West serifs '
                        'into a calm, pure widgets.dart component library.',
                  ),
                  const SizedBox(height: ShioriSpacing.lg),
                  const ShioriWaveDivider(blossom: true),
                  const SizedBox(height: ShioriSpacing.lg),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ShioriButton(
                      label: 'Enter the Gallery',
                      leadingGlyph: ShioriGlyphs.shioriBookmark,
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

> **Tip:** Access theme tokens cleanly anywhere beneath `ShioriApp` via `ShioriBuildContext`: `context.shioriColors`, `context.shioriText`, `context.shioriTheme`, `context.shioriL10n`, and `context.shioriSurfaceLevel`. Both `ShioriThemeData.muchaLight()` and `muchaDark()` default to `ShioriOrnamentDensity.subtle`.

---

## Palettes & Surface Hierarchy

### Curated Palettes & Procedural Seed Generator

Every factory accepts `brightness: Brightness.light` (**Porcelain Daylight**) or `brightness: Brightness.dark` (**Obsidian Slate**). Expressive aliases (`verdantSpring`, `irisSakura`, `lagoonCrystal`, `camelliaRose`) delegate directly to the four preset factories.

| Factory · Alias | Gallery Name & Mood | Light (`Porcelain`) Key Pigments | Dark (`Obsidian Slate`) Key Pigments | `ink / bg` Contrast (Light · Dark) |
| :--- | :--- | :--- | :--- | :---: |
| `muchaGarden` · **`verdantSpring`** | **青瓷 · Celadon** — Gallery porcelain, celadon focal, brushed champagne, slate mist | `#F7F8F7` bg · `#166E52` primary · `#B59263` gold · `#52728C` wisteria | `#0E1110` bg · `#4AE3B5` primary · `#D8C3A5` gold · `#88B3C8` wisteria | `16.73:1` · `17.30:1` |
| `twilightWisteria` · **`irisSakura`** | **月鸢 · Moonlit Iris** — Obsidian canvas, luminous iris spotlight, champagne sand | `#F7F7FA` bg · `#584CE6` primary · `#B89872` gold · `#6C62C9` wisteria | `#0E0F15` bg · `#9B8CFF` primary · `#DAC5A6` gold · `#C2BAFF` wisteria | `17.08:1` · `17.40:1` |
| `tiffanyPeacock` · **`lagoonCrystal`** | **晴海 · Fjord Glass** — Harbor mist, fjord teal, brushed champagne, muted steel blue | `#F6F8FA` bg · `#0D728C` primary · `#B89A72` gold · `#4E6E9E` wisteria | `#0D1116` bg · `#52C7F2` primary · `#D8C4A4` gold · `#8DB2E8` wisteria | `16.78:1` · `17.29:1` |
| `autumnSarah` · **`camelliaRose`** | **山茶 · Cashmere Rose** — Warm mineral stone, cashmere rose, antique sand | `#F9F7F8` bg · `#B83B59` primary · `#BC9670` gold · `#8F5B72` wisteria | `#110F12` bg · `#F0829B` primary · `#E0C7A8` gold · `#CCA3B5` wisteria | `16.88:1` · `17.19:1` |
| `ShioriColorScheme.fromSeed` | Procedural WCAG-checked 85/12/3 palette from any `seedColor` & optional `floralAccent` | 4 `ShioriPaletteStyle` modes: `botanical`, `illuminated`, `tintedVellum`, `monochromeInk` | Same 4 styles with lifted focal accents & obsidian grounds | Enforced `≥ 4.5:1` for `ink`/`inkMuted`/`primary`/`on*` |

> **Verified Accent & Secondary Contrast (WCAG 2.1):** Computed directly from [`lib/src/theme/color_scheme.dart`](lib/src/theme/color_scheme.dart), across all four presets `ink / surface` spans `17.81:1`–`18.27:1` (Light) and `15.97:1`–`16.15:1` (Dark); `inkMuted / bg` spans `5.89:1`–`6.72:1` (Light) and `7.07:1`–`7.43:1` (Dark); `primary / surface` passes AA comfortably (`5.51:1`–`6.20:1` Light, `6.39:1`–`10.85:1` Dark); `onPrimary`, `onGold`, and `onWisteria` exceed `4.97:1` (Light) and `6.98:1` (Dark); and `onLeaf / leaf` exceeds `4.56:1` (Light) and `7.34:1` (Dark).

```dart
final scheme = ShioriColorScheme.fromSeed(
  seedColor: const Color(0xFF166E52),
  floralAccent: const Color(0xFF52728C),
  brightness: Brightness.light,
  style: ShioriPaletteStyle.botanical,
);
```

### Nested Surface Hierarchy (`ShioriSurfaceLevel`)

Containers inherit and advance elevation automatically through `ShioriSurfaceScope` so nested cards, alcoves, and frosted panels maintain crisp tonal separation with ultra-soft ambient diffusion:

| Level | Color Token | Light (`verdantSpring`) | Dark (`irisSakura` · 月鸢) | Intended Role |
| :--- | :--- | :---: | :---: | :--- |
| `ground` | `colors.background` | `#F7F8F7` | `#0E0F15` | Full-bleed stage spotlight / obsidian canvas (`ShioriScaffold`) |
| `vellum` | `colors.surface` | `#FFFFFF` | `#161821` | Primary cards, grouped lists, modal bodies |
| `pavilion` | `colors.surfaceElevated` | `#FFFFFF` | `#1E212E` | Highlighted raised panels, popovers, active segments |
| `alcove` | `colors.surfaceAlcove` | `#EFF2F0` | `#0A0B10` | Recessed input wells, segmented tracks, inset frames |
| `stained` | `colors.surfaceTranslucent` | `#FFFFFF` @ `84%` | `#161821` @ `82%` | Frosted app bars, floating capsule docks, glass overlays |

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
| **Theme & Tokens** | [`theme_barrel.dart`](lib/src/theme/theme_barrel.dart) | `ShioriTheme`, `ShioriAnimatedTheme`, `ShioriThemeData`, `ShioriThemeDataTween`, `ShioriColorScheme`, `ShioriPaletteStyle`, `ShioriGardenTokens`, `ShioriTypography`, `ShioriSpacing`, `ShioriRadius`, `ShioriShadows`, `ShioriMotion`, `BotanicalSpringCurve`, `ShioriSurface`, `ShioriSurfaceLevel`, `ShioriSurfaceScope`, `ShioriOrnamentDensity`, `ShioriLocalizations`, `ShioriLocalizationsScope`, `ShioriBuildContext`, `shioriContrastRatio`, `shioriEnsureContrast`, `shioriOnSolidColor` | Design tokens, 4 curated 85/12/3 presets + seed generator, WCAG solver, dual-layered typography, motion physics, nested surface scoping, `subtle` default ornament density, and EN/ZH copy. |
| **Glyphs** | [`glyphs_barrel.dart`](lib/src/glyphs/glyphs_barrel.dart) | `ShioriGlyphs` (44 glyphs), `ShioriGlyph`, `ShioriGlyphIcon`, `ShioriAnimatedGlyph`, `ShioriGlyphPainter`, `ShioriGlyphLayerRole`, `ShioriGlyphSegment`, `ShioriGlyphCmd` | Two-tone `24×24` botanical and atelier vector iconography with `stem`/`petal`/`stamen` roles and staggered unfurling animations. |
| **Shapes & Shaders** | [`shapes_barrel.dart`](lib/src/shapes/shapes_barrel.dart) | `ShioriArchBorder`, `ShioriArchClipper`, `ShioriMuchaPosterBorder`, `ShioriWhiplashBorder`, `ShioriShaders`, `buildSinusoidalVinePath`, `buildNouveauLeafPath`, `buildBlossomPath`, `buildCornerVinePath`, `buildSecondaryCornerStemPath`, `buildArchClipPath`, `buildCatmullRomPath` | Organic `OutlinedBorder`s, cathedral arch clipper, analytic Hermite-to-Bezier wave & spline builders, and cached GLSL shader loader. |
| **Ornaments** | [`ornaments_barrel.dart`](lib/src/ornaments/ornaments_barrel.dart) | `ShioriWaveDivider`, `ShioriCornerVine`, `ShioriCornerVineFrame`, `ShioriCornerPosition`, `ShioriMuchaFrame`, `ShioriArchFrame`, `ShioriMuchaHalo`, `ShioriTiffanyGlass`, `ShioriParchmentBackdrop`, `ShioriBlossomMark`, `ShioriIconSeal`, `ShioriText`, `ShioriTextRole`, `ShioriRubricLabel`, `ShioriDropCap` | Quiet `2.2px`-amplitude diamond hairline dividers, `32px` passe-partout frames, broken-arc astrolabe halos, subtle etched dichroic glass panels, top-center spotlight backdrops, double-oval cameo seals, straight-rule rubrics, and illuminated drop caps. |
| **Buttons** | [`buttons_barrel.dart`](lib/src/buttons/buttons_barrel.dart) | `ShioriButton`, `ShioriButtonVariant` (6 variants), `ShioriButtonSize` (`sm`/`md`/`lg`), `ShioriIconButton`, `ShioriFloatingSealButton`, `ShioriPressable`, `ShioriPressableState`, `ShioriSegmentedControl<T>`, `ShioriSegment<T>`, `ShioriConnectedButtonGroup`, `ShioriGroupAction` | Sculpted top-lit capsule buttons (`primary`, `gilded`, `wisteria`, `sage`, `outline`, `ghost`), scalloped seal FAB, gliding alcove segmented control, and pure interaction wrapper. |
| **Inputs** | [`inputs_barrel.dart`](lib/src/inputs/inputs_barrel.dart) | `ShioriTextField`, `ShioriSearchField`, `ShioriSwitch`, `ShioriCheckbox`, `ShioriRadio<T>`, `ShioriSlider` | Crisp hairline text & search fields, sculpted `48×28` porcelain switch, `20×20` `6.5px` squircle checkbox with calligraphic stroke, concentric `20×20` radio, and `5px` pill-track slider with `20px` circular porcelain thumb. |
| **Cards** | [`cards_barrel.dart`](lib/src/cards/cards_barrel.dart) | `ShioriCard`, `ShioriExhibitionCard`, `ShioriCollapsibleSection`, `ShioriAccordion`, `ShioriAccordionItem` | Clean `28px`-rounded hairline cards (`showVine` & `cornerOrnaments` default `false`), arched-artwork exhibition cards with ribbon badges, and smoothly unfurling collapsible sections / accordions. |
| **Data & Editorial** | [`data_barrel.dart`](lib/src/data/data_barrel.dart) | `ShioriListTile`, `ShioriGroupedList`, `ShioriChip`, `ShioriBadge`, `ShioriBadgeVariant`, `ShioriAvatar`, `ShioriTimeline`, `ShioriTimelineEntry`, `ShioriTimelineStatus`, `ShioriEmptyState`, `ShioriBotanicalChart`, `ShioriChartPoint`, `ShioriProportionBar`, `ShioriProportionSegment` | Medallion list tiles, clean grouped lists, restrained chips & badges, hairline avatars, calm timelines, Catmull-Rom botanical charts, proportion bars, and minimalist empty states. |
| **Navigation** | [`navigation_barrel.dart`](lib/src/navigation/navigation_barrel.dart) | `ShioriApp`, `ShioriThemeMode`, `ShioriScaffold`, `ShioriAppBar`, `ShioriNavigationDock`, `ShioriNavItem`, `ShioriSidebar`, `ShioriSidebarItem`, `ShioriTabs`, `ShioriTabItem`, `ShioriTabView`, `ShioriBreadcrumb`, `ShioriBreadcrumbItem`, `ShioriScrollBehavior`, `ShioriVineScrollbar` | Pure `WidgetsApp` root, responsive scaffold (`840px` sidebar breakpoint), crisp `1px` bottom-hairline frosted app bar (`ornateCartouche` & `showWaveBorder` default `false`), floating capsule dock, sleek leading-bar sidebar, straight-baseline gliding tabs, breadcrumbs, and vine scrollbar. |
| **Overlays & Feedback** | [`overlays_barrel.dart`](lib/src/overlays/overlays_barrel.dart) | `ShioriDialog`, `showShioriDialog`, `ShioriSheet`, `showShioriSheet`, `showShioriSideSheet`, `ShioriSideSheetSide`, `ShioriPopover<T>`, `showShioriPopover`, `ShioriContextMenu<T>`, `ShioriMenuItem<T>`, `ShioriToast`, `ShioriToastScope`, `ShioriBanner`, `ShioriFeedbackVariant`, `ShioriTooltip`, `ShioriVineProgress`, `ShioriRosetteSpinner`, `ShioriSkeleton` | Quiet modals, swipeable bottom & side sheets, `OverlayPortal` popovers/menus/tooltips, toasts, `18px`-radius single-border banners, `6px` capsule progress bars with `8px` leading pearl, dual-arc spinners, and shimmer skeletons. |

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
