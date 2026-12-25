# Design Philosophy & Engineering Handbook · 设计哲学与工程手册

[English README](../README.md) · [简体中文 README](../README.zh-CN.md) · [License (MIT)](../LICENSE)

> **Shiori UI (栞)** treats software surfaces not as sterile machined metal or noisy antique theater, but as *quiet porcelain daylight*, *serene architectural stage spotlighting*, *subtle etched dichroic glass*, and *whisper-thin organic curves*. This bilingual handbook documents the 85 / 12 / 3 tonal discipline, mathematical curves, typographic pairings, motion physics, contrast solver, and pure `widgets.dart` shader architecture behind the library.
>
> **Shiori UI（栞）** 不将屏幕视作冰冷冲压的金属板，也不堆砌喧嚣的复古雕花，而视作**素白瓷面光影**、**静谧建筑舞台顶光**、**轻柔蚀刻二向色晶玻**与**极细克制的有机曲线**。本手册完整记录本库背后的 **85 / 12 / 3** 色彩纪律、曲线数学、双层排印、动态物理、对比度算法以及纯 `widgets.dart` 着色器架构。

---

## 1. The Laws of the Gallery · 画廊法则

*What blooms in Shiori UI vs. what withers away.*  
*何者繁盛于静谧画廊，何者退隐于克制之外。*

| Principle · 准则 | What Blooms · 繁盛（鼓励） | What Withers · 枯萎（忌讳） |
| :--- | :--- | :--- |
| **Color Discipline · 色彩纪律** | **85 / 12 / 3** tonal restraint: `85%` calm neutral canvas (**青瓷 Celadon**, **月鸢 Moonlit Iris**, **晴海 Fjord Glass**, **山茶 Cashmere Rose**), `12%` stepped surfaces & `1px` hairlines, `3%` single focal primary accent + brushed champagne trim. | Rainbow badge rows, competing secondary neon fills, saturated gradients on every card, or ungrounded pastels without focal hierarchy. |
| **Silhouette · 轮廓** | `999px` capsules, `28px` cards (`ShioriCard`), `32px` passe-partout frames (`ShioriMuchaFrame`), gothic arches, and `120px / 2.2px` whisper-thin sinusoidal hairline dividers with a single `5px` hollow 4-point diamond starlet. | Harsh `0px` box edges, thick wavy banners obstructing reading flow, or cramped uniform `4px` rectangles. |
| **Elevation · 层次** | Diffused ambient floats (`auraForest`, `auraGold`, `auraWisteria`) and nested tonal steps (`ground → vellum → pavilion → alcove → stained`) pairing `#FFFFFF` cards over `#F7F8F7` porcelain or `#161821` stepped obsidian cards over `#0E0F15` canvas. | Heavy pure-black (`#000000`) drop shadows, muddy antique washes, or harsh unbuffered `#FFFFFF` slabs on pure `#000000`. |
| **Typography · 排印** | High-contrast East–West serif pairs (`Playfair Display × 霞鹜新致宋`, `Cormorant Garamond × 朱雀仿宋`), generous `1.75–1.80` prose leading, tracked uppercase rubrics (`+1.6` to `+2.2`) flanked by `14px` straight hairlines, and uncluttered drop caps. | Dense sans-serif telemetry walls, tight `1.1` body line height, or mixed CJK/Latin baselines broken by `package:` fallback hijacking. |
| **Ornament · 装饰** | **Quiet architectural restraint**: `ShioriOrnamentDensity.subtle` is the default everywhere. Cards default to `showVine: false, cornerOrnaments: false`, app bars default to `ornateCartouche: false, showWaveBorder: false`, borders use `#10241D` @ `8%` (light) / `#FFFFFF` @ `7.5%` (dark), and halos render broken `0.8px` astrolabe arcs with `2px` cardinal diamonds. | Heavy opaque brass borders on every pixel, decorative curls obscuring tappable controls, or cartoon-heavy overlays that compete with content. |
| **Motion · 动态** | Slow organic unfurling (`550ms`), calm blooming (`700ms`), subtle `0.98` press scale, and immediate `Duration.zero` under reduced motion. | Jittery bouncy overshoots, snappy `80ms` mechanical flips, or unguarded infinite tickers that break `pumpAndSettle()` and cause vestibular fatigue. |
| **Color & Ink · 色彩与对比** | Crisp pigment harmony enforcing WCAG 2.1 `≥ 4.5:1` contrast via HSL lightness solving while keeping hue and saturation alive. | Unchecked pastel-on-porcelain text, low-contrast captions on tinted glass, or hardcoded light-only colors that collapse in Obsidian Slate dark mode. |

