# Changelog · 更新日志

All notable changes to `shiori_ui` (栞) will be documented in this file.  
本项目遵循语义化版本规范，在此记录每次重要更新。

## 0.1.0

Initial public release of `shiori_ui` (栞) — a zero-Material-dependency Flutter UI library built directly on `package:flutter/widgets.dart` and `WidgetsApp`, blending Washi & Ink editorial craft, CJK-aware literary typography, and tactile spring physics.

首次正式发布 `shiori_ui`（栞）：基于 `WidgetsApp` 打造的零 Material 依赖 Flutter UI 组件库，融合和纸墨韵、文学排版与弹簧物理。

### Theme & Foundations · 主题与基础
- Added 6 curated light/dark editorial cover presets (`ShioriThemePreset`): `washi` (Washi 宣纸), `atri` (ATRI 海风), `himawari` (向日葵之夜), `miku` (Miku 翠玉), `scrapbook` (Scrapbook 手账), and `hack` (Hack 终端).
- Added `ShioriColorScheme.fromSeed` with 4 tonal modes (`ShioriColorStyle`): `editorial`, `tinted`, `vivid`, and `monochrome`, plus full `copyWith` and `lerp` interpolation.
- Added `ShioriThemeData`, `ShioriTheme`, and concise `ShioriBuildContext` accessors (`colors`, `shioriText`, `surfaceLevel`, `raisedSurfaceLevel`).
- Added hierarchical `ShioriSurfaceLevel` (`page` → `card` → `block` → `inset`) and `ShioriSurfaceScope` so nested dark-mode surfaces always lift upward.
- Added CJK-aware four-track `ShioriTypography` (`Shippori Mincho B1` / `Noto Serif SC`, `LXGW WenKai Screen` / `Noto Sans SC`, `JetBrains Mono`, and `DotGothic16` with tabular numeral support).
- Added continuous-curvature shape tokens (`ShioriCorner`, `ShioriRadius`, `ShioriShape` backed by native `RoundedSuperellipseBorder`) and brightness-tuned `ShioriShadows`.
- Added motion system (`ShioriEasing`, `ShioriSprings`, `ArrivingSimulation`, `ShioriMotionScope`, and `ShioriMotionContext`) respecting reduced-motion preferences.

### Surfaces, Glass & Physics · 表面、毛玻璃与触觉物理
- Added `ShioriSurface` with continuous superellipse clipping (`ClipRSuperellipse`), hairline border, specular top rim, and automatic `ShioriSurfaceLevel` propagation.
- Added `ShioriCard` with optional hairline-separated `header`/`footer` slots, interactive press feedback, and hanging `ShioriBookmarkRibbon` with bouncy spring drop.
- Added `ShioriGlassSurface` and `ShioriGlassScope` featuring diagonal bevel shine bands and opaque fallback rendering.
- Added `ShioriPaperGrain` (cached `96×96` procedural `ui.Image` texture, zero animation tickers) and `ShioriDotGrid`.
- Added `ShioriPressSurface` (`ShioriPressLook`: `ink`, `tint`, `subtle`, `none`) with squircle-clipped shimmer waves, press compression, hover tint, and standoff focus ring.
- Added `ShioriThemeCrossFade` supporting calm cross-dissolve and circular-iris reveal transitions from a tap origin.

### Vector Art & Icons · 矢量插画与图标
- Added procedural editorial artwork: `ShioriStampBadge` (vermilion Hanko seal), `ShioriBrushUnderline` / `ShioriBrushText`, `ShioriPlanetIllustration`, `ShioriSparkles`, and `ShioriSunflowerConstellation`.
- Added `ShioriIcon` and `ShioriIcons` pure-code `24×24` stroke vector icon engine with 39 crisp glyphs.

