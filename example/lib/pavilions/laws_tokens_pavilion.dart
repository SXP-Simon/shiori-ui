import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

import '../l10n.dart';
import '../widgets/atelier_helpers.dart';

/// 6. 花园法则与字体色板 · Laws of the Garden
class LawsTokensPavilion extends StatefulWidget {
  const LawsTokensPavilion({
    super.key,
    required this.strings,
    required this.density,
    required this.onDensityChanged,
    required this.enableShaders,
    required this.onEnableShadersChanged,
    required this.onNavigate,
  });

  final AtelierStrings strings;
  final ShioriOrnamentDensity density;
  final ValueChanged<ShioriOrnamentDensity> onDensityChanged;
  final bool enableShaders;
  final ValueChanged<bool> onEnableShadersChanged;
  final ValueChanged<int> onNavigate;

  @override
  State<LawsTokensPavilion> createState() => _LawsTokensPavilionState();
}

class _LawsTokensPavilionState extends State<LawsTokensPavilion> {
  int _selectedLawTab = 0;

  @override
  Widget build(BuildContext context) {
    final AtelierStrings s = widget.strings;
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;

    final List<({String name, Color color, Color compareAgainst, String compareLabel})> swatches =
        <({String name, Color color, Color compareAgainst, String compareLabel})>[
          (name: s.t('主焦点色 Primary', 'Primary'), color: colors.primary, compareAgainst: colors.onPrimary, compareLabel: 'onPrimary'),
          (name: s.t('淡香槟金 Champagne', 'Champagne'), color: colors.gold, compareAgainst: colors.onGold, compareLabel: 'onGold'),
          (
            name: colors.isDark
                ? s.t('炭灰画底 Background', 'Background')
                : s.t('瓷白画底 Background', 'Background'),
            color: colors.background,
            compareAgainst: colors.ink,
            compareLabel: 'ink',
          ),
          (
            name: colors.isDark
                ? s.t('深石雕塑层 Surface', 'Surface')
                : s.t('纯白画纸 Surface', 'Surface'),
            color: colors.surface,
            compareAgainst: colors.ink,
            compareLabel: 'ink',
          ),
          (name: s.t('谐调副色 Wisteria', 'Secondary'), color: colors.wisteria, compareAgainst: colors.onWisteria, compareLabel: 'onWisteria'),
          (name: s.t('草木辅色 Leaf', 'Leaf'), color: colors.leaf, compareAgainst: colors.onLeaf, compareLabel: 'onLeaf'),
          (name: s.t('新芽强调 SpringBud', 'SpringBud'), color: colors.springBud, compareAgainst: shioriOnSolidColor(colors.springBud), compareLabel: 'ink'),
          (name: s.t('警示玫红 Error', 'Error'), color: colors.error, compareAgainst: colors.onError, compareLabel: 'onError'),
        ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final bool isCompact = width < 600.0;

        return SingleChildScrollView(
          padding: atelierPagePadding(context, width),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: ShioriSpacing.pageMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AtelierPavilionHeader(
                    rubric: s.t('第六展馆 · LAWS OF THE GARDEN', 'PAVILION VI · GARDEN LAWS'),
                    title: s.t('花园法则与字体色板', 'Laws of the Garden'),
                    subtitle: s.t(
                      '实时对比度测量色板、双层中西衬线字体标本、繁饰密度与着色器开关。',
                      'Live WCAG contrast swatches, dual-layered CJK serif specimens, ornament density, and shader controls.',
                    ),
                  ),
                  const SizedBox(height: ShioriSpacing.md),

                  // Breadcrumb & Tabs Demo
                  ShioriBreadcrumb(
                    items: <ShioriBreadcrumbItem>[
                      ShioriBreadcrumbItem(
                        label: s.t('栞工坊', 'L\'Atelier'),
                        glyph: ShioriGlyphs.conservatoryHome,
                        onTap: () => widget.onNavigate(0),
                      ),
                      ShioriBreadcrumbItem(
                        label: s.t('设计典章', 'Codex'),
                        glyph: ShioriGlyphs.manuscriptScroll,
                        onTap: () => widget.onNavigate(3),
                      ),
                      ShioriBreadcrumbItem(
                        label: s.t('花园法则', 'Garden Laws'),
                        glyph: ShioriGlyphs.compassRose,
                      ),
                    ],
                  ),
                  const SizedBox(height: ShioriSpacing.lg),

                  // Density + Shaders live controls
                  ShioriCard(
                    padding: EdgeInsets.all(
                      isCompact ? ShioriSpacing.lg : ShioriSpacing.xl,
                    ),
                    header: AtelierSubHeading(
                      title: s.t('实时温室参数', 'Live Conservatory Controls'),
                      caption: s.t(
                        '切换 ShioriOrnamentDensity 与 enableShaders 即可全局生效',
                        'Adjust ShioriOrnamentDensity and GLSL shader rendering across all pavilions',
                      ),
                    ),
                    child: Wrap(
                      spacing: ShioriSpacing.xl,
                      runSpacing: ShioriSpacing.lg,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              s.densityLabel,
                              style: text.rubric.copyWith(color: colors.inkMuted),
                            ),
                            const SizedBox(height: ShioriSpacing.sm),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ShioriSegmentedControl<ShioriOrnamentDensity>(
                                size: ShioriButtonSize.sm,
                                value: widget.density,
                                onChanged: widget.onDensityChanged,
                                segments: <ShioriSegment<ShioriOrnamentDensity>>[
                                  ShioriSegment<ShioriOrnamentDensity>(
                                    value: ShioriOrnamentDensity.subtle,
                                    label: s.densitySubtle,
                                  ),
                                  ShioriSegment<ShioriOrnamentDensity>(
                                    value: ShioriOrnamentDensity.balanced,
                                    label: s.densityBalanced,
                                  ),
                                  ShioriSegment<ShioriOrnamentDensity>(
                                    value: ShioriOrnamentDensity.opulent,
                                    label: s.densityOpulent,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        ShioriSwitch(
                          value: widget.enableShaders,
                          onChanged: widget.onEnableShadersChanged,
                          label: s.shadersToggle,
                          subtitle: s.shadersHint,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: ShioriSpacing.xl),

                  // Interactive Color Swatch Gallery with live WCAG contrast ratios
                  AtelierSubHeading(
                    title: s.t('色板与对比度实测 · Color Swatches', 'Interactive Color Swatch Gallery'),
                    caption: s.t(
                      '点击任一色卡复制 Hex 色值，并展示 shioriContrastRatio 实测对比度',
                      'Tap any swatch to copy its hex value and inspect live shioriContrastRatio',
                    ),
                  ),
                  const SizedBox(height: ShioriSpacing.md),
                  AtelierResponsiveGrid(
                    desktopColumns: 4,
                    tabletColumns: 2,
                    mobileColumns: 2,
                    desktopBreakpoint: 900.0,
                    tabletBreakpoint: 520.0,
                    spacing: ShioriSpacing.md,
                    runSpacing: ShioriSpacing.md,
                    children: swatches.map((sw) {
                      final String hex = shioriHex(sw.color);
                      final double ratio = shioriContrastRatio(
                        sw.color,
                        sw.compareAgainst,
                      );
                      final String ratioStr = '${ratio.toStringAsFixed(2)}:1';
                      final bool passAA = ratio >= 4.5;
                      return ShioriPressable(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: hex));
                          ShioriToast.show(
                            context,
                            title: s.t('已复制 $hex', 'Copied $hex'),
                            message: '${sw.name} · ${sw.compareLabel} $ratioStr',
                            variant: ShioriFeedbackVariant.gilded,
                            glyph: ShioriGlyphs.copyLeaves,
                          );
                        },
                        focusRingBorderRadius: ShioriRadius.petalBorder,
                        builder: (BuildContext context, ShioriPressableState st) {
                          return DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: ShioriRadius.petalBorder,
                              border: Border.all(
                                color: Color.lerp(
                                  colors.borderGold,
                                  colors.gold,
                                  st.hoverProgress,
                                )!,
                                width: 1.0,
                              ),
                              boxShadow: ShioriShadows.softForest(colors),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(ShioriRadius.petal - 1.0),
                                  ),
                                  child: ColoredBox(
                                    color: sw.color,
                                    child: SizedBox(
                                      height: 68.0,
                                      child: Align(
                                        alignment: AlignmentDirectional.bottomEnd,
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: sw.compareAgainst.withValues(alpha: 0.16),
                                              borderRadius: ShioriRadius.pillBorder,
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 7.0,
                                                vertical: 2.0,
                                              ),
                                              child: Text(
                                                passAA ? 'AA' : 'UI',
                                                style: text.rubric.copyWith(
                                                  fontSize: 9.5,
                                                  letterSpacing: 0.6,
                                                  color: sw.compareAgainst,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        sw.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: text.label.copyWith(
                                          fontSize: 12.5,
                                          letterSpacing: 0.4,
                                          color: colors.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 3.0),
                                      Text(
                                        hex,
                                        style: text.bodySm.copyWith(
                                          fontSize: 12.5,
                                          color: colors.inkMuted,
                                          height: 1.25,
                                        ),
                                      ),
                                      Text(
                                        '${sw.compareLabel} · $ratioStr',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: text.captionItalic.copyWith(
                                          fontSize: 11.0,
                                          color: colors.inkSubtle,
                                          height: 1.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: ShioriSpacing.xl + 8.0),

                  // Dual-Layered Typography Specimen
                  ShioriCard(
                    padding: EdgeInsets.all(
                      isCompact ? ShioriSpacing.lg : ShioriSpacing.xl + 4.0,
                    ),
                    header: AtelierSubHeading(
                      title: s.t('双层中西衬线字体标本', 'Dual-Layered Typography Specimen'),
                      caption: s.t(
                        'Playfair Display × 霞鹜新致宋（标题） + Cormorant Garamond × 朱雀仿宋（正文/副标）',
                        'Bundled Playfair Display × LXGW Neo ZhiSong paired with Cormorant Garamond × Zhuque Fangsong',
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _TypeRow(
                          role: 'display · Playfair × 霞鹜新致宋',
                          sample: s.t('栞 · 诗意植物', 'Art Nouveau · 栞'),
                          style: text.display.copyWith(
                            fontSize: isCompact ? 34.0 : 48.0,
                            color: colors.ink,
                          ),
                        ),
                        _TypeRow(
                          role: 'heading · Playfair × 霞鹜新致宋',
                          sample: s.t('蚀刻琉璃与有机曲线', 'Etched Glass & Organic Curves'),
                          style: text.heading.copyWith(
                            fontSize: isCompact ? 26.0 : 34.0,
                            color: colors.ink,
                          ),
                        ),
                        _TypeRow(
                          role: 'headingSm · Playfair × 霞鹜新致宋',
                          sample: s.t('手绘四十四枚草木纹章', 'Forty-Four Botanical Glyphs'),
                          style: text.headingSm.copyWith(
                            fontSize: isCompact ? 22.0 : 28.0,
                            color: colors.ink,
                          ),
                        ),
                        _TypeRow(
                          role: 'title · Playfair × 霞鹜新致宋',
                          sample: s.t('双层细边画框与极简留白', 'Double-Hairline Frame & Poise'),
                          style: text.title.copyWith(color: colors.ink),
                        ),
                        _TypeRow(
                          role: 'label / rubric · Playfair × 霞鹜新致宋',
                          sample: s.t('温室典藏 · ARCHIVE VOL. I', 'CONSERVATORY · ARCHIVE VOL. I'),
                          style: text.rubric.copyWith(color: colors.primary),
                        ),
                        const SizedBox(height: ShioriSpacing.sm),
                        DecoratedBox(
                          decoration: BoxDecoration(color: colors.borderGold),
                          child: const SizedBox(height: 1.0, width: double.infinity),
                        ),
                        const SizedBox(height: ShioriSpacing.lg),
                        _TypeRow(
                          role: 'subheading · Cormorant × 朱雀仿宋',
                          sample: s.t(
                            '瓷白画卷，细若游丝的微光边框，万物皆生自柔软的贝塞尔弧线。',
                            'Crisp porcelain canvas, slender hairlines, and serene Bézier geometry.',
                          ),
                          style: text.subheading.copyWith(
                            fontSize: isCompact ? 18.0 : 21.0,
                            color: colors.inkMuted,
                          ),
                        ),
                        _TypeRow(
                          role: 'bodyLg · Cormorant × 朱雀仿宋',
                          sample: s.t(
                            '朱雀仿宋疏朗清雅，与 Cormorant Garamond 的古典衬线比例相得益彰，长文阅读亦舒缓自然。',
                            'Zhuque Fangsong carries graceful brush tension that harmonizes naturally with Cormorant Garamond in editorial prose.',
                          ),
                          style: text.bodyLg.copyWith(color: colors.ink),
                        ),
                        _TypeRow(
                          role: 'body · Editorial Prose',
                          sample: s.t(
                            '零外部字体请求——六份 TTF 字体文件随 shiori_ui 一并打包，离线环境依旧清晰隽秀。',
                            'Zero external font CDNs — all bundled TTF fonts ship directly inside shiori_ui for reliable offline rendering.',
                          ),
                          style: text.body.copyWith(color: colors.ink),
                        ),
                        _TypeRow(
                          role: 'captionItalic · Cormorant × 朱雀仿宋',
                          sample: s.t(
                            '注：摄于晨露初散之时 · Plate IV, Conservatory Folio.',
                            'Note: Recorded at dawn as morning dew warmed the glasshouse.',
                          ),
                          style: text.captionItalic.copyWith(color: colors.inkMuted),
                          isLast: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: ShioriSpacing.xl + 12.0),

                  // What Blooms vs What Withers (ShioriTabView + comparison cards)
                  ShioriTabView(
                    selectedIndex: _selectedLawTab,
                    onChanged: (int i) => setState(() => _selectedLawTab = i),
                    tabs: <ShioriTabItem>[
                      ShioriTabItem(
                        label: s.t('盛放与枯萎法则', 'Blooms vs. Withers'),
                        glyph: ShioriGlyphs.lily,
                      ),
                      ShioriTabItem(
                        label: s.t('曲线与光影准则', 'Curves & Elevation'),
                        glyph: ShioriGlyphs.sunburst,
                      ),
                    ],
                    children: <Widget>[
                      AtelierResponsiveGrid(
                        desktopBreakpoint: 820.0,
                        tabletBreakpoint: 820.0,
                        children: <Widget>[
                          _LawComparisonCard(
                            positive: true,
                            title: s.t('何者盛放 · What Blooms', 'What Blooms'),
                            items: s.isZh
                                ? const <String>[
                                    '85 / 12 / 3 色彩纪律：瓷白（#F7F8F7）/ 炭灰（#0E1110）留白为主',
                                    '单一通透主焦点色（青瓷 / 月鸢 / 晴海 / 山茶）凝聚视线',
                                    '默认 subtle 清简密度与 1px 单色细线装饰',
                                    'Playfair Display × 霞鹜新致宋 与 朱雀仿宋 双层衬线',
                                    '550ms–700ms 缓慢舒展的物理弹簧动效',
                                  ]
                                : const <String>[
                                    '85 / 12 / 3 discipline: sculpted porcelain (#F7F8F7) and charcoal (#0E1110) grounds',
                                    'One cohesive luminous focal pigment per palette (Celadon / Iris / Fjord / Rose)',
                                    'Quiet subtle ornament default with crisp 1px monochrome hairlines',
                                    'Dual-layered CJK + Latin serif typography pairing',
                                    'Serene 550ms–700ms botanical unfurl motion',
                                  ],
                          ),
                          _LawComparisonCard(
                            positive: false,
                            title: s.t('何者枯萎 · What Withers', 'What Withers'),
                            items: s.isZh
                                ? const <String>[
                                    '彩虹式多色徽章并排堆叠与刺眼荧光色块',
                                    '沉闷泛黄的做旧泥灰底或死板纯黑 #000000 背景',
                                    '僵硬的直角方框、喧宾夺主的厚重花边',
                                    '急促弹跳的霓虹闪烁与 Material 水波纹',
                                    '冷漠机械的无衬线系统默认字体堆砌',
                                  ]
                                : const <String>[
                                    'Rainbow multi-color badge walls and loud competing accents',
                                    'Muddy sepia slabs or flat lifeless #000000 backgrounds',
                                    'Rigid 90° sharp rectangles and heavy distracting filigree',
                                    'Snappy neon flashes and Material ink ripples',
                                    'Generic cold sans-serif text walls without editorial rhythm',
                                  ],
                          ),
                        ],
                      ),
                      ShioriCard(
                        padding: EdgeInsets.all(
                          isCompact ? ShioriSpacing.lg : ShioriSpacing.xl + 4.0,
                        ),
                        child: Text(
                          s.t(
                            '所有组件共享一套空间韵律（ShioriSpacing：4 / 8 / 16 / 24 / 32 / 48）、有机圆角（ShioriRadius：seed 10 · petal 20 · alcove 28 · card 32 · frame 48 · pill 999）与空气感双层阴影（ShioriShadows.softForest / goldBloom / wisteriaBloom）。',
                            'Every widget shares one rhythmic spacing scale (ShioriSpacing: 4–48), organic corner radii (ShioriRadius: seed 10, petal 20, alcove 28, card 32, frame 48, pill 999), and atmospheric shadows (softForest, goldBloom, wisteriaBloom).',
                          ),
                          style: text.bodyLg.copyWith(color: colors.ink),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TypeRow extends StatelessWidget {
  const _TypeRow({
    required this.role,
    required this.sample,
    required this.style,
    this.isLast = false,
  });

  final String role;
  final String sample;
  final TextStyle style;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0.0 : ShioriSpacing.md + 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            role,
            style: text.captionItalic.copyWith(
              fontSize: 11.5,
              color: colors.inkSubtle,
            ),
          ),
          const SizedBox(height: 4.0),
          Text(sample, style: style),
        ],
      ),
    );
  }
}

class _LawComparisonCard extends StatelessWidget {
  const _LawComparisonCard({
    required this.positive,
    required this.title,
    required this.items,
  });

  final bool positive;
  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    final Color accent = positive ? colors.primary : colors.inkMuted;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: ShioriRadius.cardBorder,
        border: Border.all(
          color: colors.borderGold,
          width: 1.0,
        ),
        boxShadow: ShioriShadows.softForest(colors),
      ),
      child: Padding(
        padding: const EdgeInsets.all(ShioriSpacing.lg + 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                ShioriGlyphIcon(
                  positive ? ShioriGlyphs.sproutCheck : ShioriGlyphs.warningThorn,
                  size: 18.0,
                  color: accent,
                  accentColor: colors.inkSubtle,
                  stamenColor: colors.gold,
                ),
                const SizedBox(width: ShioriSpacing.sm + 2.0),
                Expanded(
                  child: Text(
                    title,
                    style: text.title.copyWith(color: colors.ink),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ShioriSpacing.md + 2.0),
            for (final String item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: ShioriSpacing.sm + 4.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 8.5),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                        child: const SizedBox.square(dimension: 4.5),
                      ),
                    ),
                    const SizedBox(width: ShioriSpacing.sm + 4.0),
                    Expanded(
                      child: Text(
                        item,
                        style: text.bodySm.copyWith(
                          color: colors.inkMuted,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
