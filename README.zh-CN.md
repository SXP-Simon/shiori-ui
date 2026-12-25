# Shiori UI（栞）

> *夹在 Flutter 书页间的一枚压花书签 —— 融合阿尔丰斯·慕夏（Alphonse Mucha）比例美学、轻柔蚀刻二向色晶玻与克制中西文衬线排印的静谧新艺术（Quiet Neo-Nouveau）组件库。*

[English](README.md) · **简体中文** · [设计哲学与工程手册](doc/DESIGN_PHILOSOPHY.md) · [更新日志](CHANGELOG.md) · [MIT 许可证](LICENSE)

---

**Shiori（栞，日文意为“书签”）** 以低饱和 **85 / 12 / 3** 色彩秩序（`85%` 宁静中性画布、`12%` 层级纸面与发丝线、`3%` 单一焦点主色）与默认 `ShioriOrnamentDensity.subtle` 为准则，借助极细正弦发丝分隔线、画廊留白双线相框、瓷感雕塑控件、双层中西文衬线排印与蚀刻建筑晶玻着色器，为现代界面注入温润呼吸感。所有组件均基于纯 `package:flutter/widgets.dart` 构建，**零 Material / Cupertino 依赖**。

### 美学融合与致敬

Shiori UI 融合了三脉美学与工程灵感，凝练成一套克制自洽的 Flutter 设计系统：