### Tactile Controls · 触觉物理控件
- Added `ShioriButton` (7 variants: `primary`, `secondary`, `editorial`, `outline`, `ghost`, `destructive`, `glass`; 3 sizes: `sm`, `md`, `lg`; built-in arc spinner), `ShioriIconButton` (with selection tint, badge counter, and hover tooltip), and `ShioriConnectedButtonGroup`.
- Added velocity-coupled, area-preserving spring `ShioriSegmentedControl` with horizontal drag scrubbing.
- Added droplet-lens `ShioriSwitch` (`52×30` track stretching into a `32×21` specular lens on press/drag).
- Added `ShioriCheckbox` (`PathMetric`-animated check and tristate minus strokes), `ShioriRadio`, and `ShioriSlider` (ticks + floating glass drag readout).
- Added `ShioriChip`, `ShioriBadge` (`ShioriBadgeTone`), and tactile `ShioriKbd` keycaps.
- Added pure `EditableText`-based `ShioriTextField` and `ShioriSearchField`.

### Editorial & Literary · 编辑与文学组件
- Added `ShioriSectionHeader` with Roman/numeric index tag, serif heading, fading ink hairline, subtitle, and trailing action.
- Added `ShioriQuoteCard` (`每日金句` pull-quote with Mincho `「」` brackets, tilted seal badge, attribution, and commentary note).
- Added `ShioriPersonaCard` (`群友画像` card with halo monogram, title badge, 24-hour rhythm sparkline, trait chips, and literary summary).
- Added `ShioriCallout` with 5 admonition types (`note`, `tip`, `important`, `warning`, `caution`) and smooth collapsible transitions.
- Added Shiki-inspired `ShioriCodeBlock` with chrome dots, filename/language badge, copy action, line numbers, highlighted lines, regex syntax coloring, and diff washes.
- Added `ShioriAudioCard` featuring a rotating vinyl disc, interactive 28-bar waveform scrubber, play/pause controls, and tabular timestamps.
- Added `ShioriCountdownBanner` with pulsing indicator, registration corner ticks, live `DotGothic16` countdown numerals, and italic footnote.

### Navigation & App Shell · 导航与应用框架
- Added `ShioriApp` (`WidgetsApp` shell wiring theming, selection styling, editing shortcuts, scroll behavior, `ShioriThemeCrossFade`, and `ShioriToastHost`) and `ShioriScaffold`.
- Added sticky frosted `ShioriAppBar` (with animated `昼/夜` theme toggle reporting tap coordinates), floating `ShioriNavigationDock`, desktop `ShioriSidebar`, and sliding `ShioriTabs`.

### Overlays & Command Palette · 浮层与命令面板
- Added `ShioriCommandPalette` (`⌘K`) with live fuzzy search, grouped sections, keyboard navigation, and keycap legend.
- Added `ShioriDialog`, caret-anchored `ShioriPopoverButton`, and `ShioriTooltip`.
- Added `ShioriToast`, `ShioriToastHost`, and `ShioriToastTone` floating frosted pill notifications with automatic `Overlay` fallback.

### Lists & Disclosure · 列表与折叠
- Added `ShioriListSection` / `ShioriListRow` (`ShioriListRowPosition`) inset grouped squircle lists with automatic inner-corner flattening and indented dividers.
- Added `ShioriCollapsible` editorial accordion cards with index badges, chevron rotation, and smooth height reveal.

### Data Visualization, Console & Feedback · 数据可视化、控制台与反馈
- Added `ShioriLineChart` with monotone cubic Hermite splines, gradient area fills, dashed gridlines, legend isolation, and pointer crosshair tooltips.
- Added `ShioriStatCard` with serif tabular values, trend delta pills, and inline sparklines.
- Added `ShioriProportionBar` with animated segment expansion and linked bar/legend hover emphasis.
- Added `ShioriPipelineTracker` (`ShioriPipelineStage`, `ShioriStageStatus`) console timeline with pulsing active nodes, duration/token pills, stage progress bars, and expandable log drawers.
- Added `ShioriSkeleton`, `ShioriLoading`, `ShioriProgressBar`, and `ShioriEmptyState`.