---

## 2. Organic Geometry & Curves · 有机几何与曲线律

All spacing and radii are centralized in [`lib/src/theme/tokens.dart`](../lib/src/theme/tokens.dart), and every curved contour is generated analytically in [`lib/src/shapes/wave_path.dart`](../lib/src/shapes/wave_path.dart).

### Radii & Spacing Rhythm · 圆角与留白节奏

- **`ShioriRadius` (Token Scale)**
  - `pill = 999.0` — Buttons (`ShioriButton`), search fields, floating capsule docks, switches, badges, and single-line text fields.
  - `frame = 48.0` — Poster-scale `ShioriMuchaPosterBorder` token *(note: `ShioriMuchaFrame` defaults to a calmer `32.0` passe-partout outer radius with a `6px`-inset `0.7px` inner hairline)*.
  - `card = 32.0` — Token baseline for sheets (`ShioriSheet`), exhibition frames, and `ShioriTiffanyGlass` *(note: `ShioriCard` defaults to a crisper `28.0` radius)*.
  - `alcove = 28.0` — Recessed multiline input wells and nested alcoves.
  - `petal = 20.0` — Smaller floating pills, tooltips, and soft inner badges *(banners use `18.0`)*.
  - `seed = 10.0` — Superellipse token *(compact checkboxes use `6.5px` radius on `20×20`)*.
- **`ShioriSpacing`** — An airy editorial progression from `xs = 4.0`, `sm = 8.0`, `md = 16.0`, `lg = 24.0`, `xl = 32.0`, **`cardPadding = 36.0`**, `xxl = 48.0`, `xxxl = 64.0`, `sectionGap = 96.0`, to `grandGap = 128.0`, framed within `pageMaxWidth = 1080.0`.

### Analytic Sinusoidal Hairline Waves · 解析正弦发丝波

Rather than approximating a sine wave with jagged line segments, `buildSinusoidalVinePath` divides the span into **quarter-wave Hermite-to-Bezier spans** (`step = min(wavelength / 4, width)`) with exact analytic derivatives:

$$y(x) = y_0 + A \sin\!\big((x - x_0)\,\omega + \phi\big), \qquad y'(x) = A\,\omega \cos\!\big((x - x_0)\,\omega + \phi\big), \qquad \omega = \frac{2\pi}{\lambda}$$

Each segment places cubic control handles at $\Delta x / 3$ along the exact tangent slope. `ShioriWaveDivider` defaults to **wavelength $\lambda = 120\text{px}$**, **amplitude $A = 2.2\text{px}$**, and **`height = 16\text{px}`**, centering a tiny `5px` hollow 4-point diamond starlet flanked by `10px` negative-space gaps when `blossom: true`.

*中文说明：* 正弦发丝波不使用折线逼近，而按四分之一波长切分并用精确一阶导数构造 Hermite 三次贝塞尔曲线段。`ShioriWaveDivider` 默认波长 `120px`、振幅 `2.2px`、高度 `16px`，在 `blossom: true` 时仅于留白中央点缀一枚 `5px` 镂空四芒菱星。

### Cathedral Arches & Custom `OutlinedBorder`s · 哥特植物拱门与异形边框

