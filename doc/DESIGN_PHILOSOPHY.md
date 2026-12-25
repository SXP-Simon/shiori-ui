# Design Philosophy & Engineering Handbook · 设计哲学与工程手册

[English README](../README.md) · [简体中文 README](../README.zh-CN.md) · [License (MIT)](../LICENSE)

> **Shiori UI (栞)** treats software surfaces not as sterile machined metal, but as *airy snow alabaster silk*, *iridescent crystal prism glass*, and *living botanical curves*. This bilingual handbook documents the modern Neo-Nouveau aesthetic laws, mathematical curves, typographic pairings, motion physics, contrast solver, and pure `widgets.dart` shader architecture behind the library.
>
> **Shiori UI（栞）** 不将屏幕视作冰冷冲压的金属板，而视作**霜白极光丝绸**、**虹彩晶玻棱镜**与**缓步攀援的有机藤蔓**。本手册完整记录本库背后的现代新艺术（Neo-Nouveau）美学法则、曲线数学、双层排印、动态物理、对比度算法以及纯 `widgets.dart` 着色器架构。

---

## 1. The Laws of the Garden · 花园法则

*What blooms in Shiori UI vs. what withers away.*  
*何者繁盛于花园，何者枯萎于门外。*

| Principle · 准则 | What Blooms · 繁盛（鼓励） | What Withers · 枯萎（忌讳） |
| :--- | :--- | :--- |
| **Silhouette · 轮廓** | `999px` capsules, `32px` cards, `48px` Mucha frames, gothic arches, and `120px / 8px` sinusoidal vine dividers. | Harsh `0px` box edges, unstyled `1px` gray horizontal dividers, or cramped uniform `4px` rectangles. |
| **Elevation · 层次** | Diffused ambient floats (`auraForest`, `auraGold`, `auraWisteria`) and nested tonal steps (`ground → vellum → pavilion → alcove → stained`) pairing `#FFFFFF` cards over tinted `#F6FAF8` alabaster grounds. | Heavy pure-black (`#000000`) drop shadows, muddy brown antique washes, or harsh unbuffered `#FFFFFF` slabs on pure `#000000`. |
| **Typography · 排印** | High-contrast East–West serif pairs (`Playfair Display × 霞鹜新致宋`, `Cormorant Garamond × 朱雀仿宋`), generous `1.75–1.80` prose leading, tracked uppercase rubrics (`+1.6` to `+2.2`), and illuminated drop caps. | Dense sans-serif telemetry walls, tight `1.1` body line height, or mixed CJK/Latin baselines broken by `package:` fallback hijacking. |
| **Ornament · 装饰** | **De-brassed modern restraint**: crisp low-alpha hairline borders (`#0F2E22` @ `10%` light / `#E6F4EE` @ `9%` dark), density-aware double rules (`opulent` only for inner double rules & corner curls on glass panels), and `ShioriOrnamentDensity` (`subtle` / `balanced` / `opulent`, defaulting to `balanced`). | Heavy opaque brass borders on every pixel, decorative clutter obscuring tappable targets, or vivid `#16C172` (`springShoot`) used as large background fills instead of small sprout/`New` badges with high-contrast ink. |
| **Motion · 动态** | Slow organic unfurling (`550ms`), calm blooming (`700ms`), subtle `0.98` petal press, `3°` vine hover sway, and immediate `Duration.zero` under reduced motion. | Jittery bouncy overshoots, snappy `80ms` mechanical flips, or unguarded infinite tickers that break `pumpAndSettle()` and cause vestibular fatigue. |
| **Color & Ink · 色彩** | Crisp modern pigment harmony enforcing WCAG 2.1 `≥ 4.5:1` contrast via HSL lightness solving while keeping hue and saturation alive. | Unchecked pastel-on-snow text, white text blindly stamped onto honey gold (`#E09119`), or hardcoded light-only colors that collapse in Midnight Slate dark mode. |

---

## 2. Organic Geometry & Curves · 有机几何与曲线律

All spacing and radii are centralized in [`lib/src/theme/tokens.dart`](../lib/src/theme/tokens.dart), and every curved contour is generated analytically in [`lib/src/shapes/wave_path.dart`](../lib/src/shapes/wave_path.dart).

### Radii & Spacing Rhythm · 圆角与留白节奏

