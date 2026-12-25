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
  bool _haloSpin = false;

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
                  // Hero inside ShioriMuchaFrame with ShioriMuchaHalo centerpiece
                  ShioriMuchaFrame(
                    cartoucheTitle: s.t('新艺术晨雾温室 · NEO-NOUVEAU', 'NEO-NOUVEAU CONSERVATORY'),
                    padding: EdgeInsets.fromLTRB(
                      isCompact ? ShioriSpacing.md + 4.0 : ShioriSpacing.xxl,
                      isCompact ? ShioriSpacing.xl + 8.0 : ShioriSpacing.xxl,
                      isCompact ? ShioriSpacing.md + 4.0 : ShioriSpacing.xxl,
                      isCompact ? ShioriSpacing.xl + 10.0 : ShioriSpacing.xxl + 8.0,
                    ),
                    child: Column(
                      children: <Widget>[
                        ShioriBadge(
                          label: s.t('v0.1 · 新芽初绽', 'v0.1 · SPRING SHOOT'),
                          variant: ShioriBadgeVariant.springBud,
                          leadingGlyph: ShioriGlyphs.sprout,
                          showDot: true,
                        ),
                        const SizedBox(height: ShioriSpacing.lg),
                        ShioriMuchaHalo(
                          size: isCompact ? 176.0 : 228.0,
                          animate: _haloSpin,
                          petals: 12,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              ShioriAnimatedGlyph(
                                ShioriGlyphs.shioriBookmark,
                                size: isCompact ? 46.0 : 60.0,
                                color: colors.isDark ? colors.gold : colors.primary,
                                accentColor: colors.wisteria,
                                stamenColor: colors.gold,
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                '栞',
                                style: text.headingSm.copyWith(
                                  fontSize: isCompact ? 20.0 : 24.0,
                                  color: colors.ink,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: ShioriSpacing.lg),
                        Text(
                          s.t("栞 · L'Atelier Shiori", "L'Atelier Shiori · 栞"),
                          textAlign: TextAlign.center,
                          style: (isCompact ? text.heading : text.display).copyWith(
                            fontSize: isCompact ? 34.0 : 54.0,
                            color: colors.ink,
                          ),
                        ),
                        const SizedBox(height: ShioriSpacing.sm + 2.0),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 620.0),
                          child: Text(
                            s.t(
                              '致敬穆夏海报、蒂芙尼琉璃花窗与中世纪彩绘手稿——纯粹构建于 Flutter widgets 之上的有机新艺术组件库。',
                              'Inspired by Alphonse Mucha, Tiffany Favrile glass, and illuminated manuscripts — built purely on Flutter widgets with zero Material or Cupertino dependencies.',
                            ),
                            textAlign: TextAlign.center,
                            style: text.subheading.copyWith(
                              fontSize: isCompact ? 16.0 : 20.0,
                              color: colors.inkMuted,
                            ),
                          ),
                        ),
                        const SizedBox(height: ShioriSpacing.lg),
                        const ShioriWaveDivider(blossom: true, height: 24.0),
                        const SizedBox(height: ShioriSpacing.lg),
                        Wrap(
                          spacing: ShioriSpacing.md,
                          runSpacing: ShioriSpacing.sm + 4.0,
                          alignment: WrapAlignment.center,
                          children: <Widget>[
                            ShioriButton(
                              label: s.t('探索工坊', 'Explore Atelier'),
                              leadingGlyph: ShioriGlyphs.lily,
                              showTrailingTendril: true,
                              size: isCompact
                                  ? ShioriButtonSize.md
                                  : ShioriButtonSize.lg,
                              onPressed: () => widget.onNavigate(1),
                            ),
                            ShioriButton(
                              label: s.t('查看法则', 'Read Garden Laws'),
                              variant: ShioriButtonVariant.outline,
                              leadingGlyph: ShioriGlyphs.manuscriptScroll,
                              size: isCompact
                                  ? ShioriButtonSize.md
                                  : ShioriButtonSize.lg,
                              onPressed: () => widget.onNavigate(5),
                            ),
                          ],
                        ),
                        const SizedBox(height: ShioriSpacing.md),
                        ShioriSwitch(
                          value: _haloSpin,
                          onChanged: (bool v) => setState(() => _haloSpin = v),
                          label: s.t('星轮缓转', 'Serene Halo Rotation'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: ShioriSpacing.xl + 8.0),

                  // Interactive Tiffany Glass + Quick Atelier split
                  AtelierResponsiveGrid(
                    desktopBreakpoint: 900.0,
                    tabletBreakpoint: 900.0,
                    children: <Widget>[
                      // Favrile Stained Glass Panel
                      ShioriTiffanyGlass(
                        animate: _glassShimmer,
                        alpha: 0.90,
                        padding: EdgeInsets.all(
                          isCompact ? ShioriSpacing.lg : ShioriSpacing.xl,
                        ),
                        child: Builder(
                          builder: (BuildContext context) {
                            const Color glassInk = Color(0xFFFFFFFF);
                            const Color glassSub = Color(0xFFEBF6FA);
                            return DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.isDark
                                    ? const Color(0xFF09131B).withValues(alpha: 0.62)
                                    : const Color(0xFF0B1F2A).withValues(alpha: 0.46),
                                borderRadius: ShioriRadius.alcoveBorder,
                                border: Border.all(
                                  color: const Color(0xFFFFFFFF).withValues(alpha: 0.34),
                                  width: 1.0,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(ShioriSpacing.lg),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        ShioriGlyphIcon(
                                          ShioriGlyphs.sparkleDew,
                                          size: 20.0,
                                          color: colors.gold,
                                          stamenColor: glassInk,
                                        ),
                                        const SizedBox(width: ShioriSpacing.sm),
                                        Expanded(
                                          child: Text(
                                            s.t('晴海琉璃花窗', 'Favrile Stained Glass'),
                                            style: text.title.copyWith(color: glassInk),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: ShioriSpacing.sm + 2.0),
                                    Text(
                                      s.t(
                                        '移动指针可实时观察清透琉璃内的焦散高光游走；由 tiffany_glass.frag GLSL 着色器与 Voronoi 程序回退共同驱动。',
                                        'Move your pointer across the pane to sweep luminous caustics across the crystal glass. Backed by tiffany_glass.frag with a procedural Voronoi fallback.',
                                      ),
                                      style: text.bodySm.copyWith(color: glassSub),
                                    ),
                                    const SizedBox(height: ShioriSpacing.lg),
                                    Wrap(
                                      spacing: ShioriSpacing.md,
                                      runSpacing: ShioriSpacing.sm,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      children: <Widget>[
                                        ShioriButton(
                                          label: _glassShimmer
                                              ? s.t('暂停微光', 'Pause Shimmer')
                                              : s.t('点亮流光', 'Awaken Shimmer'),
                                          variant: ShioriButtonVariant.gilded,
                                          size: ShioriButtonSize.sm,
                                          leadingGlyph: ShioriGlyphs.sunburst,
                                          onPressed: () {
                                            setState(() => _glassShimmer = !_glassShimmer);
                                          },
                                        ),
                                        ShioriBadge(
                                          label: _glassShimmer
                                              ? s.t('流光律动中', 'SHIMMERING')
                                              : s.t('静谧陈列', 'STILL GLASS'),
                                          variant: ShioriBadgeVariant.gilded,
                                          compact: true,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Live Interactive Quick-Atelier Card
                      ShioriCard(
                        cornerOrnaments: true,
                        hoverable: true,
                        padding: EdgeInsets.all(
                          isCompact ? ShioriSpacing.lg : ShioriSpacing.xl,
                        ),
                        header: Row(
                          children: <Widget>[
                            const ShioriBlossomMark(size: 30.0),
                            const SizedBox(width: ShioriSpacing.sm + 4.0),
                            Expanded(
                              child: AtelierSubHeading(
                                title: s.t('即时工坊调校', 'Quick Atelier'),
                                caption: s.t(
                                  '实时切换繁饰密度与昼夜温室',
                                  'Tune ornament density & conservatory lighting',
                                ),
                              ),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                            const SizedBox(height: ShioriSpacing.lg),
                            ShioriSwitch(
                              value: widget.isDark,
                              onChanged: (_) => widget.onToggleDark(),
                              label: widget.isDark
                                  ? s.t('月夜温室（深色）', 'Moonlight Conservatory')
                                  : s.t('日光花园（浅色）', 'Daylight Garden'),
                              subtitle: s.t(
                                '所有色彩与阴影以 650ms 温柔渐变',
                                'Transitions smoothly over 650ms',
                              ),
                            ),
                            const SizedBox(height: ShioriSpacing.sm + 4.0),
                            ShioriSwitch(
                              value: _quickSwitch,
                              onChanged: (bool v) => setState(() => _quickSwitch = v),
                              label: s.t('花苞拨动演示', 'Blossom Switch Specimen'),
                            ),
                            const SizedBox(height: ShioriSpacing.md),
                            Wrap(
                              spacing: ShioriSpacing.sm,
                              runSpacing: ShioriSpacing.sm,
                              children: <Widget>[
                                ShioriButton(
                                  label: s.t('轻触提示', 'Show Toast'),
                                  variant: ShioriButtonVariant.sage,
                                  size: ShioriButtonSize.sm,
                                  leadingGlyph: ShioriGlyphs.bellflower,
                                  onPressed: () {
                                    ShioriToast.show(
                                      context,
                                      title: s.t('问候来自栞工坊', 'Greetings from L\'Atelier'),
                                      message: s.t(
                                        '当前为${widget.isDark ? "月夜" : "日光"}温室 · ${_densityName(s, widget.density)}繁饰。',
                                        'Viewing ${widget.isDark ? "Moonlight" : "Daylight"} mode · ${_densityName(s, widget.density)}.',
                                      ),
                                      variant: ShioriFeedbackVariant.gilded,
                                    );
                                  },
                                ),
                                ShioriButton(
                                  label: s.t('四十四纹章', '44 Glyphs'),
                                  variant: ShioriButtonVariant.ghost,
                                  size: ShioriButtonSize.sm,
                                  showTrailingTendril: true,
                                  onPressed: () => widget.onNavigate(2),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: ShioriSpacing.xl + 8.0),

                  // Drop Cap Botanical Manifesto
                  ShioriCard(
                    padding: EdgeInsets.all(
                      isCompact ? ShioriSpacing.lg : ShioriSpacing.xl + 4.0,
                    ),
                    header: ShioriWaveDivider(
                      label: s.t('植物学宣言 · MANIFESTO', 'BOTANICAL MANIFESTO'),
                    ),
                    child: ShioriDropCap(
                      initial: s.manifestoInitial,
                      text: s.manifestoText,
                      dropCapSize: isCompact ? 60.0 : 74.0,
                    ),
                  ),

                  const SizedBox(height: ShioriSpacing.xl),

                  // Concise Conservatory Metrics strip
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
                        label: s.t('新艺术昼夜色板', 'Day & Night Palettes'),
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
          vertical: ShioriSpacing.lg,
        ),
        child: Column(
          children: <Widget>[
            ShioriIconSeal(glyph: glyph, size: 40.0, gilded: true),
            const SizedBox(height: ShioriSpacing.sm + 2.0),
            Text(
              value,
              style: text.headingSm.copyWith(color: colors.ink),
            ),
            const SizedBox(height: 2.0),
            Text(
              label,
              textAlign: TextAlign.center,
              style: text.captionItalic.copyWith(
                fontSize: 13.0,
                color: colors.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