- **Quiet Neo-Nouveau（新艺术 × 2026 极简留白）** — 慕夏拱门比例与极轻 `120px / 2.2px` 正弦发丝分隔线，融合素白瓷面浅色画布、深曜石板暗色模式、**85 / 12 / 3** 焦点纪律、`28px` 圆角卡片与 `32px` 画廊衬纸（passe-partout）边框。
- **[`SXP-Simon/Panache`](https://github.com/SXP-Simon/Panache)** — 双线椭圆浮雕徽章（`ShioriIconSeal`）、温润克制的纸墨质感与舒朗的书卷排版节奏。
- **架构灵感自 [`chen08209/prism_ui`](https://github.com/chen08209/prism_ui)** — 分层设计系统规范：自动递进的语义纸面层级（`ShioriSurfaceScope`）、通过对比度校验的种子配色生成、模块化纯 `widgets.dart` 导出桶以及着色器与降级绘制双轨管线。

> **净室声明（Clean-Room）：** `shiori_ui` 为 100% 原创的净室 **MIT 许可**实现，从零构建于 `package:flutter/widgets.dart`，未从 `prism_ui` 或其他外部组件库复制任何源码或专有资产。

---

## 核心亮点

- **85 / 12 / 3 色彩纪律与默认 `ShioriOrnamentDensity.subtle`** — 宁静中性底布占 `85%`，层级表面与 `1px` 低透明度发丝线占 `12%`，单一焦点主色与拉丝香槟金点缀仅占 `3%`。繁复角饰与双线框架仅在显式切换至 `ShioriOrnamentDensity.balanced` 或 `opulent` 时显现。
- **双层中西文开源衬线排印** — 内置拉丁衬线与中文古典字体的跨语种双层配对：
  - `Playfair Display` × **霞鹜新致宋（`LXGW Neo ZhiSong`）** — 负责大标题、章节题头、追踪标签与栏题（Rubric）。
  - `Cormorant Garamond` × **朱雀仿宋（`Zhuque Fangsong`）** — 负责抒情副标题、长篇正文（`bodyLg`）与斜体图注。
- **5 套配色方案与双昼夜氛围** — 内置 4 套策展级预设及其别名 — `muchaGarden` / `verdantSpring`（**青瓷 · Celadon**）、`twilightWisteria` / `irisSakura`（**月鸢 · Moonlit Iris**）、`tiffanyPeacock` / `lagoonCrystal`（**晴海 · Fjord Glass**）、`autumnSarah` / `camelliaRose`（**山茶 · Cashmere Rose**） — 以及 `ShioriColorScheme.fromSeed` 程序化配色引擎，完整支持 **瓷白浅色（Porcelain Daylight）** 与 **曜石暗色（Obsidian Slate）** 双模式，并内置 **WCAG 2.1 `≥ 4.5:1`** HSL 明度二分对比度求解器（`shioriEnsureContrast`）。
- **2 支自定义 GLSL 片段着色器与程序化降级** — [`shaders/tiffany_glass.frag`](shaders/tiffany_glass.frag)（**轻柔蚀刻二向色建筑晶玻着色器**：大尺度宁静 Voronoi 玻璃切面、严控于 `12%` 内的色调漂移、低饱和薄膜二向色光泽、柔和悬停焦散与 `~0.6px` 半透明镜面发丝接缝）与 [`shaders/gilded_parchment.frag`](shaders/gilded_parchment.frag)（**静谧建筑舞台顶光画布着色器**：居中顶部椭圆柔光、极微谐波雾晕、几乎不可见的丝绸微粒与防色带抖动）；着色器禁用或不可用时自动切换为纯 `CustomPainter` 程序化绘制。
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
      title: '栞 · 静谧新艺术工坊',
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
        subtitle: '静谧新艺术组件库',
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
                    text: '艺术的克制曲线、轻柔蚀刻的二向色晶玻，以及霞鹜新致宋与'
                        '朱雀仿宋的双层衬线墨韵，在此凝结为一套纯粹、宁静且富有'
                        '留白秩序的 Flutter 组件体系。',
                  ),
                  const SizedBox(height: ShioriSpacing.lg),
                  const ShioriWaveDivider(blossom: true),
                  const SizedBox(height: ShioriSpacing.lg),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ShioriButton(
                      label: '步入画廊',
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

> **小贴士：** 在 `ShioriApp` 子树内可随时通过 `ShioriBuildContext` 扩展读取令牌：`context.shioriColors`、`context.shioriText`、`context.shioriTheme`、`context.shioriL10n` 以及 `context.shioriSurfaceLevel`。`ShioriThemeData.muchaLight()` 与 `muchaDark()` 均默认启用 `ShioriOrnamentDensity.subtle`。

---

## 配色体系与纸面层级

### 策展配色预设与种子生成器

所有工厂均接受 `brightness: Brightness.light`（**瓷白浅色 · Porcelain Daylight**）或 `brightness: Brightness.dark`（**曜石暗色 · Obsidian Slate**）。别名（`verdantSpring`、`irisSakura`、`lagoonCrystal`、`camelliaRose`）直接委托至四套预设工厂。

| 工厂方法 · 别名 | 画廊名称与意境 | 浅色（`Porcelain`）主色票 | 深色（`Obsidian Slate`）主色票 | `ink / bg` 对比度（浅 · 深） |
| :--- | :--- | :--- | :--- | :---: |
| `muchaGarden` · **`verdantSpring`** | **青瓷 · Celadon** — 素白画廊底、青瓷焦点、拉丝香槟与雾石蓝 | `#F7F8F7` 底 · `#166E52` 主 · `#B59263` 金 · `#52728C` 雾蓝 | `#0E1110` 底 · `#4AE3B5` 主 · `#D8C3A5` 金 · `#88B3C8` 雾蓝 | `16.73:1` · `17.30:1` |
| `twilightWisteria` · **`irisSakura`** | **月鸢 · Moonlit Iris** — 深曜夜幕、焦点鸢尾紫聚光与香槟沙 | `#F7F7FA` 底 · `#584CE6` 主 · `#B89872` 金 · `#6C62C9` 鸢尾 | `#0E0F15` 底 · `#9B8CFF` 主 · `#DAC5A6` 金 · `#C2BAFF` 月鸢 | `17.08:1` · `17.40:1` |
| `tiffanyPeacock` · **`lagoonCrystal`** | **晴海 · Fjord Glass** — 港湾薄雾、峡湾青与柔和钢蓝 | `#F6F8FA` 底 · `#0D728C` 主 · `#B89A72` 金 · `#4E6E9E` 钢蓝 | `#0D1116` 底 · `#52C7F2` 主 · `#D8C4A4` 金 · `#8DB2E8` 晴蓝 | `16.78:1` · `17.29:1` |
| `autumnSarah` · **`camelliaRose`** | **山茶 · Cashmere Rose** — 暖矿石白、山茶玫红与香槟砂 | `#F9F7F8` 底 · `#B83B59` 主 · `#BC9670` 金 · `#8F5B72` 灰紫 | `#110F12` 底 · `#F0829B` 主 · `#E0C7A8` 金 · `#CCA3B5` 藕粉 | `16.88:1` · `17.19:1` |
| `ShioriColorScheme.fromSeed` | 由任意 `seedColor` 与可选 `floralAccent` 派生 85/12/3 合规色板 | 支持 4 种 `ShioriPaletteStyle`：`botanical`、`illuminated`、`tintedVellum`、`monochromeInk` | 同上 4 种风格，自动提亮焦点强调色与压深曜石底色 | 正文 / 辅墨 / 主色 / `on*` 强制 `≥ 4.5:1` |

> **已验证对比度摘要（WCAG 2.1）：** 以下数值直接由 [`lib/src/theme/color_scheme.dart`](lib/src/theme/color_scheme.dart) 计算得出：四套预设的 `ink / surface` 为 `17.81:1`–`18.27:1`（浅色）与 `15.97:1`–`16.15:1`（深色）；`inkMuted / bg` 为 `5.89:1`–`6.72:1`（浅色）与 `7.07:1`–`7.43:1`（深色）；`primary / surface` 全部优于 AA（浅色 `5.51:1`–`6.20:1`，深色 `6.39:1`–`10.85:1`）；`onPrimary`、`onGold`、`onWisteria` 全部高于 `4.97:1`（浅色）与 `6.98:1`（深色）；`onLeaf / leaf` 高于 `4.56:1`（浅色）与 `7.34:1`（深色）。

```dart
final scheme = ShioriColorScheme.fromSeed(
  seedColor: const Color(0xFF166E52),
  floralAccent: const Color(0xFF52728C),
  brightness: Brightness.light,
  style: ShioriPaletteStyle.botanical,
);
```

### 嵌套纸面层级（`ShioriSurfaceLevel`）

`ShioriSurface` 会自动读取父级 `ShioriSurfaceScope` 并逐层递进，以清朗色阶与柔雾微光取代沉重阴影：

| 层级 | 语义令牌 | 浅色（`verdantSpring`） | 深色（`irisSakura` · 月鸢） | 典型用途 |
| :--- | :--- | :---: | :---: | :--- |
| `ground` | `colors.background` | `#F7F8F7` | `#0E0F15` | 全屏顶光画布或曜石底布（`ShioriScaffold`） |
| `vellum` | `colors.surface` | `#FFFFFF` | `#161821` | 主体卡片、分组列表、对话框表面 |
| `pavilion` | `colors.surfaceElevated` | `#FFFFFF` | `#1E212E` | 抬升展陈面板、气泡菜单、分段控件选中滑块 |
| `alcove` | `colors.surfaceAlcove` | `#EFF2F0` | `#0A0B10` | 内凹输入框井槽、分段控件底轨、嵌入边框 |
| `stained` | `colors.surfaceTranslucent` | `#FFFFFF` @ `84%` | `#161821` @ `82%` | 磨砂顶栏、悬浮胶囊底栏与透光晶玻浮层 |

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
| **主题与令牌** | [`theme_barrel.dart`](lib/src/theme/theme_barrel.dart) | `ShioriTheme`, `ShioriAnimatedTheme`, `ShioriThemeData`, `ShioriThemeDataTween`, `ShioriColorScheme`, `ShioriPaletteStyle`, `ShioriGardenTokens`, `ShioriTypography`, `ShioriSpacing`, `ShioriRadius`, `ShioriShadows`, `ShioriMotion`, `BotanicalSpringCurve`, `ShioriSurface`, `ShioriSurfaceLevel`, `ShioriSurfaceScope`, `ShioriOrnamentDensity`, `ShioriLocalizations`, `ShioriLocalizationsScope`, `ShioriBuildContext`, `shioriContrastRatio`, `shioriEnsureContrast`, `shioriOnSolidColor` | 设计令牌、4 套 85/12/3 预设 + 种子配色、WCAG 对比度求解器、双层衬线排印、植物弹簧曲线、默认 `subtle` 密度、自动递进纸面层级与中英文案。 |
| **矢量图标** | [`glyphs_barrel.dart`](lib/src/glyphs/glyphs_barrel.dart) | `ShioriGlyphs`（44 枚）, `ShioriGlyph`, `ShioriGlyphIcon`, `ShioriAnimatedGlyph`, `ShioriGlyphPainter`, `ShioriGlyphLayerRole`, `ShioriGlyphSegment`, `ShioriGlyphCmd` | `24×24` 双色植物与工坊图标体系，含 `stem`/`petal`/`stamen` 三层语义与错落生长动画。 |
| **形状与着色器** | [`shapes_barrel.dart`](lib/src/shapes/shapes_barrel.dart) | `ShioriArchBorder`, `ShioriArchClipper`, `ShioriMuchaPosterBorder`, `ShioriWhiplashBorder`, `ShioriShaders`, `buildSinusoidalVinePath`, `buildNouveauLeafPath`, `buildBlossomPath`, `buildCornerVinePath`, `buildSecondaryCornerStemPath`, `buildArchClipPath`, `buildCatmullRomPath` | 慕夏拱门与海报边框、双线鞭线边框、解析型 Hermite-to-Bezier 正弦藤蔓及 Catmull-Rom 曲线工具、GLSL 缓存加载器。 |
| **装饰与排版** | [`ornaments_barrel.dart`](lib/src/ornaments/ornaments_barrel.dart) | `ShioriWaveDivider`, `ShioriCornerVine`, `ShioriCornerVineFrame`, `ShioriCornerPosition`, `ShioriMuchaFrame`, `ShioriArchFrame`, `ShioriMuchaHalo`, `ShioriTiffanyGlass`, `ShioriParchmentBackdrop`, `ShioriBlossomMark`, `ShioriIconSeal`, `ShioriText`, `ShioriTextRole`, `ShioriRubricLabel`, `ShioriDropCap` | `2.2px` 轻柔菱星发丝分隔线、`32px` 画廊衬纸相框、断弧星象光环、轻柔蚀刻二向色晶玻面板、居中顶光画布、双椭圆浮雕徽章、直线栏题与泥金下沉首字。 |
| **按钮与交互** | [`buttons_barrel.dart`](lib/src/buttons/buttons_barrel.dart) | `ShioriButton`, `ShioriButtonVariant`（6 种变体）, `ShioriButtonSize`（`sm`/`md`/`lg`）, `ShioriIconButton`, `ShioriFloatingSealButton`, `ShioriPressable`, `ShioriPressableState`, `ShioriSegmentedControl<T>`, `ShioriSegment<T>`, `ShioriConnectedButtonGroup`, `ShioriGroupAction` | 顶部高光渐变胶囊按钮（`primary`、`gilded`、`wisteria`、`sage`、`outline`、`ghost`）、浮雕印章按钮、凹槽滑动分段选择器与纯交互封装。 |
| **表单输入** | [`inputs_barrel.dart`](lib/src/inputs/inputs_barrel.dart) | `ShioriTextField`, `ShioriSearchField`, `ShioriSwitch`, `ShioriCheckbox`, `ShioriRadio<T>`, `ShioriSlider` | 聚焦高亮发丝框输入与搜索栏、`48×28` 瓷白滑块开关、`20×20` `6.5px` 超椭圆手写对勾复选框、同心圆点单选与 `5px` 胶囊轨 `20px` 瓷白滑块。 |
| **卡片与折叠** | [`cards_barrel.dart`](lib/src/cards/cards_barrel.dart) | `ShioriCard`, `ShioriExhibitionCard`, `ShioriCollapsibleSection`, `ShioriAccordion`, `ShioriAccordionItem` | 克制 `28px` 圆角发丝卡片（`showVine` 与 `cornerOrnaments` 默认 `false`）、拱顶图幅展陈卡片及柔和舒展的折叠面板与手风琴。 |
| **数据与编排** | [`data_barrel.dart`](lib/src/data/data_barrel.dart) | `ShioriListTile`, `ShioriGroupedList`, `ShioriChip`, `ShioriBadge`, `ShioriBadgeVariant`, `ShioriAvatar`, `ShioriTimeline`, `ShioriTimelineEntry`, `ShioriTimelineStatus`, `ShioriEmptyState`, `ShioriBotanicalChart`, `ShioriChartPoint`, `ShioriProportionBar`, `ShioriProportionSegment` | 徽章列表项、简洁分组卡片、克制标签与徽标、发丝描边头像、简洁时间轴、Catmull-Rom 植物曲线图、比例条与极简空状态。 |
| **导航与框架** | [`navigation_barrel.dart`](lib/src/navigation/navigation_barrel.dart) | `ShioriApp`, `ShioriThemeMode`, `ShioriScaffold`, `ShioriAppBar`, `ShioriNavigationDock`, `ShioriNavItem`, `ShioriSidebar`, `ShioriSidebarItem`, `ShioriTabs`, `ShioriTabItem`, `ShioriTabView`, `ShioriBreadcrumb`, `ShioriBreadcrumbItem`, `ShioriScrollBehavior`, `ShioriVineScrollbar` | 纯 `WidgetsApp` 根容器、`840px` 响应式侧栏脚手架、`1px` 直线底边磨砂顶栏（`ornateCartouche` 与 `showWaveBorder` 默认 `false`）、悬浮胶囊底栏、发光竖条侧栏、直线基线选项卡与藤蔓滚动条。 |
| **浮层与反馈** | [`overlays_barrel.dart`](lib/src/overlays/overlays_barrel.dart) | `ShioriDialog`, `showShioriDialog`, `ShioriSheet`, `showShioriSheet`, `showShioriSideSheet`, `ShioriSideSheetSide`, `ShioriPopover<T>`, `showShioriPopover`, `ShioriContextMenu<T>`, `ShioriMenuItem<T>`, `ShioriToast`, `ShioriToastScope`, `ShioriBanner`, `ShioriFeedbackVariant`, `ShioriTooltip`, `ShioriVineProgress`, `ShioriRosetteSpinner`, `ShioriSkeleton` | 静谧模态框、可下滑关闭底部／侧边抽屉、`OverlayPortal` 菜单与气泡提示、轻提示与 `18px` 单线横幅、`6px` 胶囊进度条（含 `8px` 领航光珠）、双弧旋转指示器与骨架屏。 |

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