- **`ShioriRadius`**
  - `pill = 999.0` — Buttons (`ShioriButton`), search fields, floating capsule docks, switches, badges, and single-line text fields.
  - `frame = 48.0` — Poster-scale Mucha frames (`ShioriMuchaPosterBorder`, `ShioriMuchaFrame`).
  - `card = 32.0` — Standard cards (`ShioriCard`), sheets (`ShioriSheet`), grouped lists, and Tiffany glass panels.
  - `alcove = 28.0` — Recessed multiline input wells and nested alcoves.
  - `petal = 20.0` — Smaller floating pills, tooltips, and soft inner badges.
  - `seed = 10.0` — Superellipse checkbox squircles and compact seed nodes.
- **`ShioriSpacing`** — An airy editorial progression from `xs = 4.0`, `sm = 8.0`, `md = 16.0`, `lg = 24.0`, `xl = 32.0`, **`cardPadding = 36.0`**, `xxl = 48.0`, `xxxl = 64.0`, `sectionGap = 96.0`, to `grandGap = 128.0`, framed within `pageMaxWidth = 1080.0`.

### Analytic Sinusoidal Vine Waves · 解析正弦藤蔓波

Rather than approximating a sine wave with jagged line segments, `buildSinusoidalVinePath` divides the span into **quarter-wave Hermite-to-Bezier spans** (`step = min(wavelength / 4, width)`) with exact analytic derivatives:

$$y(x) = y_0 + A \sin\!\big((x - x_0)\,\omega + \phi\big), \qquad y'(x) = A\,\omega \cos\!\big((x - x_0)\,\omega + \phi\big), \qquad \omega = \frac{2\pi}{\lambda}$$

Each segment places cubic control handles at $\Delta x / 3$ along the exact tangent slope, defaulting to **wavelength $\lambda = 120\text{px}$** and **amplitude $A = 8\text{px}$** — producing silk-smooth curves at any DPR, arbitrary phase offset, or trailing width.

*中文说明：* 正弦藤蔓波不使用折线逼近，而按四分之一波长切分并用精确一阶导数构造 Hermite 三次贝塞尔曲线段（默认波长 `120px`、振幅 `8px`），在任意缩放倍率、相位与截断宽度下均保持顺滑连续。

### Cathedral Arches & Custom `OutlinedBorder`s · 哥特植物拱门与异形边框

- **`buildArchClipPath`** crafts Alphonse Mucha rounded arches using the classic circular-dome Bezier tension constant $k = 0.5522847498$, optional inward `shoulderInset`, and softly rounded `bottomRadius = 16.0` base corners — eliminating sharp 90° angles anywhere on the silhouette.
- **`buildNouveauLeafPath`** draws asymmetric S-curved leaf blades from opposing cubic edges (`widthFactor = 0.42`, `curveOffset = 0.12`).
- **`buildBlossomPath`** generates 5- or 6-petal rosette contours radiating smoothly from `innerRadiusRatio = 0.28`.
- **`buildCornerVinePath` / `buildSecondaryCornerStemPath`** construct paired primary gold whiplash curves and inner sage tendrils anchored inside a square corner box.
- **`buildCatmullRomPath`** threads uniform Catmull-Rom botanical splines (`tension = 0.5`) through chart points and timelines.

The three reusable `OutlinedBorder` shapes in `lib/src/shapes/`:

1. [`ShioriWhiplashBorder`](../lib/src/shapes/whiplash_border.dart) — Double-ruled capsule/rounded border (`borderRadius = 32.0`, `ruleInset = 4.0`, optional `cornerCurls`).
2. [`ShioriArchBorder`](../lib/src/shapes/arch_border.dart) — Arched frame (`archHeightRatio = 0.38`, `bottomRadius = 16.0`, `doubleRule = true`, `ruleInset = 5.0`, optional `showSpandrels` & `showCornerBuds`), paired with `ShioriArchClipper`.
3. [`ShioriMuchaPosterBorder`](../lib/src/shapes/mucha_border.dart) — Poster-grade double frame (`borderRadius = 48.0`, `ruleInset = 10.0`, `archHeightRatio = 0.26`, `crestDepth = 6.0`, `medallionRadius = 10.0`) with top/bottom scalloped crest indentations and four concentric corner pearl medallions.

---

## 3. Dual-Layered East–West Serif Typography · 双层中西文衬线排印体系

