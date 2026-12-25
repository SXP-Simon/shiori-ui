# Shiori UI（栞）

> 从 [`SXP-Simon/shiori`](https://github.com/SXP-Simon/shiori)（`main` @ `eb033f9`）完整提取的独立 Flutter UI 组件库，基本风格与审美**零改动**。

[English](README.md) · **简体中文** · [更新日志](CHANGELOG.md) · [MIT 许可证](LICENSE)

---

`shiori_ui` 将 `SXP-Simon/shiori` 中的所有主题色板、新艺术植物装饰、Prism 磨砂玻璃导航与控件、页面内联卡片、时间轴、详情头、选集网格、玻璃弹层、骨架屏/空状态以及剧场播放器壳层完整抽离并去业务化，形成可独立维护、零插件依赖的纯 UI 组件库。

- **原汁原味保留审美**：完整保留原版 Material 3 `ThemeData`、十六进制色值、透明度、圆角（`24` / `28` / `32` / `999`）、阴影、`BackdropFilter` 模糊值、`NouveauMotion` 曲线与所有 `CustomPainter` 贝塞尔路径。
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
      ref: feat/shiori-extracted-ui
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

## 组件一览

- **主题与色板**：`BotanicalPalette`、`NouveauColors`、`NouveauPalette`、`NouveauMotion`、`NouveauThemeExtension`、`NouveauContextX`、`buildNouveauTheme`
- **装饰与品牌纹章**：`NouveauWaveDivider`、`NouveauArchFrame`、`NouveauVineCard`、`NouveauVineButton`、`ShioriCrest`、`ShioriCrestPainter`、`NouveauBotanicalOrb`
- **Prism 基础原语**：`PrismPress`、`PrismGlassSurface`、`PrismGlassDock`、`NouveauGlassCircleButton`、`PillOption`、`PrismSegmentedPill`、`PrismGlyphBadge`、`PrismSectionHeader`、`PrismGroupedCard`、`PrismListRow`、`PlayingWaveBars`、`NouveauNetworkImage`
- **胶囊与日期栏**：`NouveauTokenPill`、`NouveauFactPill`、`NouveauSectionLinkPill`、`NouveauSelectablePill`、`NouveauDayPillItem`、`NouveauDayPillStrip`
- **导航与搜索筛选**：`NouveauAdaptiveShell`、`NouveauSearchBar`、`NouveauCapsuleIconButton`、`NouveauFilterCapsuleButton`、`NouveauGoldSpinActionButton`、`NouveauFilterOption`、`NouveauFilterGroupData`、`NouveauLabeledFilterRow`、`NouveauFilterPanel`
- **卡片、榜单与时间轴**：`NouveauPosterCard`（别名 `AnimePosterCard`）、`NouveauAudioDualBadge`、`ResumeBackdropCard`（别名 `NouveauResumeCard`）、`NouveauHeroSlide`、`NouveauHeroSpotlightCarousel`、`RankMedallion`、`NouveauRankingRowCard`、`NouveauVineTimelineRow`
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
