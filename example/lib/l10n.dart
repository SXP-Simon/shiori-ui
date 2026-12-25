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
    AtelierPalettePreset.verdantSpring => isZh ? '青瓷' : 'Celadon',
    AtelierPalettePreset.irisSakura => isZh ? '月鸢' : 'Moonlit Iris',
    AtelierPalettePreset.lagoonCrystal => isZh ? '晴海' : 'Fjord Glass',
    AtelierPalettePreset.camelliaRose => isZh ? '山茶' : 'Cashmere Rose',
  };

  String description(bool isZh) => switch (this) {
    AtelierPalettePreset.verdantSpring =>
      isZh
          ? '雕塑感瓷白/炭灰基底，单一青瓷玉绿焦点与淡香槟金细线。'
          : 'Porcelain and charcoal grounds with one celadon focal accent and pale champagne hairlines.',
    AtelierPalettePreset.irisSakura =>
      isZh
          ? '微灰月色基底，单一月鸢紫蓝焦点与克制金属细边。'
          : 'Hushed slate and porcelain grounds spotlighting moonlit iris violet.',
    AtelierPalettePreset.lagoonCrystal =>
      isZh
          ? '清透海湾岩灰基底，单一晴海青蓝玻璃折射焦点。'
          : 'Quiet harbor stone grounds accented by a single fjord glass cyan hue.',
    AtelierPalettePreset.camelliaRose =>
      isZh
          ? '温润矿石基底，单一山茶玫瑰焦点与淡香槟点缀。'
          : 'Warm mineral stone grounds illuminated by one cashmere rose accent.',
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
      isZh ? '克制而优雅的现代编辑式 UI 工坊' : 'Minimalist Neo-Nouveau Editorial UI';
  String get sidebarBrandTitle => isZh ? '栞工坊' : 'Shiori';
  String get sidebarBrandSub =>
      isZh ? '现代新艺术设计系统 · v0.1' : 'Editorial UI System · v0.1';
  String get sectionPavilions => isZh ? '温室展馆' : 'Pavilions';
  String get sectionAtelier => isZh ? '典藏与法则' : 'Atelier & Laws';
  String get paletteHeading => isZh ? '单一焦点色' : 'Focal Pigment';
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
      isZh ? '启用蚀刻琉璃与微光画布着色器' : 'Enable etched glass & ambient canvas shaders';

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
      isZh ? '细线新月星轮与单色鸢尾版画' : 'Fine-line crescent astrolabe & iris engraving';
  String get artMoonBadge => isZh ? '版画 · 壹' : 'Plate I';
  String get artMoonBody => isZh
      ? '以极细单色墨线勾勒星轮弧度与新月，仅以一层半透明主焦点晕染鸢尾花瓣，诠释克制的博物版画之美。'
      : 'Hairline ink geometry frames a slender crescent above a delicate iris study washed in a single translucent accent.';

  String get artDragonflyTitle => isZh ? '晴海蜻蜓花窗' : 'Crystal Dragonfly';
  String get artDragonflySub =>
      isZh ? '建筑几何窗棂与细线蜻蜓版画' : 'Architectural rose window & dragonfly etching';
  String get artDragonflyBadge => isZh ? '版画 · 贰' : 'Plate II';
  String get artDragonflyBody => isZh
      ? '借由细密直线与同心弧线构筑静谧窗棂，透明双翼点染淡泊主色微光，悬停于涟漪之上。'
      : 'Concentric hairline mullions and calm water rules support an etched dragonfly tinted with a whisper of focal pigment.';

  String get artPanacheTitle => isZh ? '羽笔手稿工坊' : 'Panache Scriptorium';
  String get artPanacheSub =>
      isZh ? '致敬 SXP-Simon/Panache 手稿美学' : 'Homage to SXP-Simon/Panache';
  String get artPanacheBadge => isZh ? '版画 · 叁' : 'Plate III';
  String get artPanacheBody => isZh
      ? '双层细边手稿页搭配极简墨瓶与羽笔铜版画线描，以大量留白承载东西方排印的呼吸感。'
      : 'A double-hairline folio, minimalist inkwell, and fine-nibbed quill engraving celebrating generous negative space.';

  // Manifesto Drop Cap Copy
  String get manifestoInitial => isZh ? '克' : 'R';
  String get manifestoText => isZh
      ? '制而优雅，方显简约而不简单。栞工坊（Shiori UI）遵循 85 / 12 / 3 色彩纪律：85% 雕塑感瓷白与炭灰留白，12% 单一通透主焦点色，3% 淡香槟金属细线。组件库完全构筑于 Flutter widgets 层之上，零 Material、零 Cupertino 依赖，以 Playfair Display × 霞鹜新致宋 与 Cormorant Garamond × 朱雀仿宋 双层典雅字体，为东西方排印打造安静而具雕塑感的数字画廊。'
      : 'estraint gives ornament its quiet power. Shiori UI honors the 85 / 12 / 3 discipline: 85% sculpted alabaster or charcoal neutrals, 12% one cohesive luminous focal pigment, and 3% pale brushed champagne hairlines. Built purely on Flutter widgets with zero Material or Cupertino dependencies, pairing Playfair Display × LXGW Neo ZhiSong and Cormorant Garamond × Zhuque Fangsong in a serene modern gallery.';

  // Common Labels
  String get replayHint =>
      isZh ? '点击任意纹章重播茎蔓生长动画' : 'Tap any glyph to replay stem growth';
  String get glyphCountPrefix => isZh ? '枚纹章' : 'glyphs';
  String get noGlyphMatch => isZh ? '未寻得相符纹章' : 'No matching glyphs';
  String get noGlyphMatchSub =>
      isZh ? '请尝试清空筛选词或切换分类。' : 'Try clearing the query or switching category.';
  String get clearFilter => isZh ? '重置筛选' : 'Reset Filter';
}