Mixing Latin display serifs with default OS sans-serif Chinese creates severe stylistic friction. [`lib/src/theme/typography.dart`](../lib/src/theme/typography.dart) solves this by bundling **four harmonized open-source serif families**:

| Layer · 层级 | Latin Family · 西文字体 | CJK Family · 中文字体 | Aesthetic Character · 气质定位 |
| :--- | :--- | :--- | :--- |
| **Display & Structure · 标题与骨架构字** | `Playfair Display` ([OFL 1.1](../assets/fonts/PlayfairDisplay-OFL.txt)) | **霞鹜新致宋 `LXGW Neo ZhiSong`** ([IPA v1.0](../assets/fonts/LXGWNeoZhiSong-LICENSE.md)) | High stroke contrast, crisp bracketed serifs, architectural poise for `display`, `headingLg`, `heading`, `headingSm`, `title`, `label`, and `rubric`. |
| **Editorial & Voice · 抒情与阅读韵律** | `Cormorant Garamond` ([OFL 1.1](../assets/fonts/CormorantGaramond-OFL.txt)) | **朱雀仿宋 `Zhuque Fangsong`** ([OFL 1.1](../assets/fonts/ZhuqueFangsong-OFL.txt)) | Graceful calligrapher's cadence, slightly condensed warmth, airy legibility for `subheading`, `bodyLg`, `captionItalic`, and the fallback chain of `body` / `bodySm`. |

> **Subtle Engineering Detail:** `body` (`16px`) and `bodySm` (`14px`) pair `Playfair Display` for Latin numerals/punctuation with `shioriEditorialFallback` (`Zhuque Fangsong` first) for CJK prose, giving body text unmistakable classical Fangsong elegance while maintaining crisp Latin contrast.

### Why `package:` Is Intentionally Omitted on `TextStyle` · 为何不在 `TextStyle` 上设置 `package:`

In Flutter, specifying `package: 'shiori_ui'` on a `TextStyle` causes the engine to **prepend `'packages/shiori_ui/'` to *every* entry inside `fontFamilyFallback`** — silently breaking bare system fallback names like `'LXGW WenKai'`, `'Noto Serif CJK SC'`, `'Songti SC'`, `'Georgia'`, and `'serif'`.

Shiori UI avoids this trap by:

1. Omitting `package:` on every `TextStyle` in `ShioriTypography.standard()`.
2. Prefixing **only** bundled package font constants explicitly:
   - `shioriDisplayFontFamily = 'packages/shiori_ui/Playfair Display'`
   - `shioriEditorialFontFamily = 'packages/shiori_ui/Cormorant Garamond'`
   - `shioriCjkDisplayFontFamily = 'packages/shiori_ui/LXGW Neo ZhiSong'`
   - `shioriCjkEditorialFontFamily = 'packages/shiori_ui/Zhuque Fangsong'`
3. Keeping OS fallbacks bare inside `shioriDisplayFallback` and `shioriEditorialFallback`.

*中文说明：* 若在 `TextStyle` 上直接填写 `package: 'shiori_ui'`，Flutter 会把包名前缀强行拼接到 `fontFamilyFallback` 数组中的每一个回退字体名上，导致系统字体（如 `Noto Serif CJK SC`、`Songti SC`、`Georgia`、`serif`）彻底失效。因此本库仅在内置字体常量上显式携带 `packages/shiori_ui/` 前缀，并在 `TextStyle` 上省略 `package:`，从而完好保留跨平台回退链。

---

## 4. Botanical Motion Choreography · 植物动态编舞

Motion in [`lib/src/theme/motion.dart`](../lib/src/theme/motion.dart) mirrors how petals unfold in morning sunlight and vines settle after a breeze — unhurried, damped, never frantic.