- **`buildArchClipPath`** crafts Alphonse Mucha rounded arches using the classic circular-dome Bezier tension constant $k = 0.5522847498$, optional inward `shoulderInset`, and softly rounded `bottomRadius = 16.0` base corners.
- **`buildNouveauLeafPath`** draws asymmetric S-curved leaf blades from opposing cubic edges (`widthFactor = 0.42`, `curveOffset = 0.12`).
- **`buildBlossomPath`** generates 5- or 6-petal rosette contours radiating smoothly from `innerRadiusRatio = 0.28`.
- **`buildCornerVinePath` / `buildSecondaryCornerStemPath`** construct paired whiplash curves and inner tendrils anchored inside a square corner box (suppressed when `ShioriOrnamentDensity.subtle`).
- **`buildCatmullRomPath`** threads uniform Catmull-Rom splines (`tension = 0.5`) through chart points and timelines.

The three reusable `OutlinedBorder` shapes in `lib/src/shapes/`:

1. [`ShioriWhiplashBorder`](../lib/src/shapes/whiplash_border.dart) — Capsule/rounded hairline border (`borderRadius = 32.0`, `doubleRule` & `cornerCurls` toggled off on restrained surfaces like `ShioriTiffanyGlass`).
2. [`ShioriArchBorder`](../lib/src/shapes/arch_border.dart) — Arched frame (`archHeightRatio = 0.38`, `bottomRadius = 16.0`, single-rule hairline on `ShioriArchFrame`).
3. [`ShioriMuchaPosterBorder`](../lib/src/shapes/mucha_border.dart) — Poster-grade double frame (`borderRadius = 48.0`, `ruleInset = 10.0`, `archHeightRatio = 0.26`, `crestDepth = 6.0`, `medallionRadius = 10.0`) available for opulent compositions.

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

---

## 4. Botanical Motion Choreography & Restrained Controls · 动态编舞与克制控件

Motion in [`lib/src/theme/motion.dart`](../lib/src/theme/motion.dart) mirrors how petals unfold in quiet daylight and settle smoothly without jitter:

| Token (`ShioriMotion`) | Value | Curve / Physics | Primary Usage · 典型场景 |
| :--- | :---: | :--- | :--- |
| `unfurlDuration` | `550ms` | `Cubic(0.32, 0.08, 0.16, 1.0)` | Button hover unfurl, tab pane rise (`8px`), focus bloom on text fields, glyph strokes. |
| `bloomDuration` | `700ms` | `Cubic(0.42, 0.0, 0.20, 1.0)` | Card hover halo lift, ambient state blossoming. |
| `gentleDuration` | `480ms` | `Curves.easeInOutCubic` | Quiet disclosures, subtle opacity shifts, secondary state changes. |
| `themeTransitionDuration` | `650ms` | `ShioriMotion.bloomCurve` | Cross-fading palettes & typography inside `ShioriAnimatedTheme`. |
| `petalSpringCurve` | Normalized | `BotanicalSpringCurve(mass: 1.0, stiffness: 140.0, dampingRatio: 0.78)` | Tactile spring settling cleanly to `1.0`. |
| `pressScale` | `0.98` | — | Subtle tactile press depression inside `ShioriPressable`. |

### Restrained Sculpted Controls · 雕塑感克制控件原则

- **Buttons (`ShioriButton`)** — Top-lit focal gradient with subtle inner sheen strictly on `primary`; quiet brushed champagne (`gilded`), crisp `1px` hairline (`outline`), and clean straight-underline (`ghost`) for supporting actions.
- **Form Controls** — Clean `48×28` porcelain-thumb `ShioriSwitch`, `20×20` `6.5px`-radius squircle `ShioriCheckbox` with path-metric calligraphic checkmark, `20×20` concentric `ShioriRadio`, and `5px` pill-track `ShioriSlider` with sculpted `20px` circular porcelain thumb.
- **Navigation & Progress** — `ShioriAppBar` defaults to a crisp straight `1px` bottom hairline (`ornateCartouche: false, showWaveBorder: false`); `ShioriSidebar` uses straight `1px` hairlines and a sleek leading indicator bar; `ShioriTabs` glides a `2px` primary bar along a straight `1px` baseline; `ShioriVineProgress` paints a `6px` rounded capsule trough with an `8px` glowing leading light-pearl.
- **Reduced Motion** — `ShioriMotion.resolveDuration` returns `Duration.zero` and `ShioriMotion.shouldAnimate` stops ambient loops whenever reduced motion is enabled, leaving `ShioriRosetteSpinner` and `ShioriSkeleton` at calm static frames with zero active tickers.

