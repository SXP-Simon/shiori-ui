import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

import '../artwork.dart';
import '../l10n.dart';
import '../widgets/atelier_helpers.dart';

/// 3. 画框、藤蔓卡与四十四枚植物纹章 · Frames, Cards & 44 Glyphs
class CardsGlyphsPavilion extends StatefulWidget {
  const CardsGlyphsPavilion({
    super.key,
    required this.strings,
  });

  final AtelierStrings strings;

  @override
  State<CardsGlyphsPavilion> createState() => _CardsGlyphsPavilionState();
}

class _CardsGlyphsPavilionState extends State<CardsGlyphsPavilion> {
  String _glyphQuery = '';
  String _selectedCategory = 'all';
  String? _selectedGlyphName;
  int _replayNonce = 0;

  static const List<String> _categories = <String>[
    'all',
    'navigation',
    'botanical',
    'atelier',
    'celestial',
    'action',
    'status',
  ];

  void _triggerGlyph(ShioriGlyph glyph) {
    setState(() {
      _selectedGlyphName = glyph.name;
      _replayNonce++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AtelierStrings s = widget.strings;
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;

    final String query = _glyphQuery.trim().toLowerCase();
    final List<ShioriGlyph> filtered = ShioriGlyphs.all.where((ShioriGlyph g) {
      final bool catMatch =
          _selectedCategory == 'all' || g.category == _selectedCategory;
      final bool textMatch =
          query.isEmpty ||
          g.name.toLowerCase().contains(query) ||
          g.category.toLowerCase().contains(query);
      return catMatch && textMatch;
    }).toList();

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
                    rubric: s.t('第三展馆 · FRAMES & GLYPHS', 'PAVILION III · FRAMES & GLYPHS'),
                    title: s.t('画框、藤蔓卡与四十四枚纹章', 'Frames, Cards & 44 Glyphs'),
                    subtitle: s.t(
                      '悬停藤蔓卡见角叶轻转，轻点纹章矩阵观二十四格植物线描重新抽芽生长。',
                      'Hover Vine Cards to tilt climbing stems, and tap any specimen inside the 44-glyph matrix to replay its stem growth.',
                    ),
                  ),
                  const SizedBox(height: ShioriSpacing.xl),

                  // ShioriCard + ShioriArchFrame side by side
                  AtelierResponsiveGrid(
                    desktopBreakpoint: 860.0,
                    tabletBreakpoint: 860.0,
                    children: <Widget>[
                      ShioriCard(
                        hoverable: true,
                        onTap: () {
                          ShioriToast.show(
                            context,
                            title: s.t('藤蔓卡 · ShioriCard', 'Vine Card · ShioriCard'),
                            message: s.t(
                              '平静雕塑表面与微光细边在悬停时柔和浮起，可在密度设定中开启角饰。',
                              'Calm sculpted surfaces lift gently on hover; enable filigree anytime via ornament density.',
                            ),
                            variant: ShioriFeedbackVariant.info,
                          );
                        },
                        header: Row(
                          children: <Widget>[
                            ShioriGlyphIcon(
                              ShioriGlyphs.ivyLeaf,
                              size: 24.0,
                              color: colors.inkMuted,
                              accentColor: colors.inkSubtle,
                              stamenColor: colors.gold,
                            ),
                            const SizedBox(width: ShioriSpacing.sm + 4.0),
                            Expanded(
                              child: AtelierSubHeading(
                                title: s.t('雕塑感画廊卡片 · ShioriCard', 'ShioriCard · Gallery Surface'),
                                caption: s.t('28px 有机圆角与 1px 细边浮光', '28px organic radius & 1px hairline border'),
                              ),
                            ),
                          ],
                        ),
                        footer: Wrap(
                          spacing: ShioriSpacing.sm,
                          runSpacing: ShioriSpacing.sm,
                          children: <Widget>[
                            ShioriBadge(
                              label: s.t('克制细边', 'HAIRLINE'),
                              variant: ShioriBadgeVariant.neutral,
                              compact: true,
                            ),
                            ShioriBadge(
                              label: s.t('可交互悬停', 'HOVERABLE'),
                              variant: ShioriBadgeVariant.forest,
                              compact: true,
                            ),
                          ],
                        ),
                        child: Text(
                          s.t(
                            'ShioriCard 摒弃冷硬直角与冗余修饰，采用 1px 静谧细边与克制环境微光。试着将指针停留在卡片上或轻触它。',
                            'ShioriCard replaces harsh angles and visual noise with calm elevation, crisp 1px hairlines, and a subtle focal hover rim.',
                          ),
                          style: text.body.copyWith(color: colors.ink),
                        ),
                      ),
                      ShioriArchFrame(
                        caption: s.t(
                          'ShioriArchFrame · 教堂拱门剪影与细线留白',
                          'ShioriArchFrame · Cathedral arch silhouette & hairline poise',
                        ),
                        padding: EdgeInsets.all(
                          isCompact ? ShioriSpacing.lg : ShioriSpacing.xl + 4.0,
                        ),
                        child: Column(
                          children: <Widget>[
                            const SizedBox(height: ShioriSpacing.sm),
                            ShioriMuchaHalo(
                              size: isCompact ? 108.0 : 120.0,
                              petals: 10,
                              child: ShioriGlyphIcon(
                                ShioriGlyphs.lotus,
                                size: isCompact ? 34.0 : 38.0,
                                color: colors.ink,
                                accentColor: colors.inkMuted,
                                stamenColor: colors.gold,
                              ),
                            ),
                            const SizedBox(height: ShioriSpacing.md + 4.0),
                            Text(
                              s.t('拱廊花窗', 'Cathedral Arch Alcove'),
                              textAlign: TextAlign.center,
                              style: text.title.copyWith(color: colors.ink),
                            ),
                            const SizedBox(height: ShioriSpacing.xs + 4.0),
                            Text(
                              s.t(
                                '连续三次贝塞尔拱顶平滑过渡至圆润底角，无任何生硬 90° 折角。',
                                'Cubic-Bézier vault shoulders ease gently into soft lower radii with zero rigid corners.',
                              ),
                              textAlign: TextAlign.center,
                              style: text.bodySm.copyWith(color: colors.inkMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: ShioriSpacing.xl + 12.0),
                  AtelierSubHeading(
                    title: s.t('典藏展览三联版画 · Exhibition Triptych', 'Exhibition Engraving Triptych'),
                    caption: s.t(
                      '三幅博物馆级单色细线 + 单一焦点晕染 CustomPainter 版画',
                      'Three bespoke monochrome hairline + single-accent botanical engravings',
                    ),
                  ),
                  const SizedBox(height: ShioriSpacing.lg),

                  // Triptych of ShioriExhibitionCard
                  AtelierResponsiveGrid(
                    desktopColumns: 3,
                    tabletColumns: 2,
                    mobileColumns: 1,
                    desktopBreakpoint: 960.0,
                    tabletBreakpoint: 640.0,
                    children: <Widget>[
                      ShioriExhibitionCard(
                        title: s.artMoonTitle,
                        subtitle: s.artMoonSub,
                        badgeText: s.artMoonBadge,
                        artworkHeight: 210.0,
                        hoverable: true,
                        artwork: const MuchaMoonIrisArtwork(),
                        body: Text(s.artMoonBody),
                        onTap: () => _showPosterNote(s, s.artMoonTitle, s.artMoonBody),
                      ),
                      ShioriExhibitionCard(
                        title: s.artDragonflyTitle,
                        subtitle: s.artDragonflySub,
                        badgeText: s.artDragonflyBadge,
                        artworkHeight: 210.0,
                        hoverable: true,
                        artwork: const TiffanyDragonflyArtwork(),
                        body: Text(s.artDragonflyBody),
                        onTap: () => _showPosterNote(
                          s,
                          s.artDragonflyTitle,
                          s.artDragonflyBody,
                        ),
                      ),
                      ShioriExhibitionCard(
                        title: s.artPanacheTitle,
                        subtitle: s.artPanacheSub,
                        badgeText: s.artPanacheBadge,
                        artworkHeight: 210.0,
                        hoverable: true,
                        artwork: const PanacheScriptoriumArtwork(),
                        body: Text(s.artPanacheBody),
                        onTap: () => _showPosterNote(
                          s,
                          s.artPanacheTitle,
                          s.artPanacheBody,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: ShioriSpacing.xl + 12.0),

                  // Dividers, Blossom Marks & Icon Seals showcase
                  ShioriCard(
                    padding: EdgeInsets.all(
                      isCompact ? ShioriSpacing.lg : ShioriSpacing.xl + 4.0,
                    ),
                    header: AtelierSubHeading(
                      title: s.t('波浪分隔线与花徽印章', 'Wave Dividers, Blossoms & Seals'),
                      caption: s.t(
                        'ShioriWaveDivider · ShioriBlossomMark · ShioriIconSeal',
                        'Subtle horizontal rules and restrained botanical marks',
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const ShioriWaveDivider(height: 18.0),
                        const SizedBox(height: ShioriSpacing.md),
                        const ShioriWaveDivider(blossom: true, height: 22.0),
                        const SizedBox(height: ShioriSpacing.md),
                        ShioriWaveDivider(
                          label: s.t('铭牌波纹线 · CARTOUCHE', 'LABELED CARTOUCHE'),
                        ),
                        const SizedBox(height: ShioriSpacing.lg),
                        Wrap(
                          spacing: ShioriSpacing.xl,
                          runSpacing: ShioriSpacing.md,
                          alignment: WrapAlignment.spaceEvenly,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            ShioriBlossomMark(
                              size: 36.0,
                              petals: 5,
                              color: colors.inkMuted,
                              centerColor: colors.gold,
                            ),
                            ShioriBlossomMark(
                              size: 40.0,
                              petals: 6,
                              color: colors.primary,
                              centerColor: colors.gold,
                            ),
                            const ShioriIconSeal(
                              glyph: ShioriGlyphs.quill,
                              size: 42.0,
                            ),
                            const ShioriIconSeal(
                              glyph: ShioriGlyphs.waxSeal,
                              size: 42.0,
                            ),
                            const ShioriIconSeal(
                              glyph: ShioriGlyphs.peacockFeather,
                              size: 42.0,
                              gilded: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: ShioriSpacing.xl + 12.0),

                  // Interactive 44-Glyph Botanical Icon Specimen Matrix
                  ShioriCard(
                    padding: EdgeInsets.all(
                      isCompact ? ShioriSpacing.lg : ShioriSpacing.xl + 4.0,
                    ),
                    header: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: AtelierSubHeading(
                                title: s.t(
                                  '四十四枚植物纹章图谱',
                                  '44 Botanical Glyph Specimen Matrix',
                                ),
                                caption: s.replayHint,
                              ),
                            ),
                            const SizedBox(width: ShioriSpacing.sm),
                            ShioriBadge(
                              label: '${filtered.length} ${s.glyphCountPrefix}',
                              variant: ShioriBadgeVariant.neutral,
                              compact: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: ShioriSpacing.md + 4.0),
                        ShioriSearchField(
                          placeholder: s.t(
                            '检索纹章名或分类（如 iris, quill, status）…',
                            'Filter by glyph name or category (e.g. lily, quill)…',
                          ),
                          onChanged: (String v) => setState(() => _glyphQuery = v),
                          onClear: () => setState(() => _glyphQuery = ''),
                        ),
                        const SizedBox(height: ShioriSpacing.md),
                        Wrap(
                          spacing: ShioriSpacing.sm,
                          runSpacing: ShioriSpacing.sm,
                          children: _categories.map((String cat) {
                            return ShioriChip(
                              label: s.categoryLabel(cat),
                              selected: _selectedCategory == cat,
                              variant: ShioriBadgeVariant.neutral,
                              onSelected: (_) {
                                setState(() => _selectedCategory = cat);
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    child: filtered.isEmpty
                        ? ShioriEmptyState(
                            title: s.noGlyphMatch,
                            message: s.noGlyphMatchSub,
                            illustrationSize: 112.0,
                            action: ShioriButton(
                              label: s.clearFilter,
                              size: ShioriButtonSize.sm,
                              variant: ShioriButtonVariant.outline,
                              onPressed: () {
                                setState(() {
                                  _glyphQuery = '';
                                  _selectedCategory = 'all';
                                });
                              },
                            ),
                          )
                        : LayoutBuilder(
                            builder: (BuildContext context, BoxConstraints box) {
                              final double w = box.maxWidth;
                              final int cols = w >= 860.0
                                  ? 6
                                  : (w >= 620.0 ? 4 : (w >= 340.0 ? 3 : 2));
                              final List<Widget> tiles = filtered.map((ShioriGlyph g) {
                                final bool isSelected = _selectedGlyphName == g.name;
                                return _GlyphSpecimenTile(
                                  glyph: g,
                                  selected: isSelected,
                                  replayKey: isSelected ? _replayNonce : 0,
                                  categoryLabel: s.categoryLabel(g.category),
                                  onTap: () => _triggerGlyph(g),
                                );
                              }).toList();

                              return AtelierResponsiveGrid(
                                desktopColumns: cols,
                                tabletColumns: cols,
                                mobileColumns: cols,
                                desktopBreakpoint: 860.0,
                                tabletBreakpoint: 620.0,
                                spacing: ShioriSpacing.sm + 4.0,
                                runSpacing: ShioriSpacing.sm + 4.0,
                                children: tiles,
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showPosterNote(AtelierStrings s, String title, String body) {
    ShioriToast.show(
      context,
      title: title,
      message: body,
      variant: ShioriFeedbackVariant.info,
      glyph: ShioriGlyphs.palette,
    );
  }
}

class _GlyphSpecimenTile extends StatelessWidget {
  const _GlyphSpecimenTile({
    required this.glyph,
    required this.selected,
    required this.replayKey,
    required this.categoryLabel,
    required this.onTap,
  });

  final ShioriGlyph glyph;
  final bool selected;
  final int replayKey;
  final String categoryLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;

    return ShioriPressable(
      onPressed: onTap,
      selected: selected,
      semanticLabel: glyph.name,
      focusRingBorderRadius: ShioriRadius.petalBorder,
      builder: (BuildContext context, ShioriPressableState state) {
        final double t = state.hoverProgress;
        final Color bg = selected
            ? colors.primaryContainer.withValues(alpha: colors.isDark ? 0.64 : 0.85)
            : Color.lerp(colors.surfaceElevated, colors.surfaceAlcove, t * 0.65)!;
        final Color border = selected
            ? colors.primary.withValues(alpha: 0.72)
            : Color.lerp(colors.borderGold, colors.borderGoldHover, t)!;
        final Color iconColor = selected ? colors.primary : colors.ink;

        return DecoratedBox(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: ShioriRadius.petalBorder,
            border: Border.all(
              color: border,
              width: selected ? 1.2 : 0.85,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                selected
                    ? ShioriAnimatedGlyph(
                        glyph,
                        size: 30.0,
                        color: iconColor,
                        accentColor: colors.inkMuted,
                        stamenColor: colors.gold,
                        triggerKey: replayKey,
                        duration: const Duration(milliseconds: 780),
                      )
                    : ShioriGlyphIcon(
                        glyph,
                        size: 28.0,
                        color: iconColor,
                        accentColor: colors.inkMuted,
                        stamenColor: colors.gold,
                      ),
                const SizedBox(height: 10.0),
                Text(
                  glyph.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: text.captionItalic.copyWith(
                    fontSize: 11.5,
                    fontStyle: FontStyle.normal,
                    color: colors.ink,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2.0),
                Text(
                  categoryLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.captionItalic.copyWith(
                    fontSize: 10.0,
                    color: colors.inkSubtle,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