| Token (`ShioriMotion`) | Value | Curve / Physics | Primary Usage · 典型场景 |
| :--- | :---: | :--- | :--- |
| `unfurlDuration` | `550ms` | `Cubic(0.32, 0.08, 0.16, 1.0)` | Button hover unfurl, tab pane rise (`8px`), focus bloom on text fields, glyph strokes. |
| `bloomDuration` | `700ms` | `Cubic(0.42, 0.0, 0.20, 1.0)` | Card hover halo & vine rotation, ambient state blossoming. |
| `gentleDuration` | `480ms` | `Curves.easeInOutCubic` | Quiet disclosures, subtle opacity shifts, secondary state changes. |
| `themeTransitionDuration` | `650ms` | `ShioriMotion.bloomCurve` | Cross-fading palettes & typography inside `ShioriAnimatedTheme`. |
| `petalSpringCurve` | Normalized | `BotanicalSpringCurve(mass: 1.0, stiffness: 140.0, dampingRatio: 0.78)` | Tactile spring settling cleanly to `1.0` (`_simulation.x(t) / _endValue`). |
| `pressScale` | `0.98` | — | Subtle tactile petal depression inside `ShioriPressable`. |
| `vineHoverAngle` | `3°` (`3π / 180`) | — | Clockwise gentle sway of climbing corner vines on `ShioriCard` hover. |

### Reduced-Motion Accessibility · 减弱动态效果无障碍适配

Every animated component consults `MediaQuery.maybeDisableAnimationsOf(context)` through two helpers:

- `ShioriMotion.resolveDuration(context, base)` → returns `Duration.zero` when animations are disabled.
- `ShioriMotion.shouldAnimate(context, animate)` → disables ambient loops and continuous tickers.

`ShioriRosetteSpinner` renders a serene static frame (`0.35` turn) and `ShioriSkeleton` rests at its warm vellum midpoint with **zero active tickers** whenever reduced motion is requested or `animating == false`.

---

## 5. Snow Alabaster & Midnight Slate Color Architecture · 霜白浅色与深海夜蓝色彩架构

### Dual Atmospheric Modes & De-Brassed Modern Neo-Nouveau · 双昼夜氛围与去黄铜化克制美学

Shiori UI pairs crisp **Snow Alabaster** light surfaces (`#F6FAF8` canvas, `#FFFFFF` cards, `#ECF3EF` alcoves) with vibrant emerald (`#10855D`), honey gold (`#E09119`), and iris violet (`#7C5CFA`) accents in **Verdant Spring** (`verdantSpring` / `muchaGarden`). In dark mode, it shifts to sleek **Midnight Slate** (`#0A0E13` canvas, `#121820` surface, `#19222D` elevated) illuminated by bioluminescent emerald glow (`#34D399`), champagne gold (`#FBBF24`), and moon iris (`#A78BFA`).

Rather than wrapping every card in thick antique brass, borders default to low-alpha neutral hairlines (`#0F2E22` @ `10%` light, `#E6F4EE` @ `9%` dark) that bloom into accent tones on hover/focus (`borderGoldHover`), while `ShioriOrnamentDensity.balanced` (the default) keeps corners airy and reserves double-ruled inner frames and corner curls on panels like `ShioriTiffanyGlass` for `ShioriOrnamentDensity.opulent`.

### Curated Presets, Modern Aliases & Verified WCAG Ratios · 预设、现代别名与对比度验证

| Preset Factory · Modern Alias | Light `ink / bg` | Light `ink / surface` | Light `primary / surface` | Dark `ink / bg` | Dark `ink / surface` | Dark `primary / surface` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `muchaGarden` · **`verdantSpring`** (清露新芽) | `16.62:1` | `17.49:1` | `4.63:1` | `17.88:1` | `16.48:1` | `9.28:1` |
| `twilightWisteria` · **`irisSakura`** (星夜鸢尾) | `17.35:1` | `18.53:1` | `5.71:1` | `17.69:1` | `16.45:1` | `6.31:1` |
| `tiffanyPeacock` · **`lagoonCrystal`** (琉璃晴海) | `16.20:1` | `17.18:1` | `4.91:1` | `17.76:1` | `16.34:1` | `8.26:1` |
| `autumnSarah` · **`camelliaRose`** (朝露山茶) | `17.21:1` | `18.24:1` | `4.73:1` | `17.96:1` | `16.82:1` | `6.79:1` |

### WCAG 2.1 Binary-Search Contrast Solver · WCAG 二分对比度求解器

[`lib/src/theme/colors.dart`](../lib/src/theme/colors.dart) implements three pure functions used by `ShioriColorScheme.fromSeed`:

