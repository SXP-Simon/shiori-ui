import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

/// Four curated Neo-Nouveau color palettes available inside the conservatory.
enum AtelierPalettePreset {
  verdantSpring,
  irisSakura,
  lagoonCrystal,
  camelliaRose,
}

extension AtelierPalettePresetX on AtelierPalettePreset {
  ShioriColorScheme scheme(Brightness brightness) => switch (this) {
    AtelierPalettePreset.verdantSpring => ShioriColorScheme.verdantSpring(
      brightness: brightness,
    ),
    AtelierPalettePreset.irisSakura => ShioriColorScheme.irisSakura(
      brightness: brightness,
    ),
    AtelierPalettePreset.lagoonCrystal => ShioriColorScheme.lagoonCrystal(
      brightness: brightness,
    ),
    AtelierPalettePreset.camelliaRose => ShioriColorScheme.camelliaRose(
      brightness: brightness,
    ),
  };

  Color swatchPrimary(Brightness brightness) => scheme(brightness).primary;

  Color swatchAccent(Brightness brightness) => scheme(brightness).wisteria;

  String label(bool isZh) => switch (this) {
    AtelierPalettePreset.verdantSpring => isZh ? '清露新芽' : 'Verdant Spring',
    AtelierPalettePreset.irisSakura => isZh ? '星夜鸢尾' : 'Iris & Sakura',
    AtelierPalettePreset.lagoonCrystal => isZh ? '琉璃晴海' : 'Lagoon Crystal',
    AtelierPalettePreset.camelliaRose => isZh ? '朝露山茶' : 'Camellia Rosé',
  };

  String description(bool isZh) => switch (this) {
    AtelierPalettePreset.verdantSpring =>
      isZh
          ? '雪白画布与清脆翡翠新芽，点缀鸢尾紫微光。'
          : 'Crisp snow-alabaster canvas with spring jade and iris accents.',
    AtelierPalettePreset.irisSakura =>
      isZh
          ? '晨雾微紫配星夜鸢尾与绯樱柔粉。'
          : 'Luminous iris violet paired with sakura pink over mist slate.',
    AtelierPalettePreset.lagoonCrystal =>
      isZh
          ? '清透晴海青与天蓝琉璃辉光，宛若日光水波。'
          : 'Clear lagoon cyan and sky-glow crystal glass inspired by water.',
    AtelierPalettePreset.camelliaRose =>
      isZh
          ? '朝露山茶玫红与兰花紫交织的明净花瓣画卷。'
          : 'Dew-fresh camellia rose and orchid violet over petal snow.',
  };
}

/// Bilingual Chinese-first copy table for L'Atelier Shiori.
class AtelierStrings {
  const AtelierStrings({required this.isZh});

  final bool isZh;

  String t(String zh, String en) => isZh ? zh : en;

  // Shell & Chrome
  String get appTitle => isZh ? '栞 · L\'Atelier Shiori' : 'L\'Atelier Shiori · 栞';
  String get appTitleCompact => isZh ? '栞工坊' : 'L\'Atelier';
  String get appSubtitle =>
      isZh ? '新艺术晨雾 UI 温室展厅' : 'Modern Neo-Nouveau UI Conservatory';
  String get sidebarBrandTitle => isZh ? '栞工坊' : 'Shiori';
  String get sidebarBrandSub =>
      isZh ? '新艺术设计系统 · v0.1' : 'Neo-Nouveau UI · v0.1';
  String get sectionPavilions => isZh ? '温室展馆' : 'Pavilions';
  String get sectionAtelier => isZh ? '典藏与法则' : 'Atelier & Laws';
  String get paletteHeading => isZh ? '琉璃色板' : 'Palettes';
  String get daylight => isZh ? '日光' : 'Day';
  String get moonlight => isZh ? '月夜' : 'Night';
  String get toggleModeTooltip =>
      isZh ? '切换日光 / 月夜温室' : 'Toggle Daylight / Moonlight';
  String get toggleLangLabel => isZh ? 'EN' : '中文';
  String get toggleLangTooltip =>
      isZh ? 'Switch to English' : '切换为中文';
  String get densityLabel => isZh ? '繁饰密度' : 'Ornament Density';
  String get densitySubtle => isZh ? '清简' : 'Subtle';
  String get densityBalanced => isZh ? '雅致' : 'Balanced';
  String get densityOpulent => isZh ? '繁华' : 'Opulent';
  String get shadersToggle => isZh ? '着色器光晕' : 'GLSL Shaders';
  String get shadersHint =>
      isZh ? '启用清透琉璃与晨雾画卷着色器' : 'Enable Favrile glass & mist-canvas shaders';