---

## 5. 85 / 12 / 3 Porcelain & Obsidian Color Architecture · 85 / 12 / 3 色彩架构

### Dual Atmospheric Modes & Quiet Focal Contrast · 双昼夜氛围与焦点对比

In **Porcelain Daylight**, `85%` serene off-white canvases (`#F7F8F7` **青瓷 Celadon**, `#F7F7FA` **月鸢 Moonlit Iris**, `#F6F8FA` **晴海 Fjord Glass**, `#F9F7F8` **山茶 Cashmere Rose**) frame pure `#FFFFFF` stepped cards and soft alcove wells, letting a **single focal pigment** (`#166E52`, `#584CE6`, `#0D728C`, `#B83B59`) command attention alongside quiet brushed champagne trims (`#B59263`–`#BC9670`).

In **Obsidian Slate Dark Mode**, calm stepped slate grounds (`#0E1110`, `#0E0F15`, `#0D1116`, `#110F12`) elevate subtly (`+6%` lightness per tier) under `7.5%`-alpha white hairlines. In **月鸢 · Moonlit Iris Dark**, the `#0E0F15` canvas and `#161821` cards allow luminous `#9B8CFF` iris focal accents and hushed `#DAC5A6` champagne sand to glow with architectural clarity.

### Curated Presets & Verified WCAG 2.1 Ratios · 预设与精确对比度验证

All ratios below are computed directly from [`lib/src/theme/color_scheme.dart`](../lib/src/theme/color_scheme.dart):

| Preset Factory · Alias | Light `ink / bg` | Light `ink / surf` | Light `inkMuted / bg` | Light `primary / surf` | Light `onPrimary` | Dark `ink / bg` | Dark `ink / surf` | Dark `inkMuted / bg` | Dark `primary / surf` | Dark `onPrimary` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `muchaGarden` · **`verdantSpring`** (**青瓷 · Celadon**) | `16.73:1` | `17.81:1` | `5.93:1` | `6.20:1` | `6.20:1` | `17.30:1` | `16.05:1` | `7.26:1` | `10.85:1` | `10.48:1` |
| `twilightWisteria` · **`irisSakura`** (**月鸢 · Moonlit Iris**) | `17.08:1` | `18.27:1` | `6.47:1` | `5.85:1` | `5.85:1` | `17.40:1` | `16.10:1` | `7.07:1` | `6.39:1` | `6.98:1` |
| `tiffanyPeacock` · **`lagoonCrystal`** (**晴海 · Fjord Glass**) | `16.78:1` | `17.87:1` | `5.89:1` | `5.52:1` | `5.52:1` | `17.29:1` | `15.97:1` | `7.43:1` | `9.00:1` | `8.91:1` |
| `autumnSarah` · **`camelliaRose`** (**山茶 · Cashmere Rose**) | `16.88:1` | `18.01:1` | `6.72:1` | `5.51:1` | `5.51:1` | `17.19:1` | `16.15:1` | `7.21:1` | `7.14:1` | `7.47:1` |

*Secondary solid checks:* `onGold / gold` spans `6.52:1`–`7.06:1` (Light) and `10.49:1`–`10.98:1` (Dark); `onWisteria / wisteria` spans `4.97:1`–`5.37:1` (Light) and `7.81:1`–`10.29:1` (Dark); `onLeaf / leaf` spans `4.56:1`–`4.73:1` (Light, with Celadon tuned to `#2D8467` specifically for AA) and `7.34:1`–`8.46:1` (Dark).