1. **`shioriContrastRatio(Color a, Color b)`** — Computes symmetric WCAG 2.1 relative luminance contrast: `(L_lighter + 0.05) / (L_darker + 0.05)` in `[1.0, 21.0]`.
2. **`shioriEnsureContrast(candidate, background, {minContrast = 4.5, preferLighter = false})`** — Preserves the candidate's **HSL hue and saturation** while running a **20-iteration binary search** on lightness along the preferred direction (automatically flipping if the preferred extreme cannot satisfy `minContrast`). Because 8-bit sRGB channel quantization can nudge a borderline color just beneath the threshold, a final `±0.005` lightness step guard guarantees the returned pigment strictly passes `minContrast`.
3. **`shioriOnSolidColor(Color background)`** — Picks either `ShioriGardenTokens.obsidianInk` (`#0B0E14`) or `ShioriGardenTokens.pureWhite` (`#FFFFFF`), whichever yields the higher contrast ratio against solid buttons, badges, or gold/spring-bud fills.

*中文说明：* `shioriEnsureContrast` 在保持原始色相与饱和度的前提下，对 HSL 明度执行 20 次二分搜索以达成目标 WCAG 对比度（默认 `4.5:1`）；若 8 位 sRGB 量化导致边界误差，则追加 `±0.005` 步长微调兜底。`ShioriColorScheme.fromSeed` 会据此依次校验 `primary`、`onPrimary`、`onPrimaryContainer`、`ink`、`inkMuted`（均 `≥ 4.5:1`）及 `inkSubtle`（`≥ 3.5:1`），同时支持 `botanical`、`illuminated`、`tintedVellum`、`monochromeInk` 四种色调策略。

### Nested Surface Hierarchy · 嵌套纸面层级流转

```mermaid
flowchart LR
    G["ground\n(colors.background)"] --> V["vellum\n(colors.surface)"]
    V --> P["pavilion\n(colors.surfaceElevated)"]
    P --> A["alcove\n(colors.surfaceAlcove)"]
    A --> S["stained\n(colors.surfaceTranslucent)"]
    S -. "clamps" .-> S
```

`ShioriSurface` reads its enclosing tier from `ShioriSurfaceScope.of(context)` and automatically advances one step via `ShioriSurfaceLevel.next`, establishing a new `ShioriSurfaceScope` for its subtree. That means nesting a `ShioriCard` inside a `ShioriScaffold`, a recessed `ShioriSegmentedControl` inside a card, or a frosted dock above the canvas automatically maintains harmonious depth without manual color overrides.

---

## 6. Clean-Room Pure `widgets.dart` Architecture & Shader Pipeline · 净室纯组件架构与着色器管线

### Architectural Boundaries · 架构边界

- **Zero Material / Cupertino imports** across the entire `lib/` tree — only `package:flutter/widgets.dart`, `dart:math`, `dart:ui`, `collection`, and `vector_math` are imported.
- **Root App Replacement:** [`ShioriApp`](../lib/src/navigation/app.dart) wraps `WidgetsApp` directly with `ShioriAnimatedTheme`, `ShioriLocalizationsScope`, `ShioriScrollBehavior`, and a serene fade-plus-rise page transition.
- **Modular 10-Barrel Export:** `lib/shiori_ui.dart` exposes 10 focused subsystem barrels (`theme`, `glyphs`, `shapes`, `ornaments`, `buttons`, `inputs`, `cards`, `data`, `navigation`, `overlays`) so dependencies flow cleanly downward: `theme → glyphs/shapes → ornaments → controls/cards/data → navigation/overlays`.
- **Two-Tone Layered Vector Glyphs:** Every `ShioriGlyph` combines compile-time constant `ShioriGlyphSegment` primitives tagged with `ShioriGlyphLayerRole.stem` (ink linework), `petal` (translucent botanical wash), or `stamen` (amber/honey focal bead), allowing `ShioriGlyphPainter` to tint and animate each layer independently.

### Shader Loading & Procedural Fallback Strategy · 着色器加载与降级策略

[`ShioriShaders`](../lib/src/shapes/shader_loader.dart) caches both compiled `FragmentProgram`s asynchronously:

1. Attempts package asset key first: `packages/shiori_ui/shaders/<name>.frag`.
2. Falls back to source-relative key: `shaders/<name>.frag`.
3. Returns `null` cleanly if shaders are unsupported or disabled (`ShioriThemeData.enableShaders == false`), allowing `ShioriTiffanyGlass` and `ShioriParchmentBackdrop` to paint faithful procedural `CustomPainter` equivalents with zero errors or flicker.

