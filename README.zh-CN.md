# Shiori UI（栞）

> [Shiori（栞）](https://github.com/SXP-Simon/shiori) 的独立 Flutter 组件库。手机与桌面共用同一套主题和交互组件。

[English](README.md) · **简体中文** · [更新日志](CHANGELOG.md) · [MIT 许可证](LICENSE)

---

四套植物配色、书签字标和花枝线稿贯穿手机和桌面界面。组件库负责界面和交互，应用负责数据、播放和存储。

- 传入 `railHeader` 后，`NouveauAdaptiveShell` 支持底部悬浮栏、紧凑侧栏和宽屏侧栏。宽度达到 840 和 1100 逻辑像素时默认切换布局。
- `NouveauPosterLayout` 让海报列表和骨架屏共用间距、列数和标题高度。推荐卡片在手机上优先显示竖图，宽屏上优先显示横图。
- `PrismPress` 支持键盘激活和焦点提示。横向列表支持鼠标拖动，轮播支持方向键，系统启用减少动态效果后会跳过切换动画。
- **四套植物主题 + 曜石纯黑暗色模式**：内置 `celadon`（青瓷森林）、`iris`（紫藤鸢尾）、`coralRose`（珊瑚玫瑰）、`azure`（天青蓝），浅色柔和纸感底面，深色统一纯中性曜石黑（`#08080A`）与半透明烟熏黑卡片，并保持 `onPrimary` 对比度 `≥ 4.5:1`。
- **原版字体内置**：打包原版 `PlayfairDisplay`（可变体 + 斜体）与 `LXGWWenKai`（Regular + Medium），使用显式 `packages/shiori_ui/` 前缀声明，避免宿主应用 `fontFamilyFallback` 被错误改写。
- **零重型业务依赖**：仅依赖 `flutter` SDK，不包含 `dio`、`html`、`shared_preferences`、`media_kit`、`webview_flutter` 或 `wakelock_plus`。
- **兼容原命名**：保留 `buildNouveauTheme`、`NouveauPalette`、`NouveauColors`、`NouveauArchFrame`、`NouveauVineCard`、`NouveauVineButton`、`ShioriCrest`、`PrismGlassDock`、`PrismSegmentedPill`、`PrismGroupedCard`、`PrismListRow`、`AnimePosterCard`、`ResumeBackdropCard` 等原有类名，便于 `shiori` 后续低成本切换引入。

## 安装

环境要求：Dart `^3.10.0`、Flutter `>=3.40.0`。

```yaml
dependencies:
  shiori_ui:
    git:
      url: https://github.com/SXP-Simon/shiori-ui.git
      ref: main
```

或本地路径引用：

```yaml
dependencies:
  shiori_ui:
    path: ../shiori-ui
```

统一入口导入：

```dart
import 'package:shiori_ui/shiori_ui.dart';
```

## 快速上手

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

在组件内从 `context.nouveau` 读取当前主题。选中时用 `accentFill` 着色，`accentStroke` 描边，文字与图标使用 `accentInk`，按下时用 `accentHighlight`。叠在图片上时，使用不透明的 `scheme.primaryContainer` 保证可读。主题选择器中的每个 `NouveauBotanicalOrb` 用 `NouveauPalette.of(kind, brightness).swatchColor` 取色。

## 组件一览

- **主题与色板**：`BotanicalPalette`、`NouveauColors`、`NouveauPalette`、`NouveauMotion`、`NouveauThemeExtension`、`NouveauContextX`、`buildNouveauTheme`
- **装饰与品牌纹章**：`NouveauWaveDivider`、`NouveauArchFrame`、`NouveauVineCard`、`NouveauVineButton`、`ShioriCrest`、`ShioriCrestPainter`、`NouveauBotanicalOrb`、`ShioriWordmark`、`NouveauSprig`
- **Prism 基础原语**：`PrismPress`、`PrismGlassSurface`、`PrismGlassDock`、`NouveauGlassCircleButton`、`PillOption`、`PrismSegmentedPill`、`PrismGlyphBadge`、`PrismSectionHeader`、`PrismGroupedCard`、`PrismListRow`、`PlayingWaveBars`、`NouveauNetworkImage`
- **胶囊与日期栏**：`NouveauTokenPill`、`NouveauFactPill`、`NouveauSectionLinkPill`、`NouveauSelectablePill`、`NouveauDayPillItem`、`NouveauDayPillStrip`
- **导航与搜索筛选**：`NouveauAdaptiveShell`、`NouveauSearchBar`、`NouveauCapsuleIconButton`、`NouveauFilterCapsuleButton`、`NouveauGoldSpinActionButton`、`NouveauFilterOption`、`NouveauFilterGroupData`、`NouveauLabeledFilterRow`、`NouveauFilterPanel`
- **卡片、榜单与时间轴**：`NouveauPosterLayout`、`NouveauPosterCard`（别名 `AnimePosterCard`）、`NouveauAudioDualBadge`、`ResumeBackdropCard`（别名 `NouveauResumeCard`）、`NouveauHeroSlide`、`NouveauHeroSpotlightCarousel`、`RankMedallion`、`NouveauRankingRowCard`、`NouveauVineTimelineRow`
- **详情页组件**：`NouveauDetailHeroHeader`、`NouveauSeasonItem`、`NouveauSeasonStrip`、`NouveauExpandableText`、`NouveauEpisodeItem`、`NouveauEpisodePillGrid`
- **玻璃弹层与状态页**：`NouveauGlassBottomSheet`、`showNouveauGlassBottomSheet`、`NouveauEditorSurface`、`NouveauPillFieldSurface`、`NouveauSelectOption`、`NouveauSelectOptionTile`、`showNouveauSelectOptionSheet`、`NouveauCrestEmptyState`、`NouveauHomeSkeleton`、`NouveauPosterGridSkeleton`、`NouveauTimelineSkeleton`
- **剧场工作台与播放器 HUD**：`NouveauTheaterWorkbench`、`NouveauTheaterConsoleCard`、`NouveauTheaterConsoleRow`、`NouveauTheaterRoutePill`、`NouveauTheaterPrimaryPill`、`NouveauCinemaTopBar`、`NouveauCinemaSkipButton`、`NouveauCinemaSpeedPopupButton`、`NouveauCinemaSubtitleTrack`、`NouveauCinemaSubtitlePopupButton`、`NouveauCinemaNextButton`、`NouveauCinemaLoadingOverlay`、`NouveauCinemaRetryPill`

## 本地验证与示例预览

```bash
flutter pub get
flutter analyze
flutter test

cd example
flutter pub get
flutter analyze
flutter test
```