### WCAG 2.1 Binary-Search Contrast Solver · WCAG 二分对比度求解器

[`lib/src/theme/colors.dart`](../lib/src/theme/colors.dart) implements three pure functions used by `ShioriColorScheme.fromSeed`:

1. **`shioriContrastRatio(Color a, Color b)`** — Computes symmetric WCAG 2.1 relative luminance contrast: `(L_lighter + 0.05) / (L_darker + 0.05)` in `[1.0, 21.0]`.
2. **`shioriEnsureContrast(candidate, background, {minContrast = 4.5, preferLighter = false})`** — Preserves the candidate's **HSL hue and saturation** while running a **20-iteration binary search** on lightness along the preferred direction (plus a `±0.005` quantization guard).
3. **`shioriOnSolidColor(Color background)`** — Picks either `ShioriGardenTokens.obsidianInk` (`#0B0E14`) or `ShioriGardenTokens.pureWhite` (`#FFFFFF`), whichever yields the higher contrast ratio against solid fills.

### Nested Surface Hierarchy · 嵌套纸面层级流转

```mermaid
flowchart LR
    G["ground\n(colors.background)"] --> V["vellum\n(colors.surface)"]
    V --> P["pavilion\n(colors.surfaceElevated)"]
    P --> A["alcove\n(colors.surfaceAlcove)"]
    A --> S["stained\n(colors.surfaceTranslucent)"]
    S -. "clamps" .-> S
```

`ShioriSurface` reads its enclosing tier from `ShioriSurfaceScope.of(context)` and automatically advances one step via `ShioriSurfaceLevel.next`, establishing a new `ShioriSurfaceScope` for its subtree.

---

## 6. Clean-Room Pure `widgets.dart` Architecture & Shader Pipeline · 净室纯组件架构与着色器管线

### Architectural Boundaries · 架构边界

- **Zero Material / Cupertino imports** across the entire `lib/` tree — only `package:flutter/widgets.dart`, `dart:math`, `dart:ui`, `collection`, and `vector_math` are imported.
- **Root App Replacement:** [`ShioriApp`](../lib/src/navigation/app.dart) wraps `WidgetsApp` directly with `ShioriAnimatedTheme`, `ShioriLocalizationsScope`, `ShioriScrollBehavior`, and a serene fade-plus-rise page transition.
- **Modular 10-Barrel Export:** `lib/shiori_ui.dart` exposes 10 focused subsystem barrels (`theme`, `glyphs`, `shapes`, `ornaments`, `buttons`, `inputs`, `cards`, `data`, `navigation`, `overlays`).
- **Two-Tone Layered Vector Glyphs:** Every `ShioriGlyph` combines compile-time constant `ShioriGlyphSegment` primitives tagged with `ShioriGlyphLayerRole.stem`, `petal`, or `stamen`. In minimalist galleries, glyphs pair calmly in monochrome (`colors.ink`) with a single accent (`colors.primary`).

### Shader Loading & Procedural Fallback Strategy · 着色器加载与降级策略

[`ShioriShaders`](../lib/src/shapes/shader_loader.dart) caches both compiled `FragmentProgram`s asynchronously (`packages/shiori_ui/shaders/<name>.frag` → `shaders/<name>.frag` → `null`), enabling seamless `CustomPainter` fallbacks when shaders are unsupported or disabled (`enableShaders: false`).

### Uniform Float Slot Maps · 着色器 Uniform 槽位表

#### [`shaders/tiffany_glass.frag`](../shaders/tiffany_glass.frag) — *Subtle Etched Architectural Dichroic Glass*