### Uniform Float Slot Maps · 着色器 Uniform 槽位表

#### [`shaders/tiffany_glass.frag`](../shaders/tiffany_glass.frag) — *Iridescent Crystal & Prism Glass*

Renders aspect-correct fluid-warped Voronoi crystal facets with `F2 - F1` perpendicular seam distance, silky 4-octave FBM internal sheen and directional ripples, clarified prism tinting (blending `primary`, `accent`, and champagne pearl), pearl/sky/rose/mint thin-film iridescence (`opalescentSpectrum`), delicate crystal seed sparkles & micro-pearl glints, smooth optical beveled rims, diagonal prism light sweep, pointer-reactive caustic glow, and ultra-fine translucent champagne-pearl hairline seams (`~0.8–1.2px`, replacing dark solder patina).

| Float Slots | Uniform Name | GLSL Type | Description · 用途 |
| :---: | :--- | :---: | :--- |
| `0..1` | `uSize` | `vec2` | Logical widget dimensions `(width, height)` in pixels. |
| `2` | `uTime` | `float` | Slow iridescent phase shimmer clock in seconds. |
| `3..4` | `uPointer` | `vec2` | Normalized `0..1` hover position driving caustic glow. |
| `5` | `uHover` | `float` | Normalized `0..1` hover intensity. |
| `6..9` | `uPrimaryColor` | `vec4` | Primary crystal prism tint (e.g. `#10855D` / `#34D399`). |
| `10..13` | `uAccentColor` | `vec4` | Secondary opalescent tint (e.g. `#7C5CFA` / `#A78BFA`). |
| `14..17` | `uGoldColor` | `vec4` | Champagne-pearl hairline seam accent (e.g. `#E09119` / `#FBBF24`). |
| `18` | `uAlpha` | `float` | Overall glass opacity (`0..1`). |

*Procedural Fallback:* `_TiffanyGlassPainter` caches procedural Voronoi facet polygons keyed by rounded widget size, rendering airy pastel pearl prism facets in light mode and deep jewel facets in dark mode (or when explicit low-luminance tint overrides are supplied).

#### [`shaders/gilded_parchment.frag`](../shaders/gilded_parchment.frag) — *Airy Aurora Silk Canvas & Midnight Bioluminescent Shader*

Synthesizes an ultra-clean modern silk canvas with dual diagonal aurora light orbs (`orbPrimary` bottom-left, `orbGold` top-right), an opalescent mist bridge and sweeping aurora ribbon (`auroraRibbon`), pastel lifting + sunlit upper-left center highlight in light mode, soft screen-blended bioluminescent washes in dark mode (preventing muddy banding), delicate silk shimmer micro-grain (replacing heavy laid-paper wire & chain lines), ultra-gentle edge depth, and subtle anti-banding dither.

| Float Slots | Uniform Name | GLSL Type | Description · 用途 |
| :---: | :--- | :---: | :--- |
| `0..1` | `uSize` | `vec2` | Logical surface size `(width, height)` in pixels. |
| `2..5` | `uBaseColor` | `vec4` | Snow alabaster (`#F6FAF8`) or midnight slate (`#0A0E13`) base ground. |
| `6..9` | `uBloomPrimary` | `vec4` | Bottom-left primary aurora light orb (`colors.primary` @ `0.08` light / `0.11` dark). |
| `10..13` | `uBloomGold` | `vec4` | Top-right secondary aurora light orb (`colors.wisteria` @ `0.07` light / `0.10` dark). |
| `14` | `uGrainIntensity` | `float` | Silk shimmer micro-grain strength (default `0.010`, clamped `0..0.25`, scaled `0.35x` in shader). |
| `15` | `uVignetteIntensity` | `float` | Edge depth strength (default `0.03`, clamped `0..0.65`, scaled `0.13x` light / `0.42x` dark). |

*Procedural Fallback:* `ShioriParchmentBackdrop` paints radial pastel/aurora gradient washes, ultra-subtle radial edge depth, and optional low-opacity etched corner botanical vine arcs (suppressed when `ornamentDensity == ShioriOrnamentDensity.subtle`) whenever `enableShaders` is `false` or the compiled shader is unavailable.

---

*Clean-room MIT-licensed design system crafted by SXP-Simon · 以纯 `widgets.dart` 与开源字体书写的现代新艺术设计系统。*