  // Pavilion Navigation Items
  List<String> get pavilionLabels => isZh
      ? const <String>[
          '新艺术序厅',
          '藤蔓交互控件',
          '画框与纹章',
          '手稿与数据',
          '浮层与律动',
          '花园法则',
        ]
      : const <String>[
          'Grand Salon',
          'Controls',
          'Cards & Glyphs',
          'Scriptorium',
          'Overlays',
          'Garden Laws',
        ];

  List<String> get dockLabels => isZh
      ? const <String>['序厅', '控件', '纹章', '工坊', '浮层', '法则']
      : const <String>['Salon', 'Inputs', 'Glyphs', 'Data', 'Motion', 'Laws'];

  String categoryLabel(String category) => switch (category) {
    'all' => isZh ? '全部' : 'All',
    'navigation' => isZh ? '导向' : 'Navigation',
    'botanical' => isZh ? '草木' : 'Botanical',
    'atelier' => isZh ? '工坊' : 'Atelier',
    'celestial' => isZh ? '星月' : 'Celestial',
    'action' => isZh ? '器物' : 'Action',
    'status' => isZh ? '徽记' : 'Status',
    _ => category,
  };

  // Artwork titles
  String get artMoonTitle => isZh ? '月光鸢尾' : 'La Lune & Iris';
  String get artMoonSub =>
      isZh ? '新月星轮与樱粉鸢尾习作' : 'Luminous crescent halo & sakura iris study';
  String get artMoonBadge => isZh ? '典藏 · 壹' : 'Plate I';
  String get artMoonBody => isZh
      ? '以珠光马赛克星轮托起清亮弯月，鸢尾紫与绯樱花瓣随丝滑弧线在晨雾天幕中轻盈舒展。'
      : 'A pearlescent mosaic halo cradles a bright crescent above jewel iris and sakura blooms drifting through luminous mist.';

  String get artDragonflyTitle => isZh ? '晴海蜻蜓花窗' : 'Crystal Dragonfly';
  String get artDragonflySub =>
      isZh ? '清透晴海琉璃与莲芦水岸' : 'Iridescent aqua glass over sunlit lotus reeds';
  String get artDragonflyBadge => isZh ? '典藏 · 贰' : 'Plate II';
  String get artDragonflyBody => isZh
      ? '晴海青、薄荷翡翠与天蓝琉璃折射晨曦水波，透明双翼轻盈如露珠，停驻于拱形荷塘窗棂之上。'
      : 'Lagoon cyan, mint emerald, and sky-glow panes refract sunlit ripples beneath delicate crystal dragonfly wings.';

  String get artPanacheTitle => isZh ? '羽笔手稿工坊' : 'Panache Scriptorium';
  String get artPanacheSub =>
      isZh ? '致敬 SXP-Simon/Panache 手稿美学' : 'Homage to SXP-Simon/Panache';
  String get artPanacheBadge => isZh ? '典藏 · 叁' : 'Plate III';
  String get artPanacheBody => isZh
      ? '铺展雪白晨雾书页，翡翠琉璃墨水瓶旁斜倚白羽钢笔，清脆常春藤沿花押字边缘悄然蔓生。'
      : 'A crisp snow-canvas folio paired with an emerald glass inkwell, resting pearl quill, and fresh ivy flourishes.';

  // Manifesto Drop Cap Copy
  String get manifestoInitial => isZh ? '新' : 'A';
  String get manifestoText => isZh
      ? '艺术运动并非将装饰堆叠于冷硬骨架之上，而是令每一条边框如茎蔓般自然生发，令每一束光晕如清透琉璃般轻盈呼吸。栞工坊（Shiori UI）完全构筑于 Flutter widgets 层之上，零 Material、零 Cupertino 依赖，以雪白画布与鲜活宝石色调衬托 Playfair Display × 霞鹜新致宋 与 Cormorant Garamond × 朱雀仿宋 双层典雅字体，为东西方排印共筑一座明朗现代的数字植物温室。'
      : 'rt Nouveau never bolts ornament onto a rigid box — it grows structure out of living stems and lets luminous color breathe like sunlit stained glass. Shiori UI is crafted purely on Flutter widgets with zero Material or Cupertino dependencies, pairing fresh alabaster and jewel hues with Playfair Display × LXGW Neo ZhiSong and Cormorant Garamond × Zhuque Fangsong for bright, modern bilingual craft.';

  // Common Labels
  String get replayHint =>
      isZh ? '点击任意纹章重播茎蔓生长动画' : 'Tap any glyph to replay stem growth';
  String get glyphCountPrefix => isZh ? '枚纹章' : 'glyphs';
  String get noGlyphMatch => isZh ? '未寻得相符纹章' : 'No matching glyphs';
  String get noGlyphMatchSub =>
      isZh ? '请尝试清空筛选词或切换分类。' : 'Try clearing the query or switching category.';
  String get clearFilter => isZh ? '重置筛选' : 'Reset Filter';
}