Renders calm frosted architectural glass (`lightSurface` tinted `0.10` / `darkSurface` tinted `0.18` with `uPrimaryColor`), larger serene Voronoi planes with true perpendicular `F2 - F1` edge distance, gentle plane warp, 3-octave `softFbm` internal sheen, whisper-soft dichroic thin-film nuance (`dichroicSpectrum`), strict `≤ 12%` tonal drift (`maxDelta` `0.075` light / `0.055` dark) so foreground text reads directly with crisp contrast and zero heavy overlays, one understated pointer-reactive caustic sheen, and razor-fine `~0.6px` translucent specular hairline seams (`~16%` opacity).

| Float Slots | Uniform Name | GLSL Type | Description · 用途 |
| :---: | :--- | :---: | :--- |
| `0..1` | `uSize` | `vec2` | Logical widget dimensions `(width, height)` in pixels. |
| `2` | `uTime` | `float` | Slow dichroic phase shimmer clock in seconds. |
| `3..4` | `uPointer` | `vec2` | Normalized `0..1` hover position driving caustic sheen. |
| `5` | `uHover` | `float` | Normalized `0..1` hover intensity. |
| `6..9` | `uPrimaryColor` | `vec4` | Primary architectural glass tint (e.g. `#166E52` / `#9B8CFF`). |
| `10..13` | `uAccentColor` | `vec4` | Secondary harmonic dichroic tint. |
| `14..17` | `uGoldColor` | `vec4` | Subtle hairline specular warmth (e.g. `#B59263` / `#DAC5A6`). |
| `18` | `uAlpha` | `float` | Overall glass opacity (`0..1`). |

*Procedural Fallback:* `_TiffanyGlassPainter` caches convex Voronoi facet polygons keyed by quantized size, blending `surfaceColor` with `14%` `primaryColor`, keeping facet variance within `10%–12%`, and stroking razor-fine `0.6px` hairlines at `16%` alpha.

#### [`shaders/gilded_parchment.frag`](../shaders/gilded_parchment.frag) — *Serene Architectural Stage Spotlight Canvas*

Synthesizes a whisper-quiet gallery backdrop anchored by a **unified top-center elliptical stage spotlight** centered at `(0.50, -0.06)`, plus an ultra-faint concentric harmonic mist with zero chromatic conflict. Dark mode blends cleanly via soft screen emission capped at `0.14` primary / `0.03` secondary; light mode caps at `0.05` primary / `0.02` secondary. Adds near-invisible silk micro-grain (`uGrainIntensity * 0.18`), crisp corners in light mode / gentle depth in dark mode (`uVignetteIntensity` scaled `0.04x` light / `0.22x` dark), and triangular-PDF anti-banding dither.

| Float Slots | Uniform Name | GLSL Type | Description · 用途 |
| :---: | :--- | :---: | :--- |
| `0..1` | `uSize` | `vec2` | Logical surface size `(width, height)` in pixels. |
| `2..5` | `uBaseColor` | `vec4` | Porcelain (`#F7F8F7`) or obsidian slate (`#0E0F15`) base ground. |
| `6..9` | `uBloomPrimary` | `vec4` | Unified top-center stage spotlight tint (`colors.primary` @ `0.04` light / `0.09` dark). |
| `10..13` | `uBloomGold` | `vec4` | Ultra-faint secondary harmonic mist (`0.0` alpha in default quiet mode). |
| `14` | `uGrainIntensity` | `float` | Silk micro-grain strength (default `0.008`, clamped `0..0.25`, scaled `0.18x` in shader). |
| `15` | `uVignetteIntensity` | `float` | Edge depth strength (default `0.025`, clamped `0..0.65`, scaled `0.04x` light / `0.22x` dark). |

*Procedural Fallback:* `ShioriParchmentBackdrop` paints the flat ground, a radial top-center spotlight (`primary` @ `0.04` light / `0.09` dark), and subtle radial edge depth (`showSubtleVines` defaults to `false` to preserve calm corners).

---

*Clean-room MIT-licensed design system crafted by SXP-Simon · 以纯 `widgets.dart` 与开源字体书写的静谧新艺术设计系统。*
