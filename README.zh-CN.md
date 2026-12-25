# Shiori UI（栞）

> *夹在 Flutter 书页间的一枚压花书签 —— 融合阿尔丰斯·慕夏（Alphonse Mucha）优雅曲线、虹彩晶玻棱镜与清朗中西文衬线排印的现代新艺术（Neo-Nouveau）组件库。*

[English](README.md) · **简体中文** · [设计哲学与工程手册](doc/DESIGN_PHILOSOPHY.md) · [更新日志](CHANGELOG.md) · [MIT 许可证](LICENSE)

---

**Shiori（栞，日文意为“书签”）** 以蜿蜒的正弦藤蔓、去黄铜化的纤细单／双线发丝边框（随 `ShioriOrnamentDensity` 自适应密度）、双层中西文衬线排印、虹彩晶玻着色器、通透极光丝绸画布以及克制优雅的植物动态，柔化冷峻僵硬的扁平矩形。所有组件均基于纯 `package:flutter/widgets.dart` 构建，**零 Material / Cupertino 依赖**。

### 美学融合与致敬

Shiori UI 融合了三脉美学与工程灵感，凝练成一套现代自洽的 Flutter 设计系统：

- **Modern Neo-Nouveau（现代新艺术 × 2026 清朗感）** — 慕夏海报式拱形构图与 `120px / 8px` 正弦藤蔓分隔线，融合霜白雪釉浅色画布、深海夜蓝暗色模式、明快通透的植物与晶体强调色、`32px` 柔和圆角卡片与 `48px` 克制发丝画框。
- **[`SXP-Simon/Panache`](https://github.com/SXP-Simon/Panache)** — 双叶椭圆徽章（`ShioriIconSeal`）、温润克制的纸墨质感与舒朗的书卷排版节奏。
- **架构灵感自 [`chen08209/prism_ui`](https://github.com/chen08209/prism_ui)** — 分层设计系统规范：自动递进的语义纸面层级（`ShioriSurfaceScope`）、通过对比度校验的种子配色生成、模块化纯 `widgets.dart` 导出桶以及着色器与降级绘制双轨管线。

> **净室声明（Clean-Room）：** `shiori_ui` 为 100% 原创的净室 **MIT 许可**实现，从零构建于 `package:flutter/widgets.dart`，未从 `prism_ui` 或其他外部组件库复制任何源码或专有资产。

---

## 核心亮点

- **双层中西文开源衬线排印** — 内置拉丁衬线与中文古典字体的跨语种双层配对：
  - `Playfair Display` × **霞鹜新致宋（`LXGW Neo ZhiSong`）** — 负责大标题、章节题头、追踪标签与朱砂栏题（Rubric）。
  - `Cormorant Garamond` × **朱雀仿宋（`Zhuque Fangsong`）** — 负责抒情副标题、长篇正文（`bodyLg`）与斜体图注。
- **5 套配色方案与双昼夜氛围** — 内置 4 套策展级预设及其现代表达别名 — `muchaGarden` / `verdantSpring`（清露新芽）、`twilightWisteria` / `irisSakura`（星夜鸢尾）、`tiffanyPeacock` / `lagoonCrystal`（琉璃晴海）、`autumnSarah` / `camelliaRose`（朝露山茶） — 以及 `ShioriColorScheme.fromSeed` 程序化配色引擎，均完整支持 **Snow Alabaster（霜白浅色）** 与 **Midnight Slate（深海夜蓝）** 双模式，并内置 **WCAG 2.1 `≥ 4.5:1`** HSL 明度二分对比度求解器（`shioriEnsureContrast`）。
- **2 支自定义 GLSL 片段着色器与程序化降级** — [`shaders/tiffany_glass.frag`](shaders/tiffany_glass.frag)（**虹彩晶玻棱镜着色器**：流体扭曲 Voronoi 晶面、珍珠／天蓝／玫瑰／薄荷薄膜虹彩、微光晶粒、悬停焦散与超细香槟珍珠接缝）与 [`shaders/gilded_parchment.frag`](shaders/gilded_parchment.frag)（**通透极光丝绸画布与夜光着色器**：对角双极光光球、丝绸微光颗粒与轻柔边缘景深）；着色器禁用或不可用时自动无缝切换为纯 `CustomPainter` 程序化绘制。
- **44 枚手绘双色植物与工坊矢量图标** — [`ShioriGlyphs`](lib/src/glyphs/glyphs.dart) 在 `24×24` 网格上雕琢了 44 枚编译期常量矢量图标，划分 `stem`（藤茎）、`petal`（花瓣）、`stamen`（金蕊）三重语义图层，支持 RTL 水平镜像及路径度量生长动画（`ShioriAnimatedGlyph`）。
- **10 大模块、35+ 核心纯 `widgets.dart` 组件** — 共导出 50 余项组件、边框、图元与命令式弹层接口，内置中英双语本地化文案（`ShioriLocalizations`）与减弱动态效果（Reduced Motion）无障碍适配。

---

## 安装与引入

`shiori_ui` 需要 **Dart `^3.10.0`** 与 **Flutter `>=3.40.0`**。

```yaml
dependencies:
  shiori_ui:
    git:
      url: https://github.com/SXP-Simon/shiori-ui.git
```

或引用本地仓库路径：

```yaml
dependencies:
  shiori_ui:
    path: ../shiori-ui
```

执行 `flutter pub get` 后，仅需导入统一入口桶文件即可使用全部能力：

```dart
import 'package:shiori_ui/shiori_ui.dart';
```

[`pubspec.yaml`](pubspec.yaml) 中声明的字体与 GLSL 着色器均通过 `packages/shiori_ui/...` 自动加载，无需嵌套 `MaterialApp` 或 `CupertinoApp`。

---

## 快速上手

```dart
import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() => runApp(const ShioriAtelierApp());

class ShioriAtelierApp extends StatelessWidget {
  const ShioriAtelierApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ShioriApp(
      title: '栞 · 新艺术工坊',
      theme: ShioriThemeData.muchaLight(),
      darkTheme: ShioriThemeData.muchaDark(),
      themeMode: ShioriThemeMode.system,
      locale: const Locale('zh', 'CN'),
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
        titleText: '栞 · Shiori UI',
        subtitle: '新艺术植物温室组件库',
        ornateCartouche: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Padding(
            padding: const EdgeInsets.all(ShioriSpacing.lg),
            child: ShioriCard(
              hoverable: true,
              header: const ShioriRubricLabel(label: '卷一 · 压花扉页'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const ShioriDropCap(
                    initial: '新',
                    text: '艺术的蜿蜒藤蔓、蒂芙尼花窗的流光虹彩，以及霞鹜新致宋与'
                        '朱雀仿宋的双层衬线墨韵，在此凝结为一套纯粹、宁静且富有'
                        '书卷气的 Flutter 组件体系。',
                  ),
                  const SizedBox(height: ShioriSpacing.lg),
                  const ShioriWaveDivider(blossom: true),
                  const SizedBox(height: ShioriSpacing.lg),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ShioriButton(
                      label: '步入植物温室',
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

> **小贴士：** 在 `ShioriApp` 子树内可随时通过 `ShioriBuildContext` 扩展读取令牌：`context.shioriColors`、`context.shioriText`、`context.shioriTheme`、`context.shioriL10n` 以及 `context.shioriSurfaceLevel`。

---

## 配色体系与纸面层级

### 策展配色预设与种子生成器

所有工厂均接受 `brightness: Brightness.light`（**霜白浅色 · Snow Alabaster**）或 `brightness: Brightness.dark`（**深海夜蓝 · Midnight Slate**）。现代表达别名（`verdantSpring`、`irisSakura`、`lagoonCrystal`、`camelliaRose`）直接委托至四套预设工厂。

| 工厂方法 · 现代别名 | 灵感意境 | 浅色（`Snow Alabaster`）主色票 | 深色（`Midnight Slate`）主色票 | `ink / bg` 对比度（浅 · 深） |
| :--- | :--- | :--- | :--- | :---: |
| `muchaGarden` · **`verdantSpring`** | 清露新芽：霜白画布、翡翠绿、蜂蜜金、鸢尾紫 | `#F6FAF8` 底 · `#10855D` 主 · `#E09119` 金 · `#7C5CFA` 鸢尾 | `#0A0E13` 底 · `#34D399` 主 · `#FBBF24` 金 · `#A78BFA` 月鸢 | `16.62:1` · `17.88:1` |
| `twilightWisteria` · **`irisSakura`** | 星夜鸢尾：明快鸢尾紫、樱花粉与星夜石板 | `#F7F7FC` 底 · `#6344F5` 主 · `#E5921A` 金 · `#D9388A` 樱粉 | `#0B0C14` 底 · `#9E86FF` 主 · `#FCD34D` 金 · `#F472B6` 樱粉 | `17.35:1` · `17.69:1` |
| `tiffanyPeacock` · **`lagoonCrystal`** | 琉璃晴海：晴海青、冰雾晴空与长春花紫 | `#F4F9FC` 底 · `#037B96` 主 · `#E09119` 金 · `#5B5BD6` 紫蓝 | `#090F16` 底 · `#38BDF8` 主 · `#FBBF24` 金 · `#818CF8` 紫蓝 | `16.20:1` · `17.76:1` |
| `autumnSarah` · **`camelliaRose`** | 朝露山茶：山茶玫红、兰紫与花瓣雪白 | `#FCF7F9` 底 · `#D92B5A` 主 · `#E58E1A` 金 · `#8B5CF6` 兰紫 | `#0E0B12` 底 · `#FB7185` 主 · `#FBBF6B` 金 · `#C084FC` 兰紫 | `17.21:1` · `17.96:1` |
| `ShioriColorScheme.fromSeed` | 由任意 `seedColor` 与可选 `floralAccent` 派生合规色板 | 支持 4 种 `ShioriPaletteStyle`：`botanical`、`illuminated`、`tintedVellum`、`monochromeInk` | 同上 4 种风格，自动提亮强调色与压深夜蓝底色 | 正文 / 辅墨 / 主色 / `on*` 强制 `≥ 4.5:1` |

> **已验证对比度摘要（WCAG 2.1）：** 四套预设的 `ink / surface` 均为 `17.18:1`–`18.53:1`（浅色）与 `16.34:1`–`16.82:1`（深色）；`inkMuted / bg` 为 `6.27:1`–`7.68:1`（浅色）与 `7.19:1`–`8.09:1`（深色）；`primary / surface` 均达 AA（浅色 `4.63:1`–`5.71:1`，深色 `6.31:1`–`9.28:1`）；`onPrimary`、`onGold`、`onWisteria` 全部高于 `4.63:1`。

```dart
final scheme = ShioriColorScheme.fromSeed(
  seedColor: const Color(0xFF10855D),
  floralAccent: const Color(0xFF7C5CFA),
  brightness: Brightness.light,
  style: ShioriPaletteStyle.illuminated,
);
```

### 嵌套纸面层级（`ShioriSurfaceLevel`）

`ShioriSurface` 会自动读取父级 `ShioriSurfaceScope` 并逐层递进，以清朗色阶与柔雾微光取代沉重阴影：

| 层级 | 语义令牌 | 浅色（`verdantSpring`） | 深色（`verdantSpring`） | 典型用途 |
| :--- | :--- | :---: | :---: | :--- |
| `ground` | `colors.background` | `#F6FAF8` | `#0A0E13` | 全屏极光丝绸或深海夜蓝底布（`ShioriScaffold`） |
| `vellum` | `colors.surface` | `#FFFFFF` | `#121820` | 主体卡片、分组列表、对话框表面 |
| `pavilion` | `colors.surfaceElevated` | `#FFFFFF` | `#19222D` | 抬升展陈面板、气泡菜单、分段控件选中滑块 |
| `alcove` | `colors.surfaceAlcove` | `#ECF3EF` | `#070A0E` | 内凹输入框井槽、分段控件底轨、嵌入边框 |
| `stained` | `colors.surfaceTranslucent` | `#FFFFFF` @ `80%` | `#121820` @ `78%` | 磨砂顶栏、悬浮胶囊底栏与透光晶玻浮层 |

---

## 双层中西文排印体系

[`ShioriTypography`](lib/src/theme/typography.dart) 刻意不在单个 `TextStyle` 上设置 `package:` 字段，而是为内置字体显式添加 `'packages/shiori_ui/'` 前缀，以防 Flutter 给系统后备字体名错误叠加包名前缀而破坏降级链。

| 语义角色（`ShioriTextRole`） | 首选西文字体 | 中文字体回退链 | 字号 / 字重 / 行高 | 字距 |
| :--- | :--- | :--- | :---: | :---: |
| `display` | `Playfair Display` | **霞鹜新致宋** → 朱雀仿宋 | `60` / `700` / `1.10` | `0.6` |
| `headingLg` | `Playfair Display` | **霞鹜新致宋** → 朱雀仿宋 | `48` / `700` / `1.15` | — |
| `heading` | `Playfair Display` | **霞鹜新致宋** → 朱雀仿宋 | `36` / `700` / `1.25` | — |
| `headingSm` | `Playfair Display` | **霞鹜新致宋** → 朱雀仿宋 | `28` / `700` / `1.28` | — |
| `subheading` | `Cormorant Garamond` | **朱雀仿宋** → 霞鹜新致宋 | `24` / `500` / `1.35` | — |
| `title` | `Playfair Display` | **霞鹜新致宋** → 朱雀仿宋 | `20` / `700` / `1.30` | — |
| `bodyLg` | `Cormorant Garamond` | **朱雀仿宋** → 霞鹜新致宋 | `18` / `400` / `1.75` | — |
| `body` | `Playfair Display` | **朱雀仿宋** → 霞鹜新致宋 | `16` / `400` / `1.80` | — |
| `bodySm` | `Playfair Display` | **朱雀仿宋** → 霞鹜新致宋 | `14` / `400` / `1.65` | — |
| `label` | `Playfair Display` | **霞鹜新致宋** → 朱雀仿宋 | `14` / `600` / `1.45` | `1.6` |
| `rubric` | `Playfair Display` | **霞鹜新致宋** → 朱雀仿宋 | `12` / `700` / `1.40` | `2.2` |
| `captionItalic` | `Cormorant Garamond` *(斜体)* | **朱雀仿宋** → 霞鹜新致宋 | `14` / `400` / `1.55` | — |

---

## 组件速查表（10 大模块）

所有模块均通过 [`lib/shiori_ui.dart`](lib/shiori_ui.dart) 统一导出。

| 模块 | 导出文件 | 导出组件、原语与辅助接口 | 说明 |
| :--- | :--- | :--- | :--- |
| **主题与令牌** | [`theme_barrel.dart`](lib/src/theme/theme_barrel.dart) | `ShioriTheme`, `ShioriAnimatedTheme`, `ShioriThemeData`, `ShioriThemeDataTween`, `ShioriColorScheme`, `ShioriPaletteStyle`, `ShioriGardenTokens`, `ShioriTypography`, `ShioriSpacing`, `ShioriRadius`, `ShioriShadows`, `ShioriMotion`, `BotanicalSpringCurve`, `ShioriSurface`, `ShioriSurfaceLevel`, `ShioriSurfaceScope`, `ShioriOrnamentDensity`, `ShioriLocalizations`, `ShioriLocalizationsScope`, `ShioriBuildContext`, `shioriContrastRatio`, `shioriEnsureContrast`, `shioriOnSolidColor` | 设计令牌、4 套策展预设 + 现代别名 + 种子配色、WCAG 对比度求解器、双层衬线排印、植物弹簧曲线、自动递进纸面层级与中英文案。 |
| **矢量图标** | [`glyphs_barrel.dart`](lib/src/glyphs/glyphs_barrel.dart) | `ShioriGlyphs`（44 枚）, `ShioriGlyph`, `ShioriGlyphIcon`, `ShioriAnimatedGlyph`, `ShioriGlyphPainter`, `ShioriGlyphLayerRole`, `ShioriGlyphSegment`, `ShioriGlyphCmd` | `24×24` 双色植物与工坊图标体系，含 `stem`/`petal`/`stamen` 三层语义与错落生长动画。 |
| **形状与着色器** | [`shapes_barrel.dart`](lib/src/shapes/shapes_barrel.dart) | `ShioriArchBorder`, `ShioriArchClipper`, `ShioriMuchaPosterBorder`, `ShioriWhiplashBorder`, `ShioriShaders`, `buildSinusoidalVinePath`, `buildNouveauLeafPath`, `buildBlossomPath`, `buildCornerVinePath`, `buildSecondaryCornerStemPath`, `buildArchClipPath`, `buildCatmullRomPath` | 慕夏拱门与海报边框、双线鞭线边框、解析型 Hermite-to-Bezier 正弦藤蔓及 Catmull-Rom 曲线工具、GLSL 缓存加载器。 |
| **装饰与排版** | [`ornaments_barrel.dart`](lib/src/ornaments/ornaments_barrel.dart) | `ShioriWaveDivider`, `ShioriCornerVine`, `ShioriCornerVineFrame`, `ShioriCornerPosition`, `ShioriMuchaFrame`, `ShioriArchFrame`, `ShioriMuchaHalo`, `ShioriTiffanyGlass`, `ShioriParchmentBackdrop`, `ShioriBlossomMark`, `ShioriIconSeal`, `ShioriText`, `ShioriTextRole`, `ShioriRubricLabel`, `ShioriDropCap` | 正弦花饰分隔线、四角藤蔓画框、慕夏海报与拱门相框、星象光环、虹彩晶玻棱镜面板、通透极光丝绸画布、潘纳什式双叶徽章、朱砂栏题与泥金下沉首字。 |
| **按钮与交互** | [`buttons_barrel.dart`](lib/src/buttons/buttons_barrel.dart) | `ShioriButton`, `ShioriButtonVariant`（6 种变体）, `ShioriButtonSize`（`sm`/`md`/`lg`）, `ShioriIconButton`, `ShioriFloatingSealButton`, `ShioriPressable`, `ShioriPressableState`, `ShioriSegmentedControl<T>`, `ShioriSegment<T>`, `ShioriConnectedButtonGroup`, `ShioriGroupAction` | 胶囊按钮（`primary`、`gilded`、`wisteria`、`sage`、`outline`、`ghost`）、火漆印浮标按钮、凹槽滑动分段选择器与纯交互封装。 |
| **表单输入** | [`inputs_barrel.dart`](lib/src/inputs/inputs_barrel.dart) | `ShioriTextField`, `ShioriSearchField`, `ShioriSwitch`, `ShioriCheckbox`, `ShioriRadio<T>`, `ShioriSlider` | 聚焦金光绽放输入框与搜索栏、72° 旋绽花朵开关、路径生长嫩叶复选框、同心花蕊单选与玫瑰结滑块。 |
| **卡片与折叠** | [`cards_barrel.dart`](lib/src/cards/cards_barrel.dart) | `ShioriCard`, `ShioriExhibitionCard`, `ShioriCollapsibleSection`, `ShioriAccordion`, `ShioriAccordionItem` | `32px` 攀藤圆角卡片、拱顶图幅展陈卡片（含飘带徽章）及柔和舒展的折叠面板与手风琴。 |
| **数据与编排** | [`data_barrel.dart`](lib/src/data/data_barrel.dart) | `ShioriListTile`, `ShioriGroupedList`, `ShioriChip`, `ShioriBadge`, `ShioriBadgeVariant`, `ShioriAvatar`, `ShioriTimeline`, `ShioriTimelineEntry`, `ShioriTimelineStatus`, `ShioriEmptyState`, `ShioriBotanicalChart`, `ShioriChartPoint`, `ShioriProportionBar`, `ShioriProportionSegment` | 徽章列表项、波浪分隔分组卡片、可筛选花瓣标签、嫩芽新项徽标、桂冠头像、连续藤茎时间轴、植物曲线面积图与比例条。 |
| **导航与框架** | [`navigation_barrel.dart`](lib/src/navigation/navigation_barrel.dart) | `ShioriApp`, `ShioriThemeMode`, `ShioriScaffold`, `ShioriAppBar`, `ShioriNavigationDock`, `ShioriNavItem`, `ShioriSidebar`, `ShioriSidebarItem`, `ShioriTabs`, `ShioriTabItem`, `ShioriTabView`, `ShioriBreadcrumb`, `ShioriBreadcrumbItem`, `ShioriScrollBehavior`, `ShioriVineScrollbar` | 纯 `WidgetsApp` 根容器、`840px` 响应式侧栏脚手架、波浪底边磨砂顶栏、悬浮胶囊底栏、鞭线曲线选项卡、面包屑与藤蔓滚动条。 |
| **浮层与反馈** | [`overlays_barrel.dart`](lib/src/overlays/overlays_barrel.dart) | `ShioriDialog`, `showShioriDialog`, `ShioriSheet`, `showShioriSheet`, `showShioriSideSheet`, `ShioriSideSheetSide`, `ShioriPopover<T>`, `showShioriPopover`, `ShioriContextMenu<T>`, `ShioriMenuItem<T>`, `ShioriToast`, `ShioriToastScope`, `ShioriBanner`, `ShioriFeedbackVariant`, `ShioriTooltip`, `ShioriVineProgress`, `ShioriRosetteSpinner`, `ShioriSkeleton` | 花冠模态框、可下滑关闭底部／侧边抽屉、`OverlayPortal` 菜单与气泡提示、轻提示与横幅、正弦藤蔓进度条、玫瑰旋转指示器与羊皮纸骨架屏。 |

### 44 枚 `ShioriGlyphs` 分类一览

| 分类 | 数量 | 图标名称 |
| :--- | :---: | :--- |
| `atelier`（工坊） | 10 | `peacockFeather`, `quill`, `inkwell`, `shioriBookmark`, `manuscriptScroll`, `waxSeal`, `palette`, `monocleSearch`, `conservatoryHome`, `calendarSundial` |
| `botanical`（植物，默认） | 9 | `lily`, `wisteria`, `ivyLeaf`, `blossomRosette`, `sprout`, `acorn`, `lotus`, `bellflower`, `heartLeaf` |
| `navigation`（导览） | 9 | `tendrilArrowRight`, `tendrilArrowLeft`, `tendrilArrowUp`, `tendrilArrowDown`, `chevronLeft`, `chevronRight`, `chevronDown`, `chevronUp`, `compassRose` |
| `action`（操作） | 7 | `crossedStemsClose`, `plusBud`, `minusStem`, `rosetteSettings`, `filterFunnel`, `copyLeaves`, `shareTendril` |
| `status`（状态） | 5 | `sproutCheck`, `eyeIris`, `locketLock`, `infoMedallion`, `warningThorn` |
| `celestial`（天象） | 4 | `sunburst`, `crescentMoon`, `starlight`, `sparkleDew` |

---

## 运行示例应用与测试套件

在仓库根目录执行静态检查与单元测试：

```bash
flutter pub get
flutter analyze
flutter test
```

若调整了视觉表现并需更新黄金测试图板（Golden Boards）：

```bash
flutter test --update-goldens
```

进入 `example/` 目录体验 **`L'Atelier Shiori`** 交互式展陈应用：

```bash
cd example
flutter pub get
flutter run
```

> **测试友好提示：** `ShioriTiffanyGlass` 默认 `animate: false`；当系统开启减弱动态效果时，`ShioriRosetteSpinner` 与 `ShioriSkeleton` 会自动停止持续 Ticker，确保测试中的 `pumpAndSettle()` 顺利收敛。

---

## 字体与许可证声明

- **组件库源码与着色器：** [MIT 许可证](LICENSE) — Copyright © 2026 SXP-Simon。
- **内置字体许可：**

| 字体名称 | 在 Shiori UI 中的职责 | 文件 | 许可协议 |
| :--- | :--- | :--- | :--- |
| **Playfair Display** | 大标题、章节题头、标签、栏题及默认拉丁正文字重 | `PlayfairDisplay-Regular.ttf`, `PlayfairDisplay-Italic.ttf` | [SIL Open Font License 1.1](assets/fonts/PlayfairDisplay-OFL.txt)（保留字体名：“Playfair Display”） |
| **Cormorant Garamond** | 副标题、`bodyLg` 抒情正文及斜体图注 | `CormorantGaramond-Regular.ttf`, `CormorantGaramond-Italic.ttf` | [SIL Open Font License 1.1](assets/fonts/CormorantGaramond-OFL.txt) |
| **朱雀仿宋（Zhuque Fangsong）** | 中文仿宋正文与抒情副题回退字体 | `ZhuqueFangsong-Regular.ttf` | [SIL Open Font License 1.1](assets/fonts/ZhuqueFangsong-OFL.txt) |
| **霞鹜新致宋（LXGW Neo ZhiSong）** | 中文高对比宋体标题与标签回退字体 | `LXGWNeoZhiSong.ttf` | [IPA Font License Agreement v1.0](assets/fonts/LXGWNeoZhiSong-LICENSE.md) |

---

*愿每一屏界面，皆如压花书页般温润长青。*
