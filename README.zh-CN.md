# Shiori UI（栞）

> [Shiori（栞）](https://github.com/umbrae-lab/shiori) 的独立 Flutter 组件库。手机与桌面共用同一套主题和交互组件。

[English](README.md) · **简体中文** · [更新日志](CHANGELOG.md) · [MIT 许可证](LICENSE)

---

**开发入口** · [工作约定](AGENTS.md) · [组件开发规范](doc/components.zh-CN.md) · [离线示例](example/lib/main.dart) · [全部导出](lib/shiori_ui.dart)

在示例首页打开“组件体验”，可切换语言、四套色板、明暗、大字号与密度。点击右上方组件图标查找常用控件，试用忙碌和禁用状态、错误重试、带撤销的提示、排序与刷新，展开“查看用法”选取示例代码。列表、书签和播放进度均在本机模拟。

手写字标、植物线稿和半透明选中态随四套主题变化。宿主应用负责导航、数据、播放和存储。

- `NouveauAdaptiveShell` 根据窗口宽度切换悬浮导航栏、紧凑侧栏和宽屏侧栏。
- `NouveauPosterLayout` 让海报网格和加载占位保持对齐，推荐区根据布局选择竖图或横图。
- 通过 `NouveauPosterCard.onSecondaryAction` 统一处理长按、右键、菜单键、Shift+F10 和读屏操作。回调返回弹层的 Future，防止重复打开。
- 保存期间给分段选项传 `enabled: false`。可粘贴的令牌用 `NouveauTextField(sensitive: true)`，请求关闭纠错、自动填充和输入法学习。Android 的可见文本保留普通键盘。遮罩由 `obscureText` 单独控制。
- 组件支持键盘聚焦、鼠标拖动和系统减少动态效果设置。
- 控件的默认标签和提示跟随宿主的 Flutter 语言设置。中文环境使用简体中文，其他环境默认使用英文。调用方传入的文字会原样保留。
- 组件库内置 Playfair Display 和基于霞鹜文楷轻便版制作的 [Shiori Text](assets/fonts/README.md)，运行时只依赖 Flutter SDK。

## 安装

支持的开发环境见 [pubspec.yaml](pubspec.yaml)。

在宿主 Flutter 项目根目录执行下面的命令。安装时读取主干当前提交，并把完整哈希写入依赖声明。检查并提交宿主的 `pubspec.yaml` 与 `pubspec.lock`。

```sh
repo=https://github.com/umbrae-lab/shiori-ui.git
rev=$(git ls-remote --exit-code "$repo" refs/heads/main | cut -f1)
test -n "$rev" && flutter pub add "shiori_ui@{git: {url: $repo, ref: '$rev'}}"
```

本地联调时，在宿主未跟踪的 `pubspec_overrides.yaml` 中使用下列内容。联调结束后恢复原有配置，再用锁定的远程版本验证。

```yaml
dependency_overrides:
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
    labels: const ['首页', '放送表', '探索', '书签匣'],
    pages: pages,
  ),
);
```

在组件内从 `context.nouveau` 读取当前主题。选中时用 `accentFill` 着色，`accentStroke` 描边，文字与图标使用 `accentInk`，按下时用 `accentHighlight`。叠在图片上时，使用不透明的 `scheme.primaryContainer` 保证可读。主题选择器中的每个 `NouveauBotanicalOrb` 用 `NouveauPalette.of(kind, brightness).swatchColor` 取色。

## 空列表与重试

把 `NouveauCrestEmptyState.sliver` 放在纵向 `CustomScrollView` 的末尾。徽记、标题、说明、主操作和可选的 `footer` 会在页头下方的剩余空间里整体居中。空间不足时整页一起滚动。打开示例的**书签匣 → 空态与骨架 → 预览加载失败**，点按重试或下拉即可返回。

```dart
Widget emptyShelf(BuildContext context, Widget header, VoidCallback browse) {
  return CustomScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    slivers: [
      SliverToBoxAdapter(child: header),
      NouveauCrestEmptyState.sliver(
        title: '暂无追番收藏',
        subtitle: '在番剧详情页点击书签按钮即可加入',
        actionLabel: '前往探索',
        onAction: browse,
        bottomPadding: NouveauAdaptiveShell.bottomInsetOf(context),
      ),
    ],
  );
}
```

在导航壳内的页面读取底部遮挡高度，返回值已包含浮动底栏和剩余安全区。外层已经避让时，保留 sliver 的默认值 `bottomPadding: 0`。普通列表和网格可用 `NouveauAdaptiveShell.scrollPaddingOf(context)`，在遮挡高度之上再留 24 逻辑像素。

自定义提示栏用 `NouveauSliverRemainingSpace(child: notice)`。卡片或固定高度面板内用普通构造 `NouveauCrestEmptyState`。它沿用原有的 96 逻辑像素底部预留，卡片已有留白时传 `bottomPadding: 0`。

## 组件一览

| 需求 | 常用入口 |
| --- | --- |
| **页面与操作** | `NouveauPage`、`NouveauAppBar`、`NouveauButton`、`NouveauButtonVariant`、`NouveauIconButton`、`NouveauMenu`、`NouveauMenuItem`、`NouveauTooltip`、`NouveauBadge`、`NouveauLicensePage` |
| **主题与密度** | `NouveauMetrics`、`NouveauTypography`、`NouveauControlSize`、`buildNouveauTheme`、`nouveauSystemBars`、`nouveauPageTransitions` |
| **输入与表单** | `NouveauTextField`、`NouveauFieldStyle`、`NouveauDropdown`、`NouveauSelectableText`、`NouveauSelectionArea`、`NouveauTextRole`、`NouveauFormMessage`、`NouveauSlider` |
| **卡片与列表** | `NouveauCard`、`NouveauListTile`、`NouveauExpansionTile`、`NouveauCheckboxTile`、`NouveauSwitch`、`NouveauSwitchTile`、`NouveauChip`、`NouveauDivider`、`NouveauReorderableList`、`NouveauReorderableRow` |
| **导航与操作栏** | `NouveauTabs`、`NouveauHeadingBar`、`NouveauActionButtons`、`NouveauScrollStrip`、`NouveauSelectPill`、`NouveauOptionPicker`、`NouveauRefreshIndicator` |
| **反馈与对话框** | `NouveauProgressBar`、`NouveauSpinner`、`NouveauToast`、`showNouveauToast`、`dismissNouveauToast`、`NouveauDialog`、`showNouveauConfirmation`、`showNouveauMessage`、`NouveauChoiceCard` |
| **品牌与分享** | `ShioriBookmark`、`ShioriLaunchScreen`、`NouveauBrandIcon`、`NouveauShareContent`、`NouveauSharePanel`、`NouveauSharePreview`、`NouveauShareDialog`、`NouveauShareCard`、`NouveauMatrixCode` |
| **收藏与目录** | `NouveauHistoryCard`、`NouveauPosterSpotlight`、`NouveauDownloadPanel`、`NouveauDownloadTile`、`NouveauDownloadCard`、`NouveauDownloadRow`、`NouveauReleaseNotes` |
| **个人主页与讨论** | `NouveauAvatar`、`NouveauProfileHeader`、`NouveauIdentityCard`、`NouveauPostCard`、`NouveauThreadFeed`、`NouveauActivityCalendar`、`NouveauDistributionRow`、`NouveauStatusLegend`、`NouveauScoreHistogram`、`NouveauCompositionMeter`、`NouveauCompositionRing`、`NouveauMascotMood`、`NouveauBookmarkMascot`、`NouveauVitalityRow`、`NouveauTasteMap`、`NouveauTasteTagChip`、`NouveauTasteStrip`、`NouveauTastePersonaCard`、`NouveauTasteGuideBanner`、`NouveauTasteShareCard`、`NouveauCastRail`、`NouveauCreditCard` |
| **播放与字幕** | `NouveauCinemaTransport`、`NouveauCinemaSeekBar`、`NouveauCinemaPositionIndicator`、`NouveauCinemaPlayPauseButton`、`NouveauCinemaFullscreenButton`、`NouveauCinemaCaption`、`NouveauCinemaCaptionEditor`、`NouveauCinemaShortcutEditor` |

- **主题与色板**：`BotanicalPalette`、`NouveauColors`、`NouveauPalette`、`NouveauMotion`、`NouveauThemeExtension`、`NouveauContextX`、`buildNouveauTheme`
- **装饰与品牌纹章**：`NouveauWaveDivider`、`NouveauArchFrame`、`NouveauVineCard`、`NouveauVineButton`、`ShioriCrest`、`ShioriCrestPainter`、`NouveauBotanicalOrb`、`ShioriWordmark`、`NouveauSprig`
- **Prism 基础原语**：`PrismPress`、`PrismGlassSurface`、`PrismGlassDock`、`NouveauGlassCircleButton`、`PillOption`、`PrismSegmentedPill`、`PrismGlyphBadge`、`PrismSectionHeader`、`PrismGroupedCard`、`PrismListRow`、`PlayingWaveBars`、`NouveauNetworkImage`、`NouveauNetworkImageScope`
- **胶囊与日期栏**：`NouveauTokenPill`、`NouveauFactPill`、`NouveauSectionLinkPill`、`NouveauSelectablePill`、`NouveauDayPillItem`、`NouveauDayPillStrip`
- **导航与搜索筛选**：`NouveauAdaptiveShell`、`NouveauSearchBar`、`NouveauCapsuleIconButton`、`NouveauFilterCapsuleButton`、`NouveauGoldSpinActionButton`、`NouveauFilterOption`、`NouveauFilterGroupData`、`NouveauLabeledFilterRow`、`NouveauFilterPanel`
- **卡片、榜单与时间轴**：`NouveauPosterLayout`、`NouveauPosterCard`（别名 `AnimePosterCard`）、`NouveauAudioDualBadge`、`ResumeBackdropCard`（别名 `NouveauResumeCard`）、`NouveauHeroSlide`、`NouveauHeroSpotlightCarousel`、`RankMedallion`、`NouveauRankingRowCard`、`NouveauVineTimelineRow`
- **详情页组件**：`NouveauDetailHeroHeader`、`NouveauSeasonItem`、`NouveauSeasonStrip`、`NouveauExpandableText`、`NouveauEpisodeItem`、`NouveauEpisodePillGrid`
- **玻璃弹层与状态页**：`NouveauGlassBottomSheet`、`showNouveauGlassBottomSheet`、`NouveauEditorSurface`、`NouveauPillFieldSurface`、`NouveauSelectOption`、`NouveauSelectOptionTile`、`showNouveauSelectOptionSheet`、`NouveauCrestEmptyState`、`NouveauSliverRemainingSpace`、`NouveauHomeSkeleton`、`NouveauPosterGridSkeleton`、`NouveauTimelineSkeleton`
- **剧场工作台与播放器 HUD**：`NouveauTheaterWorkbench`、`NouveauTheaterConsoleCard`、`NouveauTheaterConsoleRow`、`NouveauTheaterRoutePill`、`NouveauTheaterPrimaryPill`、`NouveauCinemaTopBar`、`NouveauCinemaSkipButton`、`NouveauCinemaSpeedPopupButton`、`NouveauCinemaSubtitleTrack`、`NouveauCinemaSubtitlePopupButton`、`NouveauCinemaNextButton`、`NouveauCinemaLoadingOverlay`、`NouveauCinemaRetryPill`、`NouveauCinemaSeekHud`

在导航器外包裹 `NouveauNetworkImageScope`，可以按域名定制图片加载方式。其余图片直接返回原来的提供者。缩略图、备用图片和 Hero 转场共用这一设置。

横滑调节进度时，向 `NouveauCinemaSeekHud` 传入起点、实际目标时间和总时长，即可显示前进或后退的秒数。上滑准备取消时设为 `cancelling`，松手后可用 `committed` 短暂保留落点。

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
