# 栞 · Shiori UI

**融合和纸墨韵、文学排版与弹簧物理的现代 Flutter UI 组件库**  
*An artistic, editorial, and tactile Flutter UI component library blending Washi & Ink craft with fluid spring physics and continuous-curvature squircle geometry.*

[![MIT License](https://img.shields.io/badge/License-MIT-b83b3b?style=flat-square)](LICENSE)
[![Flutter 3.40+](https://img.shields.io/badge/Flutter-3.40%2B-24262a?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Zero Material Dependency](https://img.shields.io/badge/Material-Zero%20Dependency-185d39?style=flat-square)](#设计哲学与灵感来源--design-philosophy)
[![Web & Mobile Ready](https://img.shields.io/badge/Platform-Web%20%26%20Mobile-186db0?style=flat-square)](#运行交互示例与测试--showcase--tests)

---

> 「栞」（*Shiori*）意为夹在书页之间的纸签。它不喧哗，只在翻阅的停顿处留下一道温和的折痕。

`shiori_ui` 直接构建在 `package:flutter/widgets.dart` 与 `WidgetsApp` 之上，**零 Material 依赖**（除 Flutter SDK 外仅依赖 `collection`），通过原生的连续曲率超椭圆、和纸微粒肌理、CJK 友好的衬线文学排版，以及受物理弹簧驱动的微交互，为数字杂志、个人博客、桌面/Web 工具与 AI 控制台带来克制而有温度的手感。

---

## 设计哲学与灵感来源 · Design Philosophy

`shiori_ui` 的气质与交互架构源自三处灵感的交汇：

### 和纸墨韵 · *AstrBot Group Daily Analysis*
- **纸墨基调**：温润宣纸底色 `#FAFBF7` 与松烟墨文字 `#202124`，辅以柔和石色分隔线与一枚克制的朱砂印（Hanko Seal）作为视觉锚点。
- **插画与手势**：双贝塞尔有机毛笔下划线（`ShioriBrushUnderline`）、倾斜带环行星插画（`ShioriPlanetIllustration`）、可点击落下的燕尾书签缎带（`ShioriBookmarkRibbon`）与群友画像卡片（`ShioriPersonaCard`）。
- **叙事型控制台**：以时间轴脊柱串联阶段状态、耗时与 Token 胶囊、可展开日志抽屉的 `ShioriPipelineTracker`。

### 数字花园 · *HelianNuits*
- **文学排版**：基于 `Shippori Mincho B1` / `Noto Serif SC` 衬线标题、`LXGW WenKai Screen` / `Noto Sans SC` 正文、`JetBrains Mono` 等宽数据与 `DotGothic16` 像素倒计时数字的四轨排版体系。
- **编辑组件**：罗马数字章节标头（`ShioriSectionHeader`）、五种语义提示块（`note` / `tip` / `important` / `warning` / `caution`）、Shiki 风格代码与 Diff 卡片（`ShioriCodeBlock`）、旋转黑胶波形播放器（`ShioriAudioCard`）以及「日/时/分/秒」复古像素倒计时横幅（`ShioriCountdownBanner`）。
- **安静的效率工具**：支持模糊检索与键盘导航的 `⌘K` 命令面板（`ShioriCommandPalette`）和悬浮于底部的毛玻璃胶囊通知（`ShioriToast`）。

### 触觉物理 · *prism_ui*
- **原生连续曲率**：以纯原创 MIT 实现拥抱 Flutter 原生的 `RoundedSuperellipseBorder` 与 `ClipRSuperellipse`，杜绝生硬的圆角折线。
- **自适应层级纸面**：通过 `ShioriSurfaceLevel`（`page` → `card` → `block` → `inset`）与 `ShioriSurfaceScope` 自动向上递增；在暗色模式下，嵌套表面始终向亮处抬升，而非沉入更深的阴影。
- **物理弹簧微交互**：速度耦合面积守恒的液滴滑块分段器（`ShioriSegmentedControl`）、按压或拖动时拉伸为 `32×21` 高光透镜的开关（`ShioriSwitch`）、带方向斜切高光带的毛玻璃容器（`ShioriGlassSurface`），以及从昼夜按钮中心展开圆形虹膜擦除的 `ShioriThemeCrossFade`。

---

## 快速开始 · Quick Start

在 `pubspec.yaml` 中引入 `shiori_ui`（要求 Dart `^3.10.0` / Flutter `>=3.40.0`）：

```yaml
dependencies:
  shiori_ui: ^0.1.0
```

下面是一个完全不依赖 `MaterialApp` 的可运行入口，涵盖主题虹膜切换、`ShioriScaffold`、`ShioriAppBar`、带书签缎带的 `ShioriCard`、`ShioriButton` 以及悬浮胶囊通知 `ShioriToast.show`：

```dart
import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() => runApp(const ShioriExampleApp());

class ShioriExampleApp extends StatefulWidget {
  const ShioriExampleApp({super.key});

  @override
  State<ShioriExampleApp> createState() => _ShioriExampleAppState();
}

class _ShioriExampleAppState extends State<ShioriExampleApp> {
  Brightness _brightness = Brightness.light;
  Offset? _revealOrigin;

  void _toggleTheme(Offset globalPosition) {
    setState(() {
      _revealOrigin = globalPosition;
      _brightness = _brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ShioriApp(
      title: '栞 · Shiori UI',
      theme: ShioriThemeData.fromPreset(
        ShioriThemePreset.washi,
        brightness: _brightness,
      ),
      themeRevealOrigin: _revealOrigin,
      home: _EditorialHome(
        isDark: _brightness == Brightness.dark,
        onThemeToggle: _toggleTheme,
      ),
    );
  }
}

class _EditorialHome extends StatefulWidget {
  const _EditorialHome({
    required this.isDark,
    required this.onThemeToggle,
  });

  final bool isDark;
  final void Function(Offset globalPosition) onThemeToggle;

  @override
  State<_EditorialHome> createState() => _EditorialHomeState();
}

class _EditorialHomeState extends State<_EditorialHome> {
  int _navIndex = 0;
  bool _bookmarked = true;

  @override
  Widget build(BuildContext context) {
    return ShioriScaffold(
      dotGrid: true,
      appBar: ShioriAppBar(
        brand: Text('栞 · Shiori', style: context.shioriText.headlineSmall),
        items: const <ShioriNavItem>[
          ShioriNavItem(label: '随笔', icon: ShioriIcons.fileText),
          ShioriNavItem(label: '控件', icon: ShioriIcons.sliders),
          ShioriNavItem(label: '控制台', icon: ShioriIcons.terminal),
        ],
        selectedIndex: _navIndex,
        onItemSelected: (index) => setState(() => _navIndex = index),
        showThemeToggle: true,
        isDark: widget.isDark,
        onThemeToggle: widget.onThemeToggle,
      ),
      body: Builder(
        builder: (bodyContext) => SingleChildScrollView(
          padding: MediaQuery.paddingOf(bodyContext) + const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ShioriCard(
                showBookmark: true,
                bookmarked: _bookmarked,
                onBookmarkToggle: () =>
                    setState(() => _bookmarked = !_bookmarked),
                header: Text(
                  'I. 宣纸与墨韵 · Washi & Ink',
                  style: context.shioriText.headlineMedium,
                ),
                footer: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    ShioriButton(
                      label: '夹入书签',
                      variant: ShioriButtonVariant.editorial,
                      leadingIcon: ShioriIcons.bookmark,
                      onPressed: () {
                        ShioriToast.show(
                          context,
                          message: '已将本页夹入和纸书签 · Bookmarked',
                          tone: ShioriToastTone.success,
                          icon: ShioriIcons.bookmark,
                        );
                      },
                    ),
                  ],
                ),
                child: Text(
                  '在微暖的宣纸纹理与松烟墨色之上，用连续曲率超椭圆与弹簧物理'
                  '构建克制而有温度的阅读与交互体验。',
                  style: context.shioriText.bodyLarge,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

> **提示**：通过 `context.shiori`、`context.colors`、`context.shioriText`、`context.surfaceLevel` 与 `context.raisedSurfaceLevel` 可随时访问当前主题；即使组件脱离 `ShioriApp` 独立渲染，`ShioriTheme.of` 也会优雅回退到 `ShioriThemePreset.washi`。

---

## 主题预设与种子配色 · Presets & Seed Schemes

### 六套策展封面预设 · `ShioriThemePreset`

每套预设均独立精调了亮色与暗色两套完整的 30 项语义色板（通过 `ShioriColorScheme.fromPreset` 或 `ShioriThemeData.fromPreset` 载入）：

| 预设 · Preset | 名称 · Label | 气质题注 · Mood | 亮色纸面 / 主色 / 副色 | 暗色纸面 / 主色 / 副色 |
| :--- | :--- | :--- | :--- | :--- |
| `washi` | Washi 宣纸 | 温润宣纸与松烟墨色，点缀一枚朱砂印。 | `#FAFBF7` / `#24262A` / `#B83B3B` | `#161618` / `#E8E8ED` / `#E06C75` |
| `atri` | ATRI 海风 | 海风一样轻盈的蓝，和柔软的粉。把普通的一天，留在明亮的夏日里。 | `#EEF7FD` / `#186DB0` / `#E57A90` | `#0B131E` / `#63B3ED` / `#F497AA` |
| `himawari` | 向日葵之夜 | 没有太阳，有一点点星光，活着就足够了。 | `#FCF9F2` / `#C2852B` / `#3C5A78` | `#0C0E14` / `#E2B46D` / `#7C98B6` |
| `miku` | Miku 翠玉 | 清透青绿与淡薄荷纸面，保持数字杂志般的利落秩序。 | `#F3FAF9` / `#1E9E96` / `#D65C82` | `#0F1717` / `#4FD1C5` / `#F08CB0` |
| `scrapbook` | Scrapbook 手账 | 旧牛皮纸与暖棕墨迹，像夹着干花与票根的私人手账。 | `#F6F0E4` / `#B85D43` / `#5F7152` | `#1B1714` / `#E58E73` / `#A2BA8F` |
| `hack` | Hack 终端 | 克制的荧光绿与低噪纸面，向深夜命令行致意。 | `#F3F7F3` / `#15803D` / `#2563EB` | `#0A0E0B` / `#4ADE80` / `#60A5FA` |

### 四种种子取色模式 · `ShioriColorStyle`

使用 `ShioriColorScheme.fromSeed`（或 `ShioriThemeData.fromSeed`）可由任意 `seedColor` 生成均衡的明暗色板：

| 模式 · Style | 纸面与强调特征 · Surface & Accent Behavior |
| :--- | :--- |
| `editorial` | 克制的和纸低饱和中性纸面，仅以干净的种子色点亮强调元素（默认）。 |
| `tinted` | 背景、卡片与分隔线柔和吸收种子色相，形成统一的氛围浸染。 |
| `vivid` | 提升主色饱和度与柔和底色明亮度，强化视觉聚焦与活力。 |
| `monochrome` | 纯粹的无彩度灰阶层次，适合极简阅读与高密度信息界面。 |

---

## 组件总览 · Component Catalog

### 主题与基础 · Theme & Foundations

| API / 组件 | 说明 · Description |
| :--- | :--- |
| `ShioriThemePreset` / `ShioriColorStyle` / `ShioriColorScheme` | 六套封面预设、四种种子取色模式及完整语义色板（支持 `copyWith` 与 `lerp`）。 |
| `ShioriThemeData` / `ShioriTheme` / `ShioriBuildContext` | 主题配置对象、继承容器与 `context.colors` / `context.shioriText` 等快捷扩展。 |
| `ShioriSurfaceLevel` / `ShioriSurfaceScope` | `page` → `card` → `block` → `inset` 自动递进的层级表面作用域。 |
| `ShioriTypography` | CJK 友好的四轨排版系统：衬线展示/引文、人文无衬线正文、等宽代码、像素倒计时。 |
| `ShioriCorner` / `ShioriRadius` / `ShioriShape` / `ShioriShadows` | 连续曲率圆角标尺（`0`–`999`）、`RoundedSuperellipseBorder` 构造器与亮暗双调纸面阴影。 |
| `ShioriEasing` / `ShioriSprings` / `ArrivingSimulation` / `ShioriMotionScope` / `ShioriMotionContext` | 精选缓动曲线、`droplet`/`snappy`/`gentle`/`bouncy` 弹簧预设与全局减动效支持。 |

### 表面、毛玻璃与触觉物理 · Surfaces, Glass & Physics

| API / 组件 | 说明 · Description |
| :--- | :--- |
| `ShioriSurface` | 连续曲率超椭圆核心表面，自动传播 `ShioriSurfaceLevel` 并绘制细发丝边框与顶部高光缘。 |
| `ShioriCard` | 编辑纸卡，支持分隔 `header` / `footer`、可交互燕尾书签与点击墨韵按压反馈。 |
| `ShioriBookmarkRibbon` | 垂挂式「栞」燕尾书签缎带，带丝绸折光与切换时的弹簧下落动画。 |
| `ShioriGlassSurface` / `ShioriGlassScope` | 光学毛玻璃容器，配斜向斜切反光带；关闭 `ShioriGlassScope` 时自动优雅降级为不透明纸面。 |
| `ShioriPaperGrain` / `ShioriDotGrid` | 一次性缓存为 `96×96` `ui.Image` 的零 Ticker 和纸噪点肌理，以及手账点阵背景。 |
| `ShioriPressSurface` / `ShioriPressLook` | 触觉交互包装器：超椭圆裁切墨水涟漪、按压缩放、悬停提亮与独立外扩焦点环。 |
| `ShioriThemeCrossFade` | 通过 `RenderRepaintBoundary` 抓取旧帧快照，执行柔和叠化或从点击点扩散的圆形虹膜换肤。 |

### 矢量插画与图标 · Vector Art & Icons (39 Glyphs)

| API / 组件 | 说明 · Description |
| :--- | :--- |
| `ShioriStampBadge` | 刻纹朱砂印（Hanko Seal），含做旧双框边线与微弱印泥肌理。 |
| `ShioriBrushUnderline` / `ShioriBrushText` | 自动绘出的双贝塞尔有机毛笔下划线及其搭配的标题文字片段。 |
| `ShioriPlanetIllustration` | 倾斜带环行星插画，含轨道经纬线、漂浮卫星与四角星芒。 |
| `ShioriSparkles` | 错落闪烁的四角菱形星光与斜向手绘点缀簇。 |
| `ShioriSunflowerConstellation` | 致敬《夜晚的向日葵》的星图插画：新月光环、几何花瓣、斐波那契花盘与星轨连线。 |
| `ShioriIcon` / `ShioriIcons` | 纯代码 `24×24` 圆头描边矢量图标引擎，内置 **39 枚**常用编辑与界面字形（详见下方列表）。 |

<details>
<summary>查看全部 39 枚 <code>ShioriIcons</code> 图标字形</summary>

- **主题与编辑**：`sun`, `moon`, `bookmark`, `sparkle`, `planet`, `quote`, `fileText`, `palette`, `layers`, `clock`, `hash`
- **交互与导航**：`search`, `command`, `menu`, `grid`, `arrowUpRight`, `arrowRight`, `chevronDown`, `chevronRight`, `plus`, `minus`, `close`, `refresh`, `sliders`, `eye`, `user`
- **状态与反馈**：`check`, `copy`, `info`, `warning`, `flame`, `bulb`, `shieldAlert`
- **代码、媒体与数据**：`terminal`, `code`, `chart`, `play`, `pause`, `music`

</details>

### 触觉物理控件 · Controls

| API / 组件 | 说明 · Description |
| :--- | :--- |
| `ShioriButton` / `ShioriButtonVariant` / `ShioriButtonSize` | 支持 7 种变体（`primary` / `secondary` / `editorial` / `outline` / `ghost` / `destructive` / `glass`）与 3 档尺寸的弹簧按钮，含加载弧形旋转器。 |
| `ShioriIconButton` | 方形图标按钮，支持选中高亮态、数字角标与轻量悬停提示。 |
| `ShioriConnectedButtonGroup` / `ShioriConnectedButtonItem` | 连体超椭圆按钮组：内侧接缝收紧为 `6px`、外缘保持 `14px`，选中填充平滑过渡。 |
| `ShioriSegmentedControl` / `ShioriSegment` | 速度耦合弹簧分段器，液滴拇指在加速拖动时保持面积守恒拉伸并泛起镜面高光。 |
| `ShioriSwitch` | `52×30` 触觉液滴开关，按压或横滑时圆形滑块化作 `32×21` 半透明高光透镜并带回弹落位。 |
| `ShioriCheckbox` / `ShioriRadio` | 连续曲率复选框（`PathMetric` 路径描边勾选与三态横杠）及同心墨点单选框。 |
| `ShioriSlider` | 连续/离散滑块，支持刻度点、悬停/拖拽膨胀拇指与实时悬浮毛玻璃数值气泡。 |
| `ShioriChip` / `ShioriBadge` / `ShioriBadgeTone` / `ShioriKbd` | 胶囊标签、语义状态徽章/指示点，以及带 `1.5px` 立体下沿的快捷键帽。 |
| `ShioriTextField` / `ShioriSearchField` | 纯 `EditableText` 零 Material 输入框与搜索栏，含焦点光环、清除按钮与快捷键提示。 |

### 编辑与文学组件 · Editorial & Literary

| API / 组件 | 说明 · Description |
| :--- | :--- |
| `ShioriSectionHeader` | 杂志风章节分隔标头：衬线标题、罗马/数字序号、渐隐细墨线、副标题与右侧操作位。 |
| `ShioriQuoteCard` | 「每日金句」引文卡：大号明朝体「」角括号、倾斜朱砂印、出处署名与缩进评注。 |
| `ShioriPersonaCard` | 致敬 *AstrBot* 的「群友画像」名片：光环首字母徽记、称号徽章、24 小时发言节律折线、特质标签与文学评语。 |
| `ShioriCallout` / `ShioriCalloutType` | 5 种语义提示块（`note` / `tip` / `important` / `warning` / `caution`），含 3px 左侧色条与可折叠动画。 |
| `ShioriCodeBlock` | Shiki 风格代码与 Diff 卡片：弱化窗口圆点、文件名/语言徽章、复制反馈、行号、高亮行与正则语法着色。 |
| `ShioriAudioCard` | 极简音乐卡片：旋转黑胶唱片同心纹理、28 柱交互式波形进度条、播放/暂停与等宽时间戳（支持受控或独立演示模式）。 |
| `ShioriCountdownBanner` | 复古像素倒计时横幅：微脉冲状态灯、裁切角标、`DotGothic16` 等宽数字（`211日 06时 59分 54秒`）与斜体脚注。 |

### 导航与应用框架 · Navigation & App Shell

| API / 组件 | 说明 · Description |
| :--- | :--- |
| `ShioriApp` | 基于 `WidgetsApp` 的根容器，自动装配主题、排版、文本编辑快捷键、滚动行为、`ShioriThemeCrossFade` 与 `ShioriToastHost`。 |
| `ShioriScaffold` | 页面骨架，集成 `ShioriSurfaceLevel.page`、和纸噪点/点阵、粘性毛玻璃顶栏、桌面侧边栏与悬浮底栏。 |
| `ShioriAppBar` / `ShioriNavItem` | 粘性毛玻璃顶栏，内置旋转昼夜（`昼/夜`）切换按钮并回传全局坐标驱动圆形虹膜换肤。 |
| `ShioriNavigationDock` | 悬浮底部毛玻璃胶囊导航坞，配备弹簧滑动选中胶囊。 |
| `ShioriSidebar` / `ShioriSidebarSection` / `ShioriSidebarItem` | 清爽的桌面端编辑侧边栏导轨，左侧配有墨线选中指示条。 |
| `ShioriTabs` | 下划线或柔底胶囊标签栏，配备平滑滑动指示器。 |

### 浮层与命令面板 · Overlays & Command Palette

| API / 组件 | 说明 · Description |
| :--- | :--- |
| `ShioriCommandPalette` / `ShioriCommandItem` | `⌘K` 聚焦命令面板，支持实时模糊搜索、分组列表、全键盘导航与底部快捷键图例。 |
| `ShioriDialog` | 连续曲率超椭圆编辑对话框。 |
| `ShioriPopoverButton` / `ShioriPopoverItem` | 锚点气泡菜单，通过 `OverlayEntry` 绘制精准指向触发源的三角尖角。 |
| `ShioriTooltip` | 悬停或长按触发的精致悬浮提示胶囊。 |
| `ShioriToast` / `ShioriToastHost` / `ShioriToastHostState` / `ShioriToastTone` | 底部居中悬浮毛玻璃通知胶囊，支持 `success` / `info` / `warning` / `error` / `neutral` 五种语气及无 Host 时的 `Overlay` 自动降级。 |

### 列表与折叠 · Lists & Disclosure

| API / 组件 | 说明 · Description |
| :--- | :--- |
| `ShioriListSection` / `ShioriListRow` / `ShioriListRowPosition` | 内嵌分组超椭圆列表，自动压平子行内侧接缝圆角并插入缩进发丝分隔线。 |
| `ShioriCollapsible` | 编辑风手风琴折叠卡片，支持等宽索引徽章、箭头旋转与平滑高度展开。 |

### 数据可视化、控制台与反馈 · Data Visualization, Console & Feedback

| API / 组件 | 说明 · Description |
| :--- | :--- |
| `ShioriLineChart` / `ShioriChartSeries` / `ShioriChartValueFormatter` | 多序列单调三次 Hermite 样条折线图：柔渐变面积、虚线网格、入场扫掠动画、图例隔离与十字准星提示框。 |
| `ShioriStatCard` | KPI 指标卡片：静谧标签、图标徽章、衬线等宽大数字、趋势涨跌胶囊与内嵌平滑迷你走势图。 |
| `ShioriProportionBar` / `ShioriProportionSegment` | 多段圆角水平比例分布条，支持展开扫掠动画、条形与图例联动悬停高亮及等宽百分比。 |
| `ShioriPipelineTracker` / `ShioriPipelineStage` / `ShioriStageStatus` | *AstrBot* 风格控制台流水线追踪器：时间轴连线、脉冲进行中节点、耗时与 Token 胶囊、阶段进度条与可展开日志抽屉。 |
| `ShioriSkeleton` | 温润宣纸斜向扫光骨架屏，减动效模式下自动静止。 |
| `ShioriLoading` | 轨道墨弧不确定态加载器，附带环绕圆点与可选文学说明文字。 |
| `ShioriProgressBar` | 平滑圆角线性进度条，支持标题标签与等宽百分比读数。 |
| `ShioriEmptyState` | 以 `ShioriPlanetIllustration` 为视觉中心的编辑风空状态视图。 |

---

## 运行交互示例与测试 · Showcase & Tests

### 启动交互式画廊 · Interactive Showcase

```bash
cd example
flutter run -d chrome
```

### 运行测试套件 · Tests

```bash
flutter test
```

---

## 开源协议 · License

本项目采用 [MIT License](LICENSE) 开源，版权所有 © 2026 SXP-Simon。
