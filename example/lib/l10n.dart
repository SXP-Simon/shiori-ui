import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

/// Four curated Art Nouveau color palettes available inside the conservatory.
enum AtelierPalettePreset {
  muchaGarden,
  twilightWisteria,
  tiffanyPeacock,
  autumnSarah,
}

extension AtelierPalettePresetX on AtelierPalettePreset {
  ShioriColorScheme scheme(Brightness brightness) => switch (this) {
    AtelierPalettePreset.muchaGarden => ShioriColorScheme.muchaGarden(
      brightness: brightness,
    ),
    AtelierPalettePreset.twilightWisteria =>
      ShioriColorScheme.twilightWisteria(brightness: brightness),
    AtelierPalettePreset.tiffanyPeacock => ShioriColorScheme.tiffanyPeacock(
      brightness: brightness,
    ),
    AtelierPalettePreset.autumnSarah => ShioriColorScheme.autumnSarah(
      brightness: brightness,
    ),
  };

  Color get swatchPrimary => switch (this) {
    AtelierPalettePreset.muchaGarden => ShioriGardenTokens.forest,
    AtelierPalettePreset.twilightWisteria => const Color(0xFF563B7E),
    AtelierPalettePreset.tiffanyPeacock => ShioriGardenTokens.peacockTeal,
    AtelierPalettePreset.autumnSarah => ShioriGardenTokens.sarahBurgundy,
  };

  Color get swatchGold => switch (this) {
    AtelierPalettePreset.muchaGarden => ShioriGardenTokens.gold,
    AtelierPalettePreset.twilightWisteria => ShioriGardenTokens.wisteria,
    AtelierPalettePreset.tiffanyPeacock => ShioriGardenTokens.favrileGold,
    AtelierPalettePreset.autumnSarah => ShioriGardenTokens.burnishedCopper,
  };

  String label(bool isZh) => switch (this) {
    AtelierPalettePreset.muchaGarden => isZh ? '穆夏花园' : 'Mucha Garden',
    AtelierPalettePreset.twilightWisteria =>
      isZh ? '暮色紫藤' : 'Twilight Wisteria',
    AtelierPalettePreset.tiffanyPeacock =>
      isZh ? '蒂芙尼孔雀' : 'Tiffany Peacock',
    AtelierPalettePreset.autumnSarah => isZh ? '金秋莎拉' : 'Autumn Sarah',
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
      isZh ? '新艺术运动植物学 UI 温室展厅' : 'Art Nouveau Botanical UI Conservatory';
  String get sidebarBrandTitle => isZh ? '栞工坊' : 'Shiori';
  String get sidebarBrandSub =>
      isZh ? '新艺术设计系统 · v0.1' : 'Art Nouveau UI · v0.1';
  String get sectionPavilions => isZh ? '温室展馆' : 'Pavilions';
  String get sectionAtelier => isZh ? '典藏与法则' : 'Atelier & Laws';
  String get paletteHeading => isZh ? '花窗色板' : 'Palettes';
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
      isZh ? '启用花窗玻璃与羊皮纸着色器' : 'Enable Favrile glass & parchment shaders';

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
      isZh ? '穆夏新月与紫藤星轮习作' : 'Crescent halo & cascading wisteria study';
  String get artMoonBadge => isZh ? '典藏 · 壹' : 'Plate I';
  String get artMoonBody => isZh
      ? '以柔和金箔马赛克星轮托起弯月，紫藤与鸢尾花瓣随长发般的藤蔓弧线垂落。'
      : 'A mosaic zodiac halo cradles a gilded crescent above layered wisteria irises and ribboned stems.';

  String get artDragonflyTitle => isZh ? '蒂芙尼蜻蜓花窗' : 'Tiffany Dragonfly';
  String get artDragonflySub =>
      isZh ? '虹彩铅条琉璃与莲芦水岸' : 'Favrile leaded glass over arched lotus reeds';
  String get artDragonflyBadge => isZh ? '典藏 · 贰' : 'Plate II';
  String get artDragonflyBody => isZh
      ? '孔雀青与琥珀金玻璃碎片折射晨光，双翼纤细如叶脉，停驻于拱形荷塘窗棂之上。'
      : 'Iridescent peacock-teal and amber panes cast morning caustics beneath veined dragonfly wings.';

  String get artPanacheTitle => isZh ? '羽笔手稿工坊' : 'Panache Scriptorium';
  String get artPanacheSub =>
      isZh ? '致敬 SXP-Simon/Panache 手稿美学' : 'Homage to SXP-Simon/Panache';
  String get artPanacheBadge => isZh ? '典藏 · 叁' : 'Plate III';
  String get artPanacheBody => isZh
      ? '铺展绵润羊皮纸书页，鎏金墨水瓶旁斜倚白羽钢笔，常春藤沿花押字边缘悄然蔓生。'
      : 'An illuminated folio paired with a gilded inkwell, resting quill, and trailing ivy flourishes.';

  // Manifesto Drop Cap Copy
  String get manifestoInitial => isZh ? '新' : 'A';
  String get manifestoText => isZh
      ? '艺术运动并非将装饰堆叠于冷硬骨架之上，而是令每一条边框如茎蔓般自然生发，令每一束光晕如教堂花窗般温柔透纸。栞工坊（Shiori UI）完全构筑于 Flutter widgets 层之上，零 Material、零 Cupertino 依赖，内嵌 Playfair Display × 霞鹜新致宋 与 Cormorant Garamond × 朱雀仿宋 双层典雅字体，为东方与西方排印共筑一座会呼吸的数字植物温室。'
      : 'rt Nouveau never bolts ornament onto a rigid box — it grows structure out of living stems and lets luminous color breathe like sunlit stained glass. Shiori UI is crafted purely on Flutter widgets with zero Material or Cupertino dependencies, pairing Playfair Display × LXGW Neo ZhiSong with Cormorant Garamond × Zhuque Fangsong for harmonious bilingual editorial craft.';

  // Common Labels
  String get replayHint =>
      isZh ? '点击任意纹章重播茎蔓生长动画' : 'Tap any glyph to replay stem growth';
  String get glyphCountPrefix => isZh ? '枚纹章' : 'glyphs';
  String get noGlyphMatch => isZh ? '未寻得相符纹章' : 'No matching glyphs';
  String get noGlyphMatchSub =>
      isZh ? '请尝试清空筛选词或切换分类。' : 'Try clearing the query or switching category.';
  String get clearFilter => isZh ? '重置筛选' : 'Reset Filter';
}
