import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

import '../l10n.dart';
import '../widgets/atelier_helpers.dart';

/// 1. 新艺术序厅 · Grand Salon
class GrandSalonPavilion extends StatefulWidget {
  const GrandSalonPavilion({
    super.key,
    required this.strings,
    required this.density,
    required this.onDensityChanged,
    required this.isDark,
    required this.onToggleDark,
    required this.onNavigate,
  });

  final AtelierStrings strings;
  final ShioriOrnamentDensity density;
  final ValueChanged<ShioriOrnamentDensity> onDensityChanged;
  final bool isDark;
  final VoidCallback onToggleDark;
  final ValueChanged<int> onNavigate;

  @override
  State<GrandSalonPavilion> createState() => _GrandSalonPavilionState();
}

class _GrandSalonPavilionState extends State<GrandSalonPavilion> {
  bool _glassShimmer = false;
  bool _quickSwitch = true;

  @override
  Widget build(BuildContext context) {
    final AtelierStrings s = widget.strings;
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final bool isCompact = width < 640.0;

        return SingleChildScrollView(
          padding: atelierPagePadding(context, width),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: ShioriSpacing.pageMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Gallery-grade Hero inside clean double-hairline passe-partout frame
                  ShioriMuchaFrame(
                    cartoucheTitle: null,
                    showCrest: false,
                    showCornerFiligree: false,
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? ShioriSpacing.lg : ShioriSpacing.xxl,
                      vertical: isCompact ? 40.0 : 56.0,
                    ),
                    child: Column(
                      children: <Widget>[
                        const ShioriRubricLabel(
                          label: "L'ATELIER SHIORI · EDITION I",
                        ),
                        const SizedBox(height: ShioriSpacing.lg + 4.0),
                        ShioriMuchaHalo(
                          size: 112.0,
                          animate: false,
                          child: Text(
                            '栞',
                            style: text.heading.copyWith(
                              fontSize: 34.0,
                              fontWeight: FontWeight.w500,
                              color: colors.ink,
                              height: 1.0,
                            ),
                          ),
                        ),
                        const SizedBox(height: ShioriSpacing.lg + 4.0),
                        Text(
                          s.t("栞 · L'Atelier Shiori", "L'Atelier Shiori · 栞"),
                          textAlign: TextAlign.center,
                          style: (isCompact ? text.heading : text.display).copyWith(
                            fontSize: isCompact ? 34.0 : 52.0,
                            color: colors.ink,
                            height: 1.12,
                            letterSpacing: isCompact ? 0.2 : 0.6,
                          ),
                        ),
                        const SizedBox(height: ShioriSpacing.md),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560.0),
                          child: Text(
                            s.t(
                              '克制而优雅，简约而不简单——纯粹构筑于 Flutter widgets 之上的现代编辑式设计系统。',
                              'Restrained, luminous, and timeless — a modern editorial UI library built purely on Flutter widgets with zero Material or Cupertino dependencies.',
                            ),
                            textAlign: TextAlign.center,
                            style: text.subheading.copyWith(
                              fontSize: isCompact ? 16.0 : 19.0,
                              color: colors.inkMuted,
                              height: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: ShioriSpacing.xl + 4.0),
                        Wrap(
                          spacing: ShioriSpacing.md,
                          runSpacing: ShioriSpacing.sm + 4.0,
                          alignment: WrapAlignment.center,
                          children: <Widget>[
                            ShioriButton(
                              label: s.t('探索工坊', 'Explore Atelier'),
                              variant: ShioriButtonVariant.primary,
                              size: isCompact
                                  ? ShioriButtonSize.md
                                  : ShioriButtonSize.lg,
                              onPressed: () => widget.onNavigate(1),
                            ),
                            ShioriButton(
                              label: s.t('查看法则', 'Read Garden Laws'),
                              variant: ShioriButtonVariant.outline,
                              size: isCompact
                                  ? ShioriButtonSize.md
                                  : ShioriButtonSize.lg,
                              onPressed: () => widget.onNavigate(5),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: ShioriSpacing.xl + 12.0),

                  // Serene Etched Glass + Quick Atelier split
                  AtelierResponsiveGrid(
                    desktopBreakpoint: 900.0,
                    tabletBreakpoint: 900.0,
                    children: <Widget>[
                      // Calm frosted etched dichroic glass — typography sits directly on the glass
                      ShioriTiffanyGlass(
                        animate: _glassShimmer,
                        alpha: 0.92,
                        padding: EdgeInsets.all(
                          isCompact ? ShioriSpacing.lg : ShioriSpacing.xl + 4.0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                ShioriGlyphIcon(
                                  ShioriGlyphs.sparkleDew,
                                  size: 18.0,
                                  color: colors.primary,
                                  accentColor: colors.inkMuted,
                                  stamenColor: colors.gold,
                                ),
                                const SizedBox(width: ShioriSpacing.sm + 2.0),
                                Expanded(
                                  child: Text(
                                    s.t('蚀刻琉璃画片', 'Etched Dichroic Glass'),
                                    style: text.title.copyWith(color: colors.ink),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: ShioriSpacing.md),
                            Text(
                              s.t(
                                '移动指针可观察极柔和的焦散微光掠过蚀刻接缝；由 tiffany_glass.frag GLSL 着色器与程序化 Voronoi 回退协同渲染，文字直接印于清透雾面之上。',
                                'Move your pointer to glide a hushed caustic sheen across etched glass seams. Powered by tiffany_glass.frag with a tonal Voronoi fallback — typography sits directly on the pane.',
                              ),
                              style: text.bodySm.copyWith(
                                color: colors.inkMuted,
                                height: 1.65,
                              ),
                            ),
                            const SizedBox(height: ShioriSpacing.xl),
                            Wrap(
                              spacing: ShioriSpacing.md,
                              runSpacing: ShioriSpacing.sm,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                ShioriButton(
                                  label: _glassShimmer
                                      ? s.t('暂停微光', 'Pause Shimmer')
                                      : s.t('点亮微光', 'Awaken Shimmer'),
                                  variant: ShioriButtonVariant.outline,
                                  size: ShioriButtonSize.sm,
                                  onPressed: () {
                                    setState(() => _glassShimmer = !_glassShimmer);
                                  },
                                ),
                                ShioriBadge(
                                  label: _glassShimmer
                                      ? s.t('流光律动中', 'SHIMMERING')
                                      : s.t('静谧陈列', 'STILL GLASS'),
                                  variant: ShioriBadgeVariant.neutral,
                                  compact: true,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Quiet Quick-Atelier Card
                      ShioriCard(
                        hoverable: true,
                        padding: EdgeInsets.all(
                          isCompact ? ShioriSpacing.lg : ShioriSpacing.xl + 4.0,
                        ),
                        header: AtelierSubHeading(
                          title: s.t('即时工坊调校', 'Quick Atelier'),
                          caption: s.t(
                            '切换繁饰密度与昼夜雕塑光影',
                            'Tune ornament density & daylight/moonlight lighting',
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              s.densityLabel,
                              style: text.rubric.copyWith(
                                fontSize: 10.5,
                                color: colors.inkMuted,
                              ),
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
                            const SizedBox(height: ShioriSpacing.lg),
                            ShioriSwitch(
                              value: widget.isDark,
                              onChanged: (_) => widget.onToggleDark(),
                              label: widget.isDark
                                  ? s.t('月夜画廊（深色）', 'Moonlight Gallery')
                                  : s.t('瓷白日光（浅色）', 'Daylight Porcelain'),
                              subtitle: s.t(
                                '所有色彩与阴影以 650ms 温柔渐变',
                                'Transitions smoothly over 650ms',
                              ),
                            ),
                            const SizedBox(height: ShioriSpacing.sm + 4.0),
                            ShioriSwitch(
                              value: _quickSwitch,
                              onChanged: (bool v) => setState(() => _quickSwitch = v),
                              label: s.t('极简拨动演示', 'Minimal Switch Specimen'),
                            ),
                            const SizedBox(height: ShioriSpacing.lg),
                            Wrap(
                              spacing: ShioriSpacing.sm,
                              runSpacing: ShioriSpacing.sm,
                              children: <Widget>[
                                ShioriButton(
                                  label: s.t('轻触提示', 'Show Toast'),
                                  variant: ShioriButtonVariant.outline,
                                  size: ShioriButtonSize.sm,
                                  onPressed: () {
                                    ShioriToast.show(
                                      context,
                                      title: s.t('问候来自栞工坊', "Greetings from L'Atelier"),
                                      message: s.t(
                                        '当前为${widget.isDark ? "月夜" : "日光"}模式 · ${_densityName(s, widget.density)}繁饰。',
                                        'Viewing ${widget.isDark ? "Moonlight" : "Daylight"} mode · ${_densityName(s, widget.density)}.',
                                      ),
                                      variant: ShioriFeedbackVariant.info,
                                    );
                                  },
                                ),
                                ShioriButton(
                                  label: s.t('四十四纹章', '44 Glyphs'),
                                  variant: ShioriButtonVariant.ghost,
                                  size: ShioriButtonSize.sm,
                                  onPressed: () => widget.onNavigate(2),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: ShioriSpacing.xl + 12.0),

                  // Drop Cap Editorial Manifesto
                  ShioriCard(
                    padding: EdgeInsets.all(
                      isCompact ? ShioriSpacing.lg : ShioriSpacing.xl + 8.0,
                    ),
                    header: ShioriWaveDivider(
                      label: s.t('设计宣言 · MANIFESTO', 'DESIGN MANIFESTO'),
                    ),
                    child: ShioriDropCap(
                      initial: s.manifestoInitial,
                      text: s.manifestoText,
                      dropCapSize: isCompact ? 56.0 : 68.0,
                    ),
                  ),

                  const SizedBox(height: ShioriSpacing.xl + 4.0),

                  // Restrained Gallery Metrics Strip
                  AtelierResponsiveGrid(
                    desktopColumns: 4,
                    tabletColumns: 2,
                    mobileColumns: 2,
                    desktopBreakpoint: 860.0,
                    tabletBreakpoint: 460.0,
                    spacing: ShioriSpacing.md,
                    runSpacing: ShioriSpacing.md,
                    children: <Widget>[
                      _AtelierStatTile(
                        glyph: ShioriGlyphs.blossomRosette,
                        value: '44',
                        label: s.t('手绘植物纹章', 'Botanical Glyphs'),
                      ),
                      _AtelierStatTile(
                        glyph: ShioriGlyphs.palette,
                        value: '4 × 2',
                        label: s.t('单一焦点昼夜色板', 'Day & Night Palettes'),
                      ),
                      _AtelierStatTile(
                        glyph: ShioriGlyphs.quill,
                        value: '4',
                        label: s.t('内嵌中西衬线体', 'Bundled Serif Fonts'),
                      ),
                      _AtelierStatTile(
                        glyph: ShioriGlyphs.sprout,
                        value: '0',
                        label: s.t('Material / Cupertino 依赖', 'Material Dependencies'),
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

  String _densityName(AtelierStrings s, ShioriOrnamentDensity density) =>
      switch (density) {
        ShioriOrnamentDensity.subtle => s.densitySubtle,
        ShioriOrnamentDensity.balanced => s.densityBalanced,
        ShioriOrnamentDensity.opulent => s.densityOpulent,
      };
}

class _AtelierStatTile extends StatelessWidget {
  const _AtelierStatTile({
    required this.glyph,
    required this.value,
    required this.label,
  });

  final ShioriGlyph glyph;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: ShioriRadius.alcoveBorder,
        border: Border.all(color: colors.borderGold, width: 1.0),
        boxShadow: ShioriShadows.softForest(colors),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ShioriSpacing.md,
          vertical: ShioriSpacing.lg + 4.0,
        ),
        child: Column(
          children: <Widget>[
            ShioriGlyphIcon(
              glyph,
              size: 20.0,
              color: colors.inkMuted,
              accentColor: colors.inkSubtle,
              stamenColor: colors.gold,
            ),
            const SizedBox(height: ShioriSpacing.sm + 4.0),
            Text(
              value,
              style: text.headingSm.copyWith(
                color: colors.ink,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              label,
              textAlign: TextAlign.center,
              style: text.captionItalic.copyWith(
                fontSize: 12.5,
                color: colors.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
